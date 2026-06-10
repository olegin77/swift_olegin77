# iOS Architecture — Clean MVVM

> Project source of truth is the app's own `ARCHITECTURE.md`. This ref is the build's working contract.

## Folder structure

```
<App>/
├── App/                 # shell & navigation: ContentView (auth vs main), AuthFlowView, MainTabView
├── Core/
│   ├── Models/          # domain entities + DTOs
│   ├── Network/         # APIClient, Endpoints.swift, Config.swift (env base URLs)
│   ├── Storage/         # Keychain, UserDefaults wrappers
│   ├── Services/        # AuthService, BalanceService, ... (protocol-first)
│   └── Extensions/
├── Features/<Feature>/  # <Feature>View.swift + <Feature>ViewModel.swift + Models/
├── Components/          # reusable UI atoms
├── Styles/              # Color+Tezco, typography, spacing tokens
└── Resources/           # Assets, Localizable.strings, lotties
```

## Layer contracts

| Layer | Owns | May import | Must not |
|-------|------|-----------|----------|
| View | layout, bindings | SwiftUI | business logic, APIClient, URLSession |
| ViewModel | screen state, orchestration | Foundation (UIKit only if needed) | SwiftUI |
| Service | one domain capability, behind a protocol | Network, Storage | UI, view state |
| AppState | shared session/app state (`@EnvironmentObject`) | Services | per-screen state |

## The pair rule

One screen = `<Screen>View` + `<Screen>ViewModel` in the same folder. State that is shared across screens goes to `AppState`. No god-ViewModel, no singletons for session.

## Concurrency

- `@MainActor final class XViewModel: ObservableObject`. Mutate `@Published` on the main actor only.
- Property wrappers: `@StateObject` (the view that owns it) · `@ObservedObject` (passed in) · `@EnvironmentObject` (AppState).
- Long work in `Task` started from `.task {}`. Store cancellable handles; cancel on navigation away.

## Dependency injection

Services are protocols (`protocol AuthServicing`), implemented by `final class AuthService: AuthServicing`. ViewModels receive them via init. Tests inject `MockAuthService`.
