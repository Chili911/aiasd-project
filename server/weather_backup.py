import os
from datetime import datetime, timedelta

import requests

from server.weather_manager import ProviderError


WEATHERAPI_URL = (
    "https://api.weatherapi.com/v1/forecast.json"
)

WEATHERAPI_TIMEOUT = 10


def parse_sun_time(date, value):
    try:
        parsed = datetime.strptime(
            f"{date} {value}",
            "%Y-%m-%d %I:%M %p",
        )

        return parsed.isoformat(timespec="minutes")

    except (ValueError, TypeError):
        return None


def fetch_weather_api(location):
    api_key = os.getenv("WEATHERAPI_KEY", "")

    if not api_key:
        raise ProviderError(status_code=401)

    try:
        response = requests.get(
            WEATHERAPI_URL,
            params={
                "key": api_key,
                "q": (
                    f"{location['latitude']},"
                    f"{location['longitude']}"
                ),
                "days": 3,
                "aqi": "no",
                "alerts": "no",
            },
            timeout=WEATHERAPI_TIMEOUT,
            allow_redirects=False,
        )

        if response.status_code != 200:
            retry_after = response.headers.get(
                "Retry-After", "0"
            )

            raise ProviderError(
                status_code=response.status_code,
                retry_after=(
                    int(retry_after)
                    if retry_after.isdigit()
                    else 0
                ),
            )

        data = response.json()

    except (requests.RequestException, ValueError):
        raise ProviderError() from None

    try:
        current = data["current"]
        provider_location = data["location"]
        days = data["forecast"]["forecastday"]

        forecast = []
        hourly_forecast = []

        local_now = datetime.fromisoformat(
            provider_location["localtime"]
        )

        hourly_limit = local_now + timedelta(hours=24)

        for day in days:
            date = day["date"]
            daily = day["day"]
            astro = day["astro"]

            hours = day.get("hour", [])

            feels_like = [
                hour["feelslike_c"]
                for hour in hours
                if hour.get("feelslike_c") is not None
            ]

            rain = daily.get("daily_chance_of_rain")

            forecast.append({
                "date": date,
                "temperature": daily["maxtemp_c"],
                "min_temperature": daily["mintemp_c"],
                "max_temperature": daily["maxtemp_c"],
                "condition": daily["condition"]["text"],
                "precipitation": (
                    f"{rain}%" if rain is not None
                    else None
                ),
                "rain_probability": rain,
                "feels_like_min": (
                    min(feels_like)
                    if feels_like else None
                ),
                "feels_like_max": (
                    max(feels_like)
                    if feels_like else None
                ),
                "wind_speed": daily["maxwind_kph"],
                "sunrise": parse_sun_time(
                    date, astro.get("sunrise")
                ),
                "sunset": parse_sun_time(
                    date, astro.get("sunset")
                ),
            })

            for hour in hours:
                hour_time = datetime.fromisoformat(
                    hour["time"]
                )

                if not (
                    local_now <= hour_time < hourly_limit
                ):
                    continue

                hourly_forecast.append({
                    "time": hour_time.isoformat(
                        timespec="minutes"
                    ),
                    "temperature": hour["temp_c"],
                    "condition": hour["condition"]["text"],
                    "rain_probability": hour.get(
                        "chance_of_rain"
                    ),
                    "is_day": hour["is_day"],
                })

        if len(forecast) < 2:
            raise ValueError("Incomplete forecast")

        return {
            "city": (
    location.get("name")
    or location.get("city")
    or provider_location["name"]
),
            "country": location.get("country"),
            "latitude": location["latitude"],
            "longitude": location["longitude"],
            "timezone": provider_location["tz_id"],

            "current": {
                "temperature": current["temp_c"],
                "feels_like": current["feelslike_c"],
                "humidity": current["humidity"],
                "wind_speed": current["wind_kph"],
                "condition": current["condition"]["text"],
                "is_day": current["is_day"],
                "time": current["last_updated"].replace(
                    " ", "T"
                ),
            },

            "today": forecast[0],
            "tomorrow": forecast[1],
            "forecast": forecast,
            "hourly": hourly_forecast[:24],
            "source": "WeatherAPI",
        }

    except (KeyError, IndexError, TypeError, ValueError):
        raise ProviderError() from None