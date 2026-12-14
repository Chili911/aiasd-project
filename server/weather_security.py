import hashlib

from fastapi import HTTPException, Request

from server.weather_manager import (
    WeatherManager,
    ProviderError,
)


def protect_weather_endpoint(request: Request):
    client_ip = (
        request.client.host
        if request.client
        else "unknown"
    )

    client_id = hashlib.sha256(
        client_ip.encode("utf-8")
    ).hexdigest()

    manager = WeatherManager()

    if not manager.allow_request(
        f"client:{client_id}",
        60,
        60,
    ):
        raise HTTPException(
            status_code=429,
            detail="Too many requests. Please try again shortly.",
            headers={"Retry-After": "60"},
        )


def protect_geocoding():
    manager = WeatherManager()

    if manager.circuit_is_open("open-meteo"):
        raise ProviderError()

    for limit, seconds in [
        (20, 60),
        (200, 3600),
        (500, 86400),
    ]:
        if not manager.allow_request(
            "geocoding",
            limit,
            seconds,
        ):
            raise HTTPException(
                status_code=429,
                detail="Location search limit reached.",
                headers={"Retry-After": "60"},
            )