# Tezco iOS — Clean MVVM & Folder Structure

This document describes the **Clean MVVM** pattern and **folder layout** used in the project.

---

## 1. Clean MVVM Overview

- **Model**: Domain entities and DTOs. Lives in `Core/Models` (shared) or `Features/<Feature>/Models` (feature-specific).
- **View**: SwiftUI views — layout and bindings only. No business logic, no direct service/API calls. Binds to ViewModel state and calls ViewModel actions.
- **ViewModel**: `ObservableObject` (usually subclass of `BaseViewModel`). Holds screen state and business logic. Uses Services/Repositories; does not import SwiftUI (UIKit only when needed, e.g. `UIPasteboard`).

Rules:

- Views use `@StateObject` for the screen’s ViewModel (you own it), or `@ObservedObject` when the ViewModel is passed from a parent.
- ViewModels call Services/Network; they do not hold View types or SwiftUI-specific APIs.
- Shared app state lives in `AppState`; screen-specific state lives in ViewModels.
- Each **screen** is a pair: **ScreenNameView** (View) + **ScreenNameViewModel** (ViewModel), in the same folder.

---

## 2. Folder Structure

```
tezco_ios/
├── App/                              # App shell & navigation
│   ├── ContentView.swift             # Root: auth vs main flow
│   ├── AuthFlowView.swift            # Auth flow (splash → login → …)
│   └── MainTabView.swift             # Tab container + tab content views
│
├── Core/
│   ├── Architecture/                 # MVVM base & protocols
│   │   ├── ViewModelState.swift      # ViewModelState<Value,Failure>, LoadingState
│   │   ├── ViewModelProtocol.swift   # ViewModelProtocol (onAppear, etc.)
│   │   └── BaseViewModel.swift       # BaseViewModel (load, refresh, runWithState)
│   ├── Data/                         # Data layer (optional grouping)
│   │   ├── Network/                  # APIClient, APIConfig, APIError
│   │   ├── Storage/                  # StorageService, StorageKeys
│   │   └── Services/                 # AccountService, AuthService, etc.
│   ├── Models/                       # Shared DTOs & domain models
│   └── State/                        # AppState
│
├── Features/
│   ├── Auth/
│   │   ├── Splash/
│   │   │   ├── SplashView.swift
│   │   │   └── SplashViewModel.swift
│   │   ├── Login/
│   │   │   ├── LoginView.swift
│   │   │   └── LoginViewModel.swift
│   │   └── … (one folder per screen: View + ViewModel)
│   │
│   ├── Home/
│   │   ├── HomeView.swift            # Thin view + optional local components
│   │   ├── HomeViewModel.swift
│   │   └── Components/               # (optional) BalanceCardSection, etc.
│   │
│   ├── Profile/
│   │   ├── ProfileView.swift
│   │   ├── ProfileViewModel.swift
│   │   └── Components/               # (optional) ProfileCard, Section, etc.
│   │
│   ├── Transfers/
│   │   ├── TransfersView.swift
│   │   ├── TransfersViewModel.swift
│   │   └── Components/               # (optional) RecipientCard, SearchBar, etc.
│   │
│   ├── Scan/
│   │   ├── ScanView.swift
│   │   └── ScanViewModel.swift
│   │
│   ├── Crypto/
│   │   ├── Exchange/
│   │   │   ├── ExchangeView.swift
│   │   │   └── ExchangeViewModel.swift
│   │   ├── BuyCrypto/, SendCrypto/, … (per screen when needed)
│   │   └── … (shared: CryptoHistoryModels, ExchangeTypes, sections)
│   │
│   └── KYC/
│       ├── PersonalData/
│       │   ├── PersonalDataView.swift
│       │   └── PersonalDataViewModel.swift
│       └── PhotoIdentity/
│           ├── PhotoIdentityView.swift
│           └── PhotoIdentityViewModel.swift
│
├── Shared/                           # (optional) or keep at root
│   ├── Components/                   # Reusable UI (Header, CustomTabBar, etc.)
│   ├── Styles/                       # Colors, Fonts
│   └── Resources/                    # Strings, assets
│
├── ContentView.swift                 # Can stay at root or move to App/
├── tezco_iosApp.swift
└── Info.plist
```

Conventions:

- **One folder per screen** under a feature: `Feature/ScreenName/View.swift` + `ViewModel.swift`.
- **Naming**: View = `*View` or `*ScreenView`; ViewModel = `*ViewModel`.
- **Shared UI** within a feature: `Feature/Components/` or next to the screen (e.g. `ExchangeBalanceCardSection` in Crypto).

---

## 3. Core Architecture

### 3.1 ViewModelState

- **`ViewModelState<Value, Failure>`**: `idle | loading | loaded(Value) | failed(Failure)` for generic async state.
- **`LoadingState`**: `isLoading` + `errorMessage` when you don’t need a generic value.

### 3.2 ViewModelProtocol

- **`ViewModelProtocol`**: `ObservableObject` + optional `onAppear()`.
- Use for typing and consistency; implement `onAppear()` when the screen needs one-time setup (e.g. load data).

### 3.3 BaseViewModel

- **`BaseViewModel`**: `@MainActor`, `ViewModelProtocol`, with:
  - `loadingState: LoadingState`
  - `isRefreshing`
  - `load()` (override for “what to load on refresh”)
  - `refresh()` (sets `isRefreshing`, calls `load()`)
  - `runWithState(block:)` for “run async block and update loading/error”

Subclass for screen ViewModels and override `load()` and/or `onAppear()` as needed.

---

## 4. ViewModel Template

```swift
import Foundation

@MainActor
final class MyScreenViewModel: BaseViewModel {

    @Published var items: [Item] = []
    @Published var selectedItem: Item?

    override func onAppear() {
        loadInitial()
    }

    override func load() async {
        await loadItems()
    }

    func loadInitial() {
        Task { await loadItems() }
    }

    func refreshData() async {
        await refresh()  // uses load() + isRefreshing
    }

    private func loadItems() async {
        // Use services, update @Published
    }
}
```

- **`onAppear()`**: First-time load (and navigation setup if kept in ViewModel).
- **`load()`**: Logic for “refresh” (pull-to-refresh calls `refresh()` → `load()`).
- **`refreshData()`**: Wrapper so the View calls `await viewModel.refreshData()` from `.refreshable { }`.

---

## 5. View Template

Views stay thin: bind to the ViewModel and forward actions.

```swift
struct MyScreenView: View {
    @StateObject private var viewModel = MyScreenViewModel()

    var body: some View {
        Content(…)
            .onAppear { viewModel.onAppear() }
            .refreshable { await viewModel.refreshData() }
    }
}
```

- Prefer **`@StateObject`** for the ViewModel (you own it).
- Use **`@ObservedObject`** when the ViewModel is passed in from a parent.

---

## 6. Tab vs Screen Naming

- **Tab container**: Wraps `NavigationStack { ScreenView() }` (e.g. `HomeTabView`, `ProfileTabView`). Used in `MainTabView` for tab content.
- **Screen**: The actual MVVM screen: `HomeView` + `HomeViewModel`, `ProfileView` + `ProfileViewModel`, etc.

---

## 7. Dependency Injection (optional)

ViewModels currently use shared instances (e.g. `AccountService.shared`). For tests and clearer dependencies you can later:

- Add initializers like `init(accountService: AccountService, …)` to ViewModels.
- Inject services from a root container or via environment.

The current “one ViewModel per screen, no SwiftUI in ViewModels” setup makes this refactor straightforward.

---

## 8. Checklist for New Screens

1. Add **Feature/ScreenName/** with **ScreenNameView.swift** and **ScreenNameViewModel.swift**.
2. Create **ScreenNameViewModel** (subclass `BaseViewModel` when you need loading/refresh).
3. Implement **`onAppear()`** and **`load()`** (and **`refreshData()`** if the screen supports pull-to-refresh).
4. Create **ScreenNameView** with **`@StateObject var viewModel = ScreenNameViewModel()`** and only bind/call actions.
5. Register the screen in navigation/tabs (e.g. in `MainTabView` or your routing module).
