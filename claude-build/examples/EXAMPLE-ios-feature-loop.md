# Example — what `/workflow ios-feature` produces

A live run of the Conductor loop on the real Tezco iOS codebase, kept here as a reference for what the build generates end-to-end.

## Task

> Add an XCTest unit-test suite for `BuyCryptoViewModel` covering its pure validation logic (amount parsing + bounds, card length/validation, expiry). New file only — do not modify the ViewModel.

Chosen because the app had 10+ ViewModels and **zero** tests — a real gap.

## The loop (7 tasks, 15 agents, all accepted first try)

| Beat | Role | Model | Outcome |
|------|------|-------|---------|
| ① PLAN | orchestrator | **Fable** | read the real ViewModel, decomposed into 7 atomic tasks with exact acceptance criteria (precise bounds/lengths/prefixes) |
| ② EXECUTE | swift-engineer | **Opus** | wrote idiomatic `@MainActor` XCTest, instantiating the VM and driving `@Published` inputs (no mocks for pure logic) |
| ③ VERIFY | verifier | **Fable** | checked every assertion against the VM's actual implementation; every task accepted first try, no bounce |

Planned tasks: parsedAmount · isAmountFilled bounds · cleanedCard/length · validateCardNumber via isCardFilled (vendor prefixes 8600/5614/9860) · isExpiryValid date-relative · expiry formatting · wire the `tezco_iosTests` Xcode target.

## Result

`app/tezco_iosTests/Features/Crypto/` — **48 tests across 2 files** (`BuyCryptoViewModelTests.swift` 42 + `BuyCryptoViewModelExpiryFormattingTests.swift` 6), including exact boundary coverage of `parsedAmount >= 0.005 && <= 10000` (`0.005`✓ / `0.004`✗ / `10000`✓ / `10000.01`✗ / `10001`✗), comma-normalization (`1,5` → `1.5`), strict 16-digit card length, vendor-prefix acceptance, and `%02d/%02d` expiry formatting.

The final task also wired a `tezco_iosTests` target into `project.pbxproj` + a shared scheme. **Caveat:** `.pbxproj` edits cannot be verified without Xcode and are fragile — this build's policy (`Edit(**/*.pbxproj)` denied in `settings.json`) is to wire targets via Xcode/`xcodegen` instead. The pbxproj artifact is intentionally NOT mirrored here.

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
