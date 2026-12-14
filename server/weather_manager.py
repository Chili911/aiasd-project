import logging
import time
import threading

from collections import OrderedDict
from datetime import datetime, timezone
from zoneinfo import ZoneInfo

from fastapi import HTTPException

from server.weather_cache import (
    WeatherCache,
    RedisUnavailable,
    CACHE_FRESH_SECONDS,
    CACHE_RETENTION_SECONDS,
)


logger = logging.getLogger(__name__)

LOCAL_CACHE_LIMIT = 256
LOCK_WAIT_SECONDS = 8
STALE_MAX_SECONDS = 21600

LOCAL_CACHE = OrderedDict()
LOCAL_CACHE_LOCK = threading.Lock()

LOCAL_LOCKS = [
    threading.Lock() for _ in range(64)
]

LOCAL_RATE = {}
LOCAL_CIRCUITS = {}
STATE_LOCK = threading.Lock()

REDIS_RETRY_SECONDS = 30
REDIS_UNAVAILABLE_UNTIL = 0.0


class ProviderError(HTTPException):

    def __init__(self, status_code=503, retry_after=0):
        self.provider_status = status_code
        self.retry_after = retry_after

        super().__init__(
            status_code=503,
            detail="Weather provider unavailable."
        )


class WeatherManager:

    def __init__(self):
        self.cache = WeatherCache()

    def _redis(self, method, *args):
        global REDIS_UNAVAILABLE_UNTIL

        if time.monotonic() < REDIS_UNAVAILABLE_UNTIL:
            return None

        try:
            return method(*args)

        except RedisUnavailable:
            REDIS_UNAVAILABLE_UNTIL = (
                time.monotonic() + REDIS_RETRY_SECONDS
            )
            logger.warning(
                "Redis unavailable. Using local fallback."
            )
            return None

    @staticmethod
    def valid_entry(entry):
        if not isinstance(entry, dict):
            return False

        try:
            age = time.time() - entry["fetched_at"]
            data = entry["data"]

            return (
                0 <= age < CACHE_RETENTION_SECONDS
                and isinstance(data, dict)
                and isinstance(data["current"], dict)
                and len(data["forecast"]) >= 2
                and isinstance(data["today"], dict)
                and isinstance(data["tomorrow"], dict)
            )

        except (KeyError, TypeError, ValueError):
            return False

    @staticmethod
    def same_forecast_date(entry):
        try:
            data = entry["data"]

            local_date = datetime.now(
                ZoneInfo(data["timezone"])
            ).date().isoformat()

            return data["today"]["date"] == local_date

        except (KeyError, ValueError, TypeError):
            return False
        except Exception:
            return False

    def is_fresh(self, entry):
        return (
            self.valid_entry(entry)
            and self.same_forecast_date(entry)
            and time.time() - entry["fetched_at"]
            < CACHE_FRESH_SECONDS
        )

    def can_serve_stale(self, entry):
        return (
            self.valid_entry(entry)
            and self.same_forecast_date(entry)
            and time.time() - entry["fetched_at"]
            < STALE_MAX_SECONDS
        )

    @staticmethod
    def prepare_response(entry, cached, stale):
        fetched_at = entry["fetched_at"]

        return {
            **entry["data"],
            "cached": cached,
            "stale": stale,
            "last_updated": datetime.fromtimestamp(
                fetched_at,
                tz=timezone.utc
            ).isoformat(),
            "cache_age_seconds": max(
                0, int(time.time() - fetched_at)
            ),
        }

    # SHARED AND LOCAL CACHE

    def get_entry(self, key):
        # L1: Fast local memory cache.
        with LOCAL_CACHE_LOCK:
            local = LOCAL_CACHE.get(key)

            if self.is_fresh(local):
                LOCAL_CACHE.move_to_end(key)
                return local

        # L2: Persistent shared Redis cache.
        remote = self._redis(self.cache.get, key)

        with LOCAL_CACHE_LOCK:
            local = LOCAL_CACHE.get(key)

            candidates = [
                entry
                for entry in (remote, local)
                if self.valid_entry(entry)
            ]

            if not candidates:
                LOCAL_CACHE.pop(key, None)
                return None

            newest = max(
                candidates,
                key=lambda entry: entry["fetched_at"]
            )

            LOCAL_CACHE[key] = newest
            LOCAL_CACHE.move_to_end(key)

            while len(LOCAL_CACHE) > LOCAL_CACHE_LIMIT:
                LOCAL_CACHE.popitem(last=False)

            return newest

    def save_entry(self, key, entry):
        with LOCAL_CACHE_LOCK:
            LOCAL_CACHE[key] = entry
            LOCAL_CACHE.move_to_end(key)

            while len(LOCAL_CACHE) > LOCAL_CACHE_LIMIT:
                LOCAL_CACHE.popitem(last=False)

        self._redis(self.cache.set, key, entry)

    # RATE LIMITING

    def allow_request(self, provider, limit, seconds):
        result = self._redis(
            self.cache.allow_request,
            provider,
            limit,
            seconds,
        )

        if result is not None:
            return result

        # Emergency per-process limit when Redis is down.
        now = time.monotonic()
        key = (provider, seconds)

        with STATE_LOCK:
            for old_key, (_, expiry) in list(LOCAL_RATE.items()):
                if expiry <= now:
                    del LOCAL_RATE[old_key]

            if key not in LOCAL_RATE and len(LOCAL_RATE) >= 4096:
                return False

            count, expires = LOCAL_RATE.get(
                key, (0, now + seconds)
            )

            if now >= expires:
                count = 0
                expires = now + seconds

            emergency_limit = min(limit, 10)

            if count >= emergency_limit:
                return False

            LOCAL_RATE[key] = (count + 1, expires)

            return True

    # CIRCUIT BREAKER

    def circuit_is_open(self, provider):
        with STATE_LOCK:
            if LOCAL_CIRCUITS.get(
                provider, 0
            ) > time.monotonic():
                return True

        return self._redis(
            self.cache.circuit_is_open,
            provider,
        ) is True

    def open_circuit(self, provider, seconds):
        with STATE_LOCK:
            LOCAL_CIRCUITS[provider] = (
                time.monotonic() + seconds
            )

        self._redis(
            self.cache.open_circuit,
            provider,
            seconds,
        )

    # PROVIDER REQUESTS

    def request_provider(self, provider, fetch, location):
        if self.circuit_is_open(provider):
            raise ProviderError()

        limits = {
            "open-meteo": [
                (30, 60),
                (300, 3600),
                (1000, 86400),
            ],
            "weatherapi": [
                (30, 60),
                (300, 3600),
                (2000, 86400),
            ],
        }

        for limit, seconds in limits[provider]:
            if not self.allow_request(
                provider, limit, seconds
            ):
                logger.warning(
                    "Weather rate limit reached: %s",
                    provider
                )
                raise ProviderError()

        try:
            data = fetch(location)

            if not self.valid_entry({
                "data": data,
                "fetched_at": time.time(),
            }):
                raise ProviderError()

            return data

        except HTTPException as error:
            if error.status_code < 500:
                raise

            status = getattr(
                error,
                "provider_status",
                error.status_code
            )

            retry_after = getattr(
                error, "retry_after", 0
            )

            cooldown = 900 if status == 429 else 60

            if status in (401, 403):
                cooldown = 900

            self.open_circuit(
                provider,
                max(cooldown, retry_after),
            )

            logger.warning(
                "Weather provider failed: %s",
                provider
            )

            raise

    def fetch_with_failover(
        self,
        location,
        primary,
        backup=None
    ):
        try:
            return self.request_provider(
                "open-meteo",
                primary,
                location,
            )

        except HTTPException as error:
            if error.status_code < 500:
                raise

            if backup is None:
                raise

        logger.info("Switching to WeatherAPI backup")

        return self.request_provider(
            "weatherapi",
            backup,
            location,
        )

    # STALE WEATHER OR ERROR

    def stale_or_error(self, entry):
        if self.can_serve_stale(entry):
            logger.warning("Serving stale weather")

            return self.prepare_response(
                entry,
                cached=True,
                stale=True,
            )

        raise HTTPException(
            status_code=503,
            detail=(
                "Weather temporarily unavailable. "
                "Please try again shortly."
            ),
        )

    # MAIN WEATHER MANAGER

    def get_weather(
        self,
        location,
        fetch_weather,
        backup_weather=None
    ):
        key = self.cache.make_key(
            location["latitude"],
            location["longitude"],
        )

        entry = self.get_entry(key)

        if self.is_fresh(entry):
            logger.info("Weather cache hit")

            return self.prepare_response(
                entry,
                cached=True,
                stale=False,
            )

        local_lock = LOCAL_LOCKS[
            hash(key) % len(LOCAL_LOCKS)
        ]

        if not local_lock.acquire(
            timeout=LOCK_WAIT_SECONDS
        ):
            return self.stale_or_error(
                self.get_entry(key)
            )

        distributed_token = None

        try:
            # Double-check after acquiring local lock.
            entry = self.get_entry(key)

            if self.is_fresh(entry):
                return self.prepare_response(
                    entry,
                    cached=True,
                    stale=False,
                )

            # Distributed lock across server instances.
            try:
                if time.monotonic() < REDIS_UNAVAILABLE_UNTIL:
                    raise RedisUnavailable("Redis cooldown")

                distributed_token = (
                    self.cache.acquire_lock(key)
                )

                if distributed_token is None:
                    deadline = (
                        time.monotonic()
                        + LOCK_WAIT_SECONDS
                    )

                    while time.monotonic() < deadline:
                        time.sleep(0.5)

                        entry = self.get_entry(key)

                        if self.is_fresh(entry):
                            return self.prepare_response(
                                entry,
                                cached=True,
                                stale=False,
                            )

                    return self.stale_or_error(entry)

            except RedisUnavailable:
                logger.warning(
                    "Using local weather lock"
                )

            # Double-check after distributed lock.
            entry = self.get_entry(key)

            if self.is_fresh(entry):
                return self.prepare_response(
                    entry,
                    cached=True,
                    stale=False,
                )

            try:
                data = self.fetch_with_failover(
                    location,
                    fetch_weather,
                    backup_weather,
                )

                new_entry = {
                    "data": data,
                    "fetched_at": time.time(),
                }

                self.save_entry(key, new_entry)

                return self.prepare_response(
                    new_entry,
                    cached=False,
                    stale=False,
                )

            except HTTPException as error:
                if error.status_code < 500:
                    raise

                return self.stale_or_error(entry)

        finally:
            if distributed_token:
                self._redis(
                    self.cache.release_lock,
                    key,
                    distributed_token,
                )

            local_lock.release()