import pytest
from fastapi import HTTPException
from starlette.requests import Request

from server import course_login, demo_login
from server.weather_cache import RedisUnavailable


@pytest.fixture(autouse=True)
def isolated_sessions(monkeypatch):
    monkeypatch.setattr(course_login, "_tokens", {})
    monkeypatch.setattr(demo_login, "_demo_sessions", {})


def request():
    return Request(
        {
            "type": "http",
            "client": ("127.0.0.1", 12345),
        }
    )


def test_demo_login_creates_unique_sessions(monkeypatch):
    monkeypatch.setattr(
        demo_login.WeatherCache,
        "allow_request",
        lambda *args: True,
    )

    first = demo_login.demo_login(request())["token"]
    second = demo_login.demo_login(request())["token"]

    assert first != second
    assert course_login._tokens[first].endswith("@example.invalid")
    assert course_login._tokens[first] != course_login._tokens[second]


@pytest.mark.parametrize("allowed", [(False,), (True, False)])
def test_demo_rate_limit(monkeypatch, allowed):
    responses = iter(allowed)
    monkeypatch.setattr(
        demo_login.WeatherCache,
        "allow_request",
        lambda *args: next(responses),
    )

    with pytest.raises(HTTPException) as error:
        demo_login.demo_login(request())

    assert error.value.status_code == 429
    assert not course_login._tokens


def test_demo_session_expiration(monkeypatch):
    monkeypatch.setattr(
        demo_login.WeatherCache,
        "allow_request",
        lambda *args: True,
    )

    token = demo_login.demo_login(request())["token"]
    demo_login._demo_sessions[token] = 0

    demo_login.expire_demo_sessions()

    assert token not in course_login._tokens
    assert token not in demo_login._demo_sessions


def test_demo_redis_unavailable(monkeypatch):
    def unavailable(*args):
        raise RedisUnavailable("Test outage")

    monkeypatch.setattr(demo_login.WeatherCache, "allow_request", unavailable)

    with pytest.raises(HTTPException) as error:
        demo_login.demo_login(request())

    assert error.value.status_code == 503
