# Model Routing — The Conductor Loop

> Fable 5 plans and judges. Opus 4.8 builds. This split is the spine of the build.

## Why this split

- **Fable 5** (`claude-fable-5`) — Mythos-class, 1M ctx, strong at decomposition, holding a whole feature in head, and adversarial judgement. Expensive ($10/$50 MTok). Use it where *thinking* dominates: planning and verification.
- **Opus 4.8** (`claude-opus-4-8`) — superb executor, follows precise specs, writes clean Swift fast, cheaper per token. Use it where *output* dominates: implementation, tests, reviews of a single artifact.

Net effect: Fable's expensive tokens are spent on the two beats where judgement compounds (a bad plan or a missed bug costs 10× downstream), Opus does the bulk token-heavy writing.

## The three beats

```
①  PLAN     Fable 5    ios-orchestrator     → atomic tasks + acceptance criteria + file targets
②  EXECUTE  Opus 4.8   swift-engineer(s)    → implement each task exactly to spec   (2–4 in parallel)
            Opus 4.8   swiftui-designer     → polished SwiftUI views (design pipeline)
③  VERIFY   Fable 5    ios-verifier         → re-check vs ① criteria + run G1–G5; accept or bounce
```

Bounce protocol: Verifier returns `{accepted: false, failing: "...", fix: "..."}`. Orchestrator re-dispatches only the failing task to a fresh Opus engineer. Max 2 bounces, then surface to user.

## How it's wired

1. **settings.json** `model: claude-fable-5`, `fallbackModel: [claude-opus-4-8]`. The main loop (you) runs Fable and acts as orchestrator/verifier by default.
2. **Agent frontmatter** pins the model per role:
   - `ios-orchestrator` → `model: fable`
   - `ios-verifier` → `model: fable`
   - `swift-engineer`, `swiftui-designer`, `ios-code-reviewer`, `ios-security-reviewer`, `ios-test-engineer` → `model: opus`
3. **`/workflow ios-feature`** (`workflows/ios-feature.mjs`) runs the loop deterministically: a Fable planning agent → parallel Opus executors → Fable verifier, with the bounce loop in code.

## When to run the full loop vs. shortcut

| Task shape | Path |
|---|---|
| Feature / refactor ≥2 files, OR touches Auth / Payments / Keychain / Network / Decimal money | full `/workflow ios-feature` |
| Single SwiftUI screen, no money/auth | `swiftui-designer` (Opus) → `ios-verifier` (Fable) |
| Trivial edit <20 LOC, single file | just do it inline (you, Fable) — no agents |
| Pure exploration | 1 `Explore` agent |

## Cost guardrail

Fable burns rate limits ~2× faster than Opus. Keep Fable beats tight: the orchestrator emits *specs*, not prose essays; the verifier emits *verdicts*, not re-explanations. If a planning or verify step balloons, that's a smell — narrow it.
