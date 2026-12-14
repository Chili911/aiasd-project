import hashlib
import json
import uuid
from datetime import datetime, timezone

from fastapi import HTTPException
from server.weather_cache import WeatherCache, RedisUnavailable

REPORT_RETENTION = 30 * 24 * 60 * 60


def save_chat_report(user: str, answer: str, reason: str):
    cache = WeatherCache()

    user_id = hashlib.sha256(
        user.strip().lower().encode("utf-8")
    ).hexdigest()

    report_id = uuid.uuid4().hex

    report = {
        "id": report_id,
        "user_id": user_id,
        "answer": answer,
        "reason": reason,
        "reported_at": datetime.now(timezone.utc).isoformat(),
    }

    try:
        if not cache.allow_request(
            f"chat-report:{user_id}", 5, 3600
        ):
            raise HTTPException(
                status_code=429,
                detail="Report limit reached. Please try again later."
            )

        result = cache._command(
            "SET",
            f"weatherly:chat:report:{report_id}",
            json.dumps(report, ensure_ascii=False),
            "EX",
            REPORT_RETENTION,
        )

        if result != "OK":
            raise RedisUnavailable("Report storage failed")

        return report_id

    except RedisUnavailable:
        raise HTTPException(
            status_code=503,
            detail="Report service unavailable. Please try again."
        ) from None
