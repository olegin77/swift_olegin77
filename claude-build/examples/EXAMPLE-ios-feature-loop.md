# Example — what `/workflow ios-feature` produces

A live run of the Conductor loop on the real Tezco iOS codebase, kept here as a reference for what the build generates end-to-end.

## Task

> Add an XCTest unit-test suite for `BuyCryptoViewModel` covering its pure validation logic (amount parsing + bounds, card length/validation, expiry). New file only — do not modify the ViewModel.

Chosen because the app had 10+ ViewModels and **zero** tests — a real gap.

## The loop (5 agents)

| Beat | Role | Model | Outcome |
|------|------|-------|---------|
| ① PLAN | orchestrator | **Fable** | read the real ViewModel, decomposed into atomic test tasks with exact acceptance criteria (precise bounds/lengths) |
| ② EXECUTE | swift-engineer ×2 | **Opus** | wrote idiomatic `@MainActor` XCTest, instantiating the VM and driving `@Published` inputs (no mocks needed for pure logic) |
| ③ VERIFY | verifier | **Fable** | checked every assertion against the VM's actual implementation; both tasks accepted first try (no bounce) |

## Result

`app/tezco_iosTests/Features/Crypto/BuyCryptoViewModelTests.swift` — 24 tests, including exact boundary coverage of `parsedAmount >= 0.005 && <= 10000` (`0.005`✓ / `0.004`✗ / `10000`✓ / `10000.01`✗ / `10001`✗) and comma-normalization (`1,5` → `1.5`).

## Verifier verdict (`accepted: true`)

```
file_path_exact ............. pass
imports_xctest_testable ..... pass
class @MainActor final ...... pass
vm_instantiation_no_mocks ... pass
forbidden_symbols (grep 0) .. pass
assertions_match_vm_behavior  pass — each case verified vs the real implementation, no clamping in parsedAmount
vm_file_unchanged (git diff)  pass — empty diff (engineer stayed in scope)
G1 build / G2 lint / G3 unit  cannot-run (no Xcode/swiftlint/simulator on the Linux host) — reported honestly
```

**Residual-risk note from the verifier:** before G3 runs on macOS CI, add this file to the `tezco_iosTests` target in the Xcode project. (The build intentionally forbids automatic `.pbxproj` edits — wire it via Xcode or `xcodegen`.)

## Takeaway

Fable decomposes and judges; Opus implements to spec; the verifier adversarially confirms the work matches the source and stays in scope. The Xcode gates (G1/G3/G5) only run on a real Mac — everything else is enforced regardless of host.
