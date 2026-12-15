from fastapi.testclient import TestClient

from server.main import app

client = TestClient(app)


def test_privacy_policy_publicly_accessible():
    response = client.get("/privacy")
    assert response.status_code == 200
    assert response.text.strip()


def test_privacy_policy_identifies_developer():
    response = client.get("/privacy")
    assert response.status_code == 200
    assert "Khadija Sabir" in response.text
    assert "@" in response.text


def test_privacy_policy_discloses_data_processing():
    response = client.get("/privacy")
    assert response.status_code == 200
    policy = response.text.lower()

    for term in ("email", "location", "groq", "deletion", "demo"):
        assert term in policy, f"Missing privacy disclosure: {term}"
