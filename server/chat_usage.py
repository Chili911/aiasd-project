import hashlib
from datetime import datetime, timezone, timedelta

from fastapi import HTTPException
from server.weather_cache import WeatherCache, RedisUnavailable


def reserve_chat_message(user: str, limit: int):
    if user.startswith("demo-") and user.endswith("@example.invalid"):
        user = "weatherly-demo-shared@example.invalid"
        limit = min(limit, 20)

    now = datetime.now(timezone.utc)
    tomorrow = (now + timedelta(days=1)).replace(
        hour=0, minute=0, second=0, microsecond=0
    )

    ttl = max(1, int((tomorrow - now).total_seconds()) + 1)

    user_id = hashlib.sha256(
        user.strip().lower().encode("utf-8")
    ).hexdigest()

    key = f"weatherly:chat:usage:{user_id}:{now.date()}"

    script = """
    local count = tonumber(redis.call('GET', KEYS[1]) or '0')
    if count >= tonumber(ARGV[1]) then
        return 0
    end
    count = redis.call('INCR', KEYS[1])
    if count == 1 then
        redis.call('EXPIRE', KEYS[1], ARGV[2])
    end
    return 1
    """

    try:
        result = WeatherCache()._command(
            "EVAL", script, 1, key, limit, ttl
        )

        if result == 0:
            raise HTTPException(
                status_code=429,
                detail=f"You have reached your daily limit of {limit} messages."
            )

        if result != 1:
            raise RedisUnavailable("Invalid usage counter response")

    except RedisUnavailable:
        raise HTTPException(
            status_code=503,
            detail="Chat usage service unavailable. Please try again later."
        ) from None
