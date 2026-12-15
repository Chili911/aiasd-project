import json
import logging
import os
import uuid

import requests

logger = logging.getLogger(__name__)

CACHE_FRESH_SECONDS = 3600
CACHE_RETENTION_SECONDS = 86400
REDIS_TIMEOUT = 3
LOCK_SECONDS = 90


class RedisUnavailable(Exception):
    pass


class WeatherCache:
    def __init__(self):
        self.url = os.getenv("UPSTASH_REDIS_REST_URL", "").rstrip("/")

        self.token = os.getenv("UPSTASH_REDIS_REST_TOKEN", "")

    @property
    def enabled(self):
        return bool(self.url and self.token)

    def _command(self, *args):
        if not self.enabled:
            raise RedisUnavailable("Redis not configured")

        try:
            response = requests.post(
                self.url,
                headers={"Authorization": f"Bearer {self.token}"},
                json=list(args),
                timeout=REDIS_TIMEOUT,
            )

            response.raise_for_status()
            data = response.json()

            if data.get("error"):
                raise RedisUnavailable("Redis command failed")

            return data.get("result")

        except (requests.RequestException, ValueError):
            logger.warning("Redis unavailable")
            raise RedisUnavailable("Redis connection failed") from None

    @staticmethod
    def make_key(latitude, longitude):
        return f"weatherly:weather:v1:{float(latitude):.4f}:{float(longitude):.4f}"

    def get(self, key):
        result = self._command("GET", key)

        if result is None:
            return None

        try:
            return json.loads(result)
        except (ValueError, TypeError):
            return None

    def set(self, key, data):
        return (
            self._command(
                "SET",
                key,
                json.dumps(data),
                "EX",
                CACHE_RETENTION_SECONDS,
            )
            == "OK"
        )

    def delete(self, key):
        return self._command("DEL", key)

    # DISTRIBUTED LOCKING

    def acquire_lock(self, key):
        token = uuid.uuid4().hex

        result = self._command(
            "SET",
            f"{key}:lock",
            token,
            "NX",
            "EX",
            LOCK_SECONDS,
        )

        return token if result == "OK" else None

    def release_lock(self, key, token):
        script = """
        if redis.call('GET', KEYS[1]) == ARGV[1] then
            return redis.call('DEL', KEYS[1])
        end
        return 0
        """

        return self._command(
            "EVAL",
            script,
            1,
            f"{key}:lock",
            token,
        )

    # ATOMIC RATE LIMITING

    def allow_request(self, provider, limit, seconds):
        key = f"weatherly:rate:{provider}:{seconds}"

        script = """
        local count = tonumber(
            redis.call('GET', KEYS[1]) or '0'
        )

        if count >= tonumber(ARGV[1]) then
            return 0
        end

        count = redis.call('INCR', KEYS[1])

        if count == 1 then
            redis.call('EXPIRE', KEYS[1], ARGV[2])
        end

        return 1
        """

        return (
            self._command(
                "EVAL",
                script,
                1,
                key,
                limit,
                seconds,
            )
            == 1
        )

    # CIRCUIT BREAKER

    def circuit_is_open(self, provider):
        return (
            self._command(
                "EXISTS",
                f"weatherly:circuit:{provider}",
            )
            == 1
        )

    def open_circuit(self, provider, seconds=300):
        return self._command(
            "SET",
            f"weatherly:circuit:{provider}",
            "1",
            "EX",
            max(1, int(seconds)),
        )

    def close_circuit(self, provider):
        return self._command(
            "DEL",
            f"weatherly:circuit:{provider}",
        )
