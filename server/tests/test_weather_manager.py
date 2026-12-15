import time
from datetime import datetime, timezone
from unittest.mock import Mock

import pytest
from fastapi import HTTPException

import server.weather_manager as wm
from server.weather_cache import RedisUnavailable


LOCATION = {
    "city": "Istanbul",
    "latitude": 41.0082,
    "longitude": 28.9784,
}


def sample_weather(source="Open-Meteo"):
    today = datetime.now(timezone.utc).date().isoformat()

    return {
        "timezone": "UTC",
        "source": source,
        "current": {"temperature": 5.0},
        "today": {"date": today},
        "tomorrow": {},
        "forecast": [{}, {}],
    }


@pytest.fixture
def manager(monkeypatch):
    wm.LOCAL_CACHE.clear()
    wm.LOCAL_RATE.clear()
    wm.LOCAL_CIRCUITS.clear()

    monkeypatch.setattr(
        wm, "REDIS_UNAVAILABLE_UNTIL", 0.0
    )

    manager = wm.WeatherManager()

    cache = Mock()
    cache.make_key.return_value = "test-weather"
    cache.get.return_value = None
    cache.acquire_lock.return_value = "test-token"
    cache.allow_request.return_value = True
    cache.circuit_is_open.return_value = False

    manager.cache = cache

    return manager


def test_cache_miss(manager):
    provider = Mock(return_value=sample_weather())

    result = manager.get_weather(LOCATION, provider)

    assert result["cached"] is False
    assert result["stale"] is False
    provider.assert_called_once()
    manager.cache.set.assert_called_once()


def test_cache_hit(manager):
    provider = Mock(return_value=sample_weather())

    manager.get_weather(LOCATION, provider)
    result = manager.get_weather(LOCATION, provider)

    assert result["cached"] is True
    assert result["stale"] is False
    provider.assert_called_once()


def test_expired_cache_refresh(manager):
    manager.cache.get.return_value = {
        "data": sample_weather(),
        "fetched_at": time.time() - 3700,
    }

    provider = Mock(return_value=sample_weather())

    result = manager.get_weather(LOCATION, provider)

    assert result["cached"] is False
    provider.assert_called_once()


def test_automatic_failover(manager):
    primary = Mock(
        side_effect=wm.ProviderError(status_code=429)
    )

    backup = Mock(
        return_value=sample_weather("WeatherAPI")
    )

    result = manager.get_weather(
        LOCATION, primary, backup
    )

    assert result["source"] == "WeatherAPI"
    primary.assert_called_once()
    backup.assert_called_once()


def test_stale_weather(manager):
    manager.cache.get.return_value = {
        "data": sample_weather(),
        "fetched_at": time.time() - 3700,
    }

    provider = Mock(side_effect=wm.ProviderError())

    result = manager.get_weather(
        LOCATION, provider, provider
    )

    assert result["cached"] is True
    assert result["stale"] is True


def test_no_weather_available(manager):
    provider = Mock(side_effect=wm.ProviderError())

    with pytest.raises(HTTPException) as error:
        manager.get_weather(
            LOCATION, provider, provider
        )

    assert error.value.status_code == 503


def test_redis_outage(manager):
    manager.cache.get.side_effect = RedisUnavailable(
        "Test outage"
    )

    provider = Mock(return_value=sample_weather())

    result = manager.get_weather(LOCATION, provider)

    assert result["cached"] is False

    result = manager.get_weather(LOCATION, provider)

    assert result["cached"] is True
    provider.assert_called_once()
    manager.cache.get.assert_called_once()


def test_rate_limit(manager):
    manager.cache.allow_request.return_value = False

    provider = Mock(return_value=sample_weather())

    with pytest.raises(HTTPException) as error:
        manager.get_weather(LOCATION, provider)

    assert error.value.status_code == 503
    provider.assert_not_called()


def test_distributed_lock_released(manager):
    provider = Mock(return_value=sample_weather())

    manager.get_weather(LOCATION, provider)

    manager.cache.acquire_lock.assert_called_once()

    manager.cache.release_lock.assert_called_once_with(
        "test-weather", "test-token"
    )


def test_circuit_breaker(manager):
    manager.open_circuit("open-meteo", 60)

    assert manager.circuit_is_open("open-meteo") is True

    primary = Mock(return_value=sample_weather())

    backup = Mock(
        return_value=sample_weather("WeatherAPI")
    )

    result = manager.get_weather(
        LOCATION, primary, backup
    )

    assert result["source"] == "WeatherAPI"
    primary.assert_not_called()
    backup.assert_called_once()