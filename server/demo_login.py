import hashlib
import secrets
import time
from threading import Lock

from fastapi import APIRouter, HTTPException, Request

from server import course_login
from server.weather_cache import WeatherCache, RedisUnavailable

router = APIRouter(tags=["demo"])

_demo_sessions = {}
_demo_lock = Lock()


@router.post("/auth/demo")
def demo_login(request: Request):
    ip = request.client.host if request.client else "unknown"
    client_id = hashlib.sha256(ip.encode()).hexdigest()

    try:
        cache = WeatherCache()

        if not cache.allow_request(f"demo:{client_id}", 5, 3600):
            raise HTTPException(
                status_code=429,
                detail="Demo limit reached. Please try again later."
            )

        if not cache.allow_request("demo:global", 100, 86400):
            raise HTTPException(
                status_code=429,
                detail="Demo temporarily unavailable."
            )

    except RedisUnavailable:
        raise HTTPException(
            status_code=503,
            detail="Demo temporarily unavailable."
        ) from None

    now = time.time()

    with _demo_lock:
        for old_token, expires in list(_demo_sessions.items()):
            if expires <= now:
                course_login._tokens.pop(old_token, None)
                _demo_sessions.pop(old_token, None)

        email = f"demo-{secrets.token_hex(16)}@example.invalid"
        token = secrets.token_urlsafe(32)

        course_login._tokens[token] = email
        _demo_sessions[token] = now + 3600

    return {"token": token}


def expire_demo_sessions():
    now = time.time()

    with _demo_lock:
        for token, expires in list(_demo_sessions.items()):
            if expires <= now or token not in course_login._tokens:
                course_login._tokens.pop(token, None)
                _demo_sessions.pop(token, None)
