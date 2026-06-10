---
name: xctest-coverage
description: iOS test gates and coverage. Use before declaring work done, before commit, or when the user says "готово / проверь / протестируй / cover with tests / 100%". Runs G1–G5 strictly — failing gates may not be skipped or muted.
---

# XCTest Coverage & Gates

Strict gates. A failing gate is a finding, never an obstacle to silence.

## Gates

| Gate | Command | Pass = |
|------|---------|--------|
| **G1 build** | `xcodebuild build -scheme <app> -destination 'generic/platform=iOS Simulator' -quiet` | 0 errors |
| **G2 lint** | `swiftlint --strict` and `swiftformat --lint .` | 0 violations |
| **G3 unit** | `xcodebuild test -scheme <app> -destination 'platform=iOS Simulator,name=iPhone 16' -quiet` | all green |
| **G4 coverage** | `xcodebuild test ... -enableCodeCoverage YES` then `xcrun xccov view --report --json <result>.xcresult` | Auth/Payments/Balance ≥ 80% |
| **G5 ui-smoke** | UITests scheme: login → balance → tx history | flow passes |

## Scope rules

- **Full run** (all G1–G5): user says "полное / всё / комплексное / full / everything", or change touches Auth / money / Keychain / network.
- **Min run** (G1–G3 on touched files): scoped quick edits.
- **Skip entirely**: docs-only diff, or user says "без тестов / я сам".

## Writing the tests

- ViewModel/Service tests: inject a protocol mock (`MockXService: XServicing`), assert state transitions, cover the 401-refresh path, `Decimal` parsing, nil/empty, cancellation. `@MainActor` test methods for `@MainActor` ViewModels.
- Money assertions use `Decimal`, never float compare.
- UI smoke uses accessibility identifiers.

## Hard rule

Never add `XCTSkip`, `.skip`, `@available`-gated emptiness, or comment-out to make a gate green. Fix the code or surface the failure with the actual output.
