from fastapi.testclient import TestClient

from server.main import app


def test_health_endpoint_available():
    response = TestClient(app).get("/health")
    assert response.status_code == 200
    assert response.json()["status"] == "ok"
