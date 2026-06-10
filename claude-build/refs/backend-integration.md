# Backend Integration — Contract Discipline

> Configure the real backend host in `.env` / `Config.swift` after install. This ref uses placeholders.

## Setup (per environment)

- Base URL lives in `Core/Network/Config.swift`, switched by build config (dev / staging / prod).
- Set `TEZCO_API_BASE_URL` (or your env var) in an `.xcconfig` that is **gitignored**. Never hardcode.
- The companion backend is a set of microservices behind a shared JWT. The iOS app uses the same Bearer token.

## Contract discipline

1. Before adding any endpoint to `Endpoints.swift`, confirm it exists in the backend controller. If it does not → **stop and surface to the user**. Never invent a contract.
2. Keep request/response DTOs in `Core/Models/`, mirroring the backend shape.
3. TypeORM-style backends often serialize `numeric` as **String** → parse with `Decimal(string:)`, never `Double`.

## Auth flow

```
request → 401
       → POST /auth/refresh  (refresh_token from Keychain)  [once]
       → success → store new tokens in Keychain → retry original request
       → failure → AppState.signOut()
```

- `access_token` + `refresh_token` in **Keychain** only.
- `APIClient` owns the interceptor; Views and ViewModels never touch refresh logic directly.

## Secrets

- API base URLs and any keys come from gitignored `.xcconfig` / `.env`, surfaced through `Config.swift`.
- Signing keys (`.p8`, `.p12`, `.mobileprovision`), certs, and `GoogleService-Info.plist` are gitignored and never read by the agent.
