import pytest
from fastapi.testclient import TestClient

from server import course_login
from server.main import app

client = TestClient(app)


@pytest.fixture(autouse=True)
def mock_chat_services(monkeypatch):
    from server import main

    usage = {}

    def mock_reserve(user, limit):
        from fastapi import HTTPException

        if usage.get(user, 0) >= limit:
            raise HTTPException(status_code=429)

        usage[user] = usage.get(user, 0) + 1

    monkeypatch.setattr(
        main, "reserve_chat_message", mock_reserve
    )

    monkeypatch.setattr(
        main, "moderate_content", lambda text, stage: True
    )

    monkeypatch.setattr(
        main, "save_chat_report",
        lambda user, answer, reason: "test-report-id"
    )

    yield





def test_TC_010_02_chatbot_and_report(monkeypatch):
    monkeypatch.setattr("server.main.get_groq_answer", lambda msg: "Wear a light jacket today.")
    app.dependency_overrides[course_login.current_user] = lambda: "student@example.test"

    try:
        chat_res = client.post("/chat", json={"message": "What should I wear today?"})
        assert chat_res.status_code == 200
        answer = chat_res.json().get("answer")
        assert answer

        report_res = client.post(
            "/chat/report",
            json={"answer": answer, "reason": "Test check"},
        )
        assert report_res.status_code in (200, 201)
        assert report_res.json().get("reported") is True
    finally:
        app.dependency_overrides.pop(course_login.current_user, None)


def test_TC_010_03_report_requires_answer():
    app.dependency_overrides[course_login.current_user] = lambda: "student@example.test"
    try:
        res = client.post("/chat/report", json={"reason": "Missing answer"})
        assert res.status_code in (400, 422)
    finally:
        app.dependency_overrides.pop(course_login.current_user, None)


def test_TC_010_04_report_unauthenticated():
    res = client.post("/chat/report", json={"answer": "Some answer", "reason": "Test"})
    assert res.status_code == 401


def test_TC_010_05_chat_handles_service_error(monkeypatch):
    def boom(msg):
        raise RuntimeError("Upstream AI error")

    monkeypatch.setattr("server.main.get_groq_answer", boom)
    app.dependency_overrides[course_login.current_user] = lambda: "student@example.test"
    try:
        res = client.post("/chat", json={"message": "Hello"})
        assert res.status_code in (200, 500, 502, 503)
    finally:
        app.dependency_overrides.pop(course_login.current_user, None)