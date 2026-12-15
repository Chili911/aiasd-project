import pytest
from fastapi import HTTPException
from fastapi.testclient import TestClient
from unittest.mock import Mock

from server import course_login
from server import main

client = TestClient(main.app)


@pytest.fixture(autouse=True)
def setup_chat(monkeypatch):
    usage = {}

    def mock_reserve(user, limit):
        from fastapi import HTTPException

        if usage.get(user, 0) >= limit:
            raise HTTPException(status_code=429)

        usage[user] = usage.get(user, 0) + 1

    monkeypatch.setattr(
        main, "reserve_chat_message", mock_reserve
    )

    main.app.dependency_overrides[
        course_login.current_user
    ] = lambda: "safety-test@example.test"

    monkeypatch.setattr(
        main, "moderate_content", lambda text, stage: True
    )

    monkeypatch.setattr(
        main, "get_groq_answer",
        lambda message: "Wear a waterproof jacket."
    )

    monkeypatch.setattr(
        main, "save_chat_report",
        lambda user, answer, reason: "test-report-id"
    )

    yield


    main.app.dependency_overrides.pop(
        course_login.current_user, None
    )


def test_safe_message():
    response = client.post(
        "/chat", json={"message": "What should I wear?"}
    )
    assert response.status_code == 200
    assert response.json()["blocked"] is False


def test_unsafe_input(monkeypatch):
    monkeypatch.setattr(
        main, "moderate_content", lambda text, stage: False
    )

    generator = Mock()
    monkeypatch.setattr(main, "get_groq_answer", generator)

    response = client.post(
        "/chat", json={"message": "Unsafe request"}
    )

    assert response.status_code == 200
    assert response.json()["blocked"] is True
    generator.assert_not_called()


def test_unsafe_output(monkeypatch):
    monkeypatch.setattr(
        main, "moderate_content",
        lambda text, stage: stage == "input"
    )

    monkeypatch.setattr(
        main, "get_groq_answer",
        lambda message: "Unsafe generated content"
    )

    response = client.post(
        "/chat", json={"message": "What should I wear?"}
    )

    assert response.status_code == 200
    assert response.json()["blocked"] is True
    assert "Unsafe generated content" not in response.json()["answer"]


def test_moderation_unavailable(monkeypatch):
    def unavailable(text, stage):
        raise HTTPException(status_code=503)

    monkeypatch.setattr(main, "moderate_content", unavailable)

    response = client.post(
        "/chat", json={"message": "What should I wear?"}
    )

    assert response.status_code == 503


def test_report_success():
    response = client.post(
        "/chat/report",
        json={"answer": "Test answer", "reason": "Safety test"}
    )

    assert response.status_code == 200
    assert response.json()["reported"] is True
    assert response.json()["report_id"] == "test-report-id"


def test_report_storage_unavailable(monkeypatch):
    def unavailable(*args):
        raise HTTPException(status_code=503)

    monkeypatch.setattr(main, "save_chat_report", unavailable)

    response = client.post(
        "/chat/report", json={"answer": "Test answer"}
    )

    assert response.status_code == 503


def test_daily_limit(monkeypatch):
    monkeypatch.setattr(main, "CHAT_DAILY_LIMIT", 20)

    for _ in range(20):
        response = client.post(
            "/chat", json={"message": "What should I wear?"}
        )
        assert response.status_code == 200

    response = client.post(
        "/chat", json={"message": "What should I wear?"}
    )

    assert response.status_code == 429
