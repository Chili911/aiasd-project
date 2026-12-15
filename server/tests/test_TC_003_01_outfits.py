from fastapi import HTTPException
from fastapi.testclient import TestClient

from server.main import app

client = TestClient(app)


def test_TC_003_01_cooler_rainy_weather_recommendations(monkeypatch):
    def fake_weather(city="", latitude=None, longitude=None, country=""):
        return {
            "city": "Ankara",
            "country": "Türkiye",
            "latitude": 39.9334,
            "longitude": 32.8597,
            "current": {"temperature": 14, "condition": "Cool"},
            "today": {
                "date": "2026-11-29",
                "temperature": 14,
                "min_temperature": 9,
                "max_temperature": 15,
                "condition": "Cool",
                "rain_probability": 10,
                "feels_like_min": 8,
                "feels_like_max": 14,
                "wind_speed": 10,
            },
            "tomorrow": {
                "date": "2026-11-30",
                "temperature": 12,
                "min_temperature": 8,
                "max_temperature": 13,
                "condition": "Rainy",
                "rain_probability": 80,
                "feels_like_min": 7,
                "feels_like_max": 12,
                "wind_speed": 15,
            },
            "forecast": [],
            "source": "mock",
        }

    monkeypatch.setattr("server.main.get_live_weather", fake_weather)

    response = client.get("/api/outfits?city=Ankara")

    assert response.status_code == 200

    data = response.json()
    assert data["city"] == "Ankara"
    assert "Medium-weight jacket" in data["today"]
    assert "Umbrella" in data["tomorrow"]
    assert "Waterproof boots" in data["tomorrow"]


   

def test_TC_003_02_missing_weather_data_shows_error(monkeypatch):
    def fake_missing_weather(city="", latitude=None, longitude=None, country=""):
        raise HTTPException(
            status_code=404,
            detail="Outfit recommendations unavailable for this location",
        )

    monkeypatch.setattr("server.main.get_live_weather", fake_missing_weather)

    response = client.get("/api/outfits?city=Paris")

    assert response.status_code == 404
    assert response.json()["detail"] == (
        "Outfit recommendations unavailable for this location"
    )