# Swift Coding Rules

## Style
- Swift API Design Guidelines naming. `UpperCamelCase` types, `lowerCamelCase` members.
- `final class` by default; prefer `struct` for value semantics. Mark `let` unless mutation is needed.
- No force-unwrap (`!`) on optionals from network, Keychain, or JSON. Use `guard let` / `if let` / `??`.
- No force-`try!` except in tests with known-good fixtures.
- Prefer `async/await` over completion handlers and Combine for new code.

## SwiftUI
- Dumb views; logic in ViewModel. Keep `body` cheap; extract subviews.
- Correct property wrappers (`@StateObject` owned / `@ObservedObject` passed / `@EnvironmentObject` shared).
- Stable `id` in `ForEach`. No side-effects in `body`.

## Concurrency
- `@MainActor` on ViewModels (or mutating methods). Mutate `@Published` on main only.
- Structured concurrency; cancel tasks on disappear; avoid detached tasks unless justified.

## Money & data
- `Decimal` for all monetary values. Parse backend numeric strings with `Decimal(string:)`.
- Codable DTOs mirror backend; map to domain models in the Service layer.

## Errors
- Typed domain errors where it aids handling; surface user-facing messages localized.
- Never swallow errors silently; never `print` secrets/PII.

## Tooling
- `swiftformat .` and `swiftlint --strict` must pass. Config: `.swiftlint.yml`, `.swiftformat` at repo root.
