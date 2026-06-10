---
name: ios-feature
description: Run the Conductor loop for an iOS feature or refactor — Fable plans, Opus engineers execute in parallel, Fable verifies with bounce-back. Use when the user asks to add/build/implement/refactor an iOS feature spanning >=2 files or touching Auth/Payments/Keychain/Network. For trivial single-file edits, skip this and edit directly.
---

# iOS Feature — Conductor Loop

This skill runs the three-beat loop that is the spine of this build.

## How to run

Preferred — the deterministic workflow:

```
/workflow ios-feature
```

passing the feature goal as the argument (or call `Workflow({ name: "ios-feature", args: "<goal>" })`). The workflow:

1. **Beat ① PLAN** — `ios-orchestrator` (Fable) decomposes the goal into atomic tasks with file targets + acceptance criteria. Stops if a backend endpoint is missing.
2. **Beat ② EXECUTE** — `swift-engineer` / `swiftui-designer` (Opus) implement each task to spec, in parallel where independent.
3. **Beat ③ VERIFY** — `ios-verifier` (Fable) checks each task against its acceptance criteria + runs gates, bouncing failures back to a fresh engineer (max 2 bounces), then surfaces anything unresolved.

## Manual loop (when not using the workflow)

If you run it by hand, hold the roles and models:

- You (Fable) act as orchestrator: write the task list with exact acceptance criteria first.
- Spawn Opus engineer agents (`swift-engineer`, `swiftui-designer`) — one per task, in parallel for independent tasks, in ONE message.
- Spawn `ios-verifier` (Fable) to judge each result against its criteria and run G1–G5.
- Bounce failures; never accept on description alone.

## Guardrails

- Confirm backend contract before adding an endpoint — never invent one.
- Money = `Decimal`. Tokens = Keychain. One screen = `View`+`ViewModel`.
- Security-sensitive tasks (auth/keychain/network) also get `ios-security-reviewer`.
- Finish with gates: G1 build, G2 lint, G3 unit, +G4 coverage / +G5 ui-smoke when in scope.
