import hashlib
import json

import pytest
from fastapi import HTTPException

from server import account_management, course_login
from server.weather_cache import RedisUnavailable


@pytest.fixture(autouse=True)
def isolated_accounts(monkeypatch):
    for name in ("_tokens", "_pending", "_wrong", "_locked_until"):
        monkeypatch.setattr(course_login, name, {})


def test_account_deletion_isolation(monkeypatch):
    email = "test@example.invalid"
    user_id = hashlib.sha256(email.encode()).hexdigest()

    course_login._tokens.update(
        {
            "own-token": email,
            "second-token": email,
            "other-token": "other@example.invalid",
        }
    )

    course_login._pending[email] = "test"
    course_login._wrong[email] = 1
    course_login._locked_until[email] = 100

    records = {
        "weatherly:chat:report:own": json.dumps(
            {
                "user_id": user_id,
            }
        ),
        "weatherly:chat:report:other": json.dumps(
            {
                "user_id": "other-user",
            }
        ),
        "weatherly:chat:usage:test": "5",
    }

    def command(self, action, *args):
        if action == "SCAN":
            return ["0", [key for key in records if key.startswith("weatherly:chat:report:")]]
        if action == "GET":
            return records.get(args[0])
        if action == "DEL":
            records.pop(args[0], None)
            return 1
        raise AssertionError(f"Unexpected command: {action}")

    monkeypatch.setattr(account_management.WeatherCache, "_command", command)

    assert account_management.delete_account(email) == {"deleted": True}
    assert "own-token" not in course_login._tokens
    assert "second-token" not in course_login._tokens
    assert "other-token" in course_login._tokens
    assert email not in course_login._pending
    assert email not in course_login._wrong
    assert email not in course_login._locked_until
    assert "weatherly:chat:report:own" not in records
    assert "weatherly:chat:report:other" in records
    assert records["weatherly:chat:usage:test"] == "5"


def test_account_deletion_redis_failure(monkeypatch):
    email = "test@example.invalid"
    course_login._tokens["test-token"] = email

    def unavailable(*args):
        raise RedisUnavailable("Test outage")

    monkeypatch.setattr(account_management.WeatherCache, "_command", unavailable)

    with pytest.raises(HTTPException) as error:
        account_management.delete_account(email)

    assert error.value.status_code == 503
    assert course_login._tokens["test-token"] == email
