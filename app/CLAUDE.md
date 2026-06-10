# Tezco iOS — Project Rules
> Inherits the global iOS Swift Build (`~/.claude/CLAUDE.md`, Conductor loop). Source of truth for architecture: `ARCHITECTURE.md`.
> SwiftUI / Clean MVVM. Connects to a NestJS microservice backend over a shared JWT.

## Product
Native iOS app for Tezco — fintech / payments for Uzbekistan. Full SwiftUI, Clean MVVM, no UIKit unless required (e.g. `UIPasteboard`).

## Stack
Swift 5.9+ · SwiftUI · Clean MVVM · async/await + Task + @MainActor · UserDefaults (session) + Keychain (tokens) · URLSession + custom `APIClient` (Bearer JWT) · XCTest + ViewInspector · Xcode 15+, SwiftLint, SwiftFormat. UI strings localized RU/UZ/EN.

## Critical rules (extend global)
1. Views are dumb (layout + bindings only). ViewModels are `@MainActor ObservableObject`, no `SwiftUI` import. One screen = `View`+`ViewModel`. Shared state → `AppState`. Services protocol-first.
2. `@Published` mutated on `@MainActor`. Long work in `Task` from `.task {}`; store cancellable handles.
3. JWT Bearer shared with backend; `access_token`+`refresh_token` in **Keychain**. 401 → refresh once → retry → else `AppState.signOut()`.
4. **No URLs in code** — `Core/Network/Endpoints.swift` + base URL from `Config.swift` (dev/staging/prod), sourced from a **gitignored** `.xcconfig` / `.env`. Set `TEZCO_API_BASE_URL` there; never hardcode the host.
5. **`Decimal` for money** — backend returns numeric as String → `Decimal(string:)`. Never `Double`.
6. Dark theme first; brand Orange `#FF6B2B` + Blue `#0099CC`; Stripe-inspired, no AI-slop. Accessibility + localization mandatory.

## Backend integration
- Host, container layout, and JWT secret are environment config — **not** committed. Set them locally per the global `refs/backend-integration.md`.
- Adding a new endpoint: confirm it exists in the backend controller first. If not → **stop and surface to the user**; do not invent the contract.

## Workflows (auto)
| Trigger | Action |
|---|---|
| Edit `Features/<X>/<X>View.swift` (layout-heavy) | design pipeline (`swiftui-design` + `ui-ux-pro-max`) |
| Edit `Features/<X>/<X>ViewModel.swift` | sibling `<X>ViewModelTests.swift` must exist/be added |
| Edit `Core/Network/**` or `Core/Storage/**` | `ios-security-reviewer` mandatory |
| Feature ≥2 files / auth / money | `/workflow ios-feature` (Conductor loop) |

## Test gates
G1 build · G2 `swiftlint --strict` + `swiftformat --lint` · G3 `xcodebuild test` · G4 coverage ≥80% (Auth/Payments/Balance) · G5 UITests smoke (login → balance → tx history).

## What NOT to do
❌ `UIKit` in a ViewModel · ❌ `URLSession.shared` in a View · ❌ `Double` for money · ❌ hardcode JWT/base URL · ❌ force-unwrap Keychain reads · ❌ skip `@MainActor` on `@Published` · ❌ singletons for session · ❌ invent backend contracts.

## Memory
Tag vector-memory stores with `project:"tezco_swift"`.
