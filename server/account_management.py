import hashlib
import json

from fastapi import APIRouter, Depends, HTTPException
from server import course_login
from server.weather_cache import WeatherCache, RedisUnavailable

router = APIRouter(tags=["account"])


@router.post("/account/delete")
def delete_account(
    user: str = Depends(course_login.current_user),
):
    email = user.strip().lower()
    user_id = hashlib.sha256(email.encode("utf-8")).hexdigest()
    cache = WeatherCache()

    try:
        cursor = "0"

        while True:
            result = cache._command(
                "SCAN", cursor,
                "MATCH", "weatherly:chat:report:*",
                "COUNT", 100
            )

            cursor, keys = result

            for key in keys:
                raw = cache._command("GET", key)

                if raw:
                    report = json.loads(raw)

                    if report.get("user_id") == user_id:
                        cache._command("DEL", key)

            if str(cursor) == "0":
                break

        # Keep temporary abuse-prevention counters until
        # their existing expiry to prevent quota bypass.

    except (RedisUnavailable, ValueError, TypeError):
        raise HTTPException(
            status_code=503,
            detail="Account deletion unavailable. Please try again."
        ) from None

    course_login._pending.pop(email, None)
    course_login._wrong.pop(email, None)
    course_login._locked_until.pop(email, None)

    for token, owner in list(course_login._tokens.items()):
        if owner == email:
            course_login._tokens.pop(token, None)

    return {"deleted": True}
