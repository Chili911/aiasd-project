
# API contract — Weather Forecasting and Avatar Styling App

| Method | Path | Request | Response | Errors | REQ |
|---|---|---|---|---|---|
| GET | /health | None | 200 {"status": "ok"} | None | — |
| POST | /auth/code | {"email": "khadija.student@example.com"} | 200 {"sent": true} | 422 wrong email format; 429 asked for code too recently | REQ-001 |
| POST | /auth/login | {"email": "khadija.student@example.com", "code": "1234"} | 200 {"token": "session_12345"} | 401 wrong or expired code; 422 email or code missing | REQ-001 |
| GET | /auth/me | None | 200 {"email": "khadija.student@example.com"} | 401 not logged in | REQ-001 |
| GET | /api/countries | No request parameters | 200 {"countries": [{"code": "TR", "name": "Türkiye"}]} | 500 internal server error if an unexpected exception occurs | REQ-002 |
| GET | /api/locations | ?query=Istanbul&country_code=TR | 200 {"locations": [...]} | 500 internal server error if an unexpected exception occurs | REQ-002 |
| GET | /api/weather | ?city=Istanbul | 200 {"city": "Istanbul", "today": {"temperature": 18, "condition": "Cloudy", "precipitation": "20%"}, "tomorrow": {"temperature": 20, "condition": "Rainy", "precipitation": "70%"}} | 422 city missing | REQ-002 |
| GET | /api/outfits | ?city=Ankara | 200 {"city": "Ankara", "today": ["Jacket", "Hoodie"], "tomorrow": ["Umbrella", "Water-resistant footwear"]} | 404 Outfit recommendations unavailable for this location | REQ-003 |
| GET | /api/avatar | ?hair=long&makeup=natural&clothing=casual | 200 {"hair": "long", "makeup": "natural", "clothing": "casual"} | 422 invalid hair, makeup, or clothing option | REQ-004 |
| POST | /chat | {"message": "What should I wear today?"}; Requires login token | 200 {"answer": "AI answer"} | 401 not logged in; 429 daily message limit reached; 503 AI service unavailable | REQ-010 |
| POST | /chat/report | {"answer": "AI answer", "reason": "Inaccurate outfit advice"}; Requires login token | 200 {"reported": true} | 401 not logged in; 422 answer missing | REQ-010 |
