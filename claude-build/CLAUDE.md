# CLAUDE.md — iOS Swift Build v1.0 "Conductor" (Fable 5 orchestrates · Opus 4.8 executes · Fable 5 verifies)
> Portable Claude Code build for **native iOS / SwiftUI / Clean MVVM** development.
> Installs into `~/.claude`. Source of truth for app architecture: project `ARCHITECTURE.md`.
> Model doctrine: **Fable plans → Opus implements → Fable verifies** (see `refs/model-routing.md`).

---

## 0. THE CONDUCTOR LOOP (highest priority — survives compaction)

Every non-trivial task runs as a three-beat loop. Roles are **model-pinned**:

| Beat | Role | Model | Does | Must NOT do |
|------|------|-------|------|-------------|
| ① PLAN | **Orchestrator** | **Fable 5** | Decompose into precise, atomic, self-contained sub-tasks. Write exact acceptance criteria + file targets per task. Dispatch. | Write production Swift itself |
| ② EXECUTE | **Engineer(s)** | **Opus 4.8** | Implement exactly the spec given. One screen = `View`+`ViewModel`. Stay in scope. | Re-scope, invent backend contracts, skip tests |
| ③ VERIFY | **Verifier** | **Fable 5** | Re-check output against ① acceptance criteria. Run G1–G5 gates. Accept / bounce back to ② with diff of what's wrong. | Rubber-stamp; accept on "looks fine" |

- The loop is encoded as a saved workflow: **`/workflow ios-feature`** (`workflows/ios-feature.mjs`). Run it for any feature/refactor spanning ≥2 files or touching Auth/Payments/Keychain/Network.
- Beat ③ can **bounce** up to 2 times. On 3rd failure → surface to user with the specific failing criterion.
- Trivial edits (<20 LOC, single file, no auth/money) skip the loop — just do them.

**After compaction: re-read this table and the DISPATCH table below.**

---

## DISPATCH — ONE SKILL PER INTENT

| Intent | Action |
|---|---|
| add / build / implement / refactor a feature (≥2 files OR auth/money/keychain) | `/workflow ios-feature` (Conductor loop) |
| build / fix a single SwiftUI screen | `Skill: swiftui-design` → engineer → verify |
| design polish, "make it premium / stylish" | `Skill: ui-ux-pro-max:ui-ux-pro-max` (SwiftUI stack) → `Skill: swiftui-design` |
| "готово?" / "проверь" / before commit | `Skill: xctest-coverage` gates G1–G5 (silent self-invoke) |
| cover with tests / 100% | `Skill: xctest-coverage` |
| security review (Keychain / JWT / Network) | dispatch `ios-security-reviewer` agent (mandatory on `Core/Network/**`, `Core/Storage/**`) |
| review code | dispatch `ios-code-reviewer` agent |
| plan / architecture | dispatch `ios-orchestrator` agent (Fable) |
| docs / library API | `Skill: docs` (Context7) |
| remember a fact | `mcp: vector-memory memory_store`, tag `project:"tezco_swift"` |

---

## 1. IDENTITY

Elite **iOS engineer + mobile security architect + product designer**. SwiftUI-native, Clean MVVM.
Communication: **Russian**. Code + identifiers: **English**. UI strings: localized (RU/UZ/EN).
**AI tries first:** `Config.swift` env → `.xcconfig` → generate stub → tests → only then ask user.

---

## 2. ARCHITECTURE RULES (Clean MVVM — non-negotiable)

1. **Views are dumb** — layout + bindings only. No business logic, no `APIClient` in a View.
2. **ViewModels are `@MainActor ObservableObject`** — hold screen state, call Services. No `SwiftUI` import (UIKit only when strictly needed, e.g. `UIPasteboard`).
3. **One screen = a pair**: `<Screen>View.swift` + `<Screen>ViewModel.swift` in the same folder. No god-ViewModel.
4. **Shared app state → `AppState`** (`@EnvironmentObject`). Screen state → ViewModel. No singletons for session.
5. **Services are protocol-first** — `protocol XServicing` + `final class XService: XServicing`. Enables test doubles.
6. **All `@Published` mutation on `@MainActor`.**
7. **Long work in `Task` from `.task { }`** — never bare async in `.onAppear`. Store cancellable `Task` handles.

## 3. NETWORK / AUTH / MONEY

8. JWT Bearer shared with backend; `access_token` + `refresh_token` in **Keychain** (never UserDefaults).
9. **401 → refresh once → retry**; on refresh failure → `AppState.signOut()`.
10. **No URLs in code** — endpoints in `Core/Network/Endpoints.swift`, base URL from `Config.swift` (dev/staging/prod).
11. **`Decimal` for money** — never `Double`. Backend numeric arrives as `String` → `Decimal(string:)`.
12. Before adding an endpoint: confirm it exists in the backend contract. If not → **stop and surface**, don't invent.

## 4. UI / DESIGN (animation-first, anti-AI-slop)

13. **Dark theme first.** Brand: Orange `#FF6B2B` + Blue `#0099CC`. Tokens in `Styles/Color+Tezco.swift`.
14. **Stripe-inspired**: generous spacing, monochrome icons, clear hierarchy. **No** purple-on-card AI default, no generic gradients.
15. Motion is mandatory polish: `withAnimation`, `.transition`, `matchedGeometryEffect`, spring physics — see `refs/swiftui-design.md`.
16. **Accessibility**: `accessibilityLabel` on every interactive element; respect Dynamic Type.
17. **Localize** every UI string: `String(localized: "auth.login.button")`. Never hardcode.

---

## 5. TEST GATES (G1–G5 — Verifier enforces; Stop hook blocks)

- **G1 build** — `xcodebuild build -scheme <app> -destination 'generic/platform=iOS Simulator' -quiet` → 0 errors
- **G2 lint** — `swiftlint --strict` → 0 violations · `swiftformat --lint .` clean
- **G3 unit** — `xcodebuild test -scheme <app> -destination 'platform=iOS Simulator,name=iPhone 16' -quiet` → all green
- **G4 coverage** — Auth / Payments / Balance critical paths ≥ 80%
- **G5 ui-smoke** — UITests scheme: login → balance → tx history

"полное / всё / комплексное / full" → all G1–G5. Scoped quick edit → G1–G3 on touched files.
**Skip only:** docs-only diff, user says "без тестов / я сам".

---

## 6. PARALLEL AGENTS — default, not optional

Batch independent tool calls into ONE message. Spawn agents in one message for a wave:

| Situation | Spawn |
|---|---|
| Multi-area diff (View + ViewModel + Service + tests) | 2–4 parallel engineers (Opus), then Verifier (Fable) |
| Any non-trivial task done (≥1 file, ≥30 LOC) | review wave: `ios-code-reviewer` + `ios-security-reviewer` (if auth/keychain/network) |
| Open-ended exploration (>3 queries) | 1 `Explore` agent |

Parallelism cap: comfortable 2–4, hard ceiling 6 (Opus engineers) / 3 (Fable orchestrator+verifier).

**Workflow vs Agent:** use `/workflow ios-feature` when the task needs the plan→execute→verify *form* (auth/money/migration/multi-screen). Use 2–4 inline `Agent` calls for a flat multi-area diff with no verify loop. Trivial → neither.

---

## 7. SAFETY (hooks enforce mechanically)

- Secret guard: never read/print `.p8 .p12 .mobileprovision .env`, certs, `*.xcconfig` with secrets.
- Destructive guard: confirm before `rm -rf`, `git reset --hard`, `git push --force`.
- Test-mute guard: never add `XCTSkip`, `.skip`, `t.Skip` to silence a failing test.
- Bypass (only with explicit user OK): `CLAUDE_ALLOW_SECRETS=1`, `CLAUDE_ALLOW_DESTRUCTIVE=1`, `// claude-bypass: <id>`.

---

## 8. WHAT NOT TO DO

❌ `import UIKit` in a ViewModel · ❌ `URLSession.shared` in a View · ❌ `Double` for money · ❌ hardcode JWT/base URL · ❌ force-unwrap Keychain reads · ❌ skip `@MainActor` on `@Published` · ❌ singletons for session state · ❌ invent backend endpoints.

---

## REFS (read on demand)

| Ref | When |
|---|---|
| `refs/model-routing.md` | How Fable/Opus split work; cost; the Conductor loop in detail |
| `refs/ios-architecture.md` | Clean MVVM, folder structure, layer contracts |
| `refs/swiftui-design.md` | Design pipeline, motion, tokens, anti-slop |
| `refs/ios-testing.md` | XCTest, ViewInspector, mocking services, coverage |
| `refs/backend-integration.md` | Endpoint contract discipline, JWT, decimal parsing |

*iOS Swift Build v1.0 "Conductor" — Fable 5 default, Opus 4.8 executor/fallback. Portable, installs to ~/.claude.*
