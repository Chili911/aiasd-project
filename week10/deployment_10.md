
# Week 10 — Deployment diagram

## The diagram

```mermaid
flowchart LR
  phone["Phone: Weatherly App<br/>(Expo / React Native)"] -->|HTTPS, JSON| server["Server: FastAPI<br/>(Render)"]
  server -->|HTTPS| llm["LLM API: Gemini"]
  server -->|SMTP / TLS| mail["E-mail service: Gmail SMTP"]
  server --> memory["Server memory: Login codes and tokens"]
  store["Huawei AppGallery"] -.->|App installation| phone
  expo["Expo EAS"] -.->|APK build| store
```

## The nodes

| Node | What runs there |
|---|---|
| Phone | The Weatherly mobile application runs on Android using Expo and React Native. |
| Render | The FastAPI backend handles authentication, weather requests and chatbot requests. |
| Server memory | Login codes and authentication tokens are stored in server memory. |
| Gemini API | The AI chatbot answers weather questions and provides outfit recommendations. |
| Gmail SMTP | The email service sends 4-digit login codes to users. |
| Huawei AppGallery | The selected store for distributing Weatherly to Android users. |
| Expo EAS | Builds the Android APK for testing and distribution. |

## The key of the LLM API

The LLM API key is kept in the backend environment variables on Render. It is not included in the mobile application or committed to GitHub.
