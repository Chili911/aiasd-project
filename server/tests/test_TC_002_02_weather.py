from fastapi import HTTPException
from fastapi.testclient import TestClient

from server.main import app

client = TestClient(app)


def test_TC_002_01_weather_forecast(monkeypatch):
    def fake_weather(city="", latitude=None, longitude=None, country=""):
        return {
            "city": "Istanbul",
            "today": {
                "temperature": 18,
                "condition": "Cloudy",
                "precipitation": "20%",
            },
            "tomorrow": {
                "temperature": 20,
                "condition": "Rainy",
                "precipitation": "70%",
            },
        }

    monkeypatch.setattr("server.main.get_live_weather", fake_weather)

    response = client.get("/api/weather?city=Istanbul")

    assert response.status_code == 200

    data = response.json()
    assert data["city"] == "Istanbul"

    assert data["today"]["temperature"] == 18
    assert data["today"]["condition"] == "Cloudy"
    assert data["today"]["precipitation"] == "20%"

    assert data["tomorrow"]["temperature"] == 20
    assert data["tomorrow"]["condition"] == "Rainy"
    assert data["tomorrow"]["precipitation"] == "70%"


def test_TC_002_02_unsupported_city(monkeypatch):
    def fake_missing_city(city="", latitude=None, longitude=None, country=""):
        raise HTTPException(
            status_code=404,
            detail="No matching locations found.",
        )

    monkeypatch.setattr("server.main.get_live_weather", fake_missing_city)

    response = client.get("/api/weather?city=Paris")

    assert response.status_code == 404
    assert response.json()["detail"] == "No matching locations found."


def test_TC_002_01_weather_requires_city():
    response = client.get("/api/weather")

    assert response.status_code == 422
