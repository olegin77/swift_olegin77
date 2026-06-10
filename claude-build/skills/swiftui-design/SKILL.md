---
name: swiftui-design
description: Design pipeline for building premium, animated, accessible SwiftUI screens. Use when creating or polishing any SwiftUI View/Component, or when the user asks to make the app more stylish/premium/optimized. Enforces design tokens, motion, dark-theme-first, and anti-AI-slop rules.
---

# SwiftUI Design Pipeline

Produce screens that look expensive and feel alive. Layers apply in order.

## L0 — Direction
- Default to the Tezco system: **dark theme first**, Orange `#FF6B2B` + Blue `#0099CC`, Stripe-clean spacing, monochrome icons.
- For a fresh or ambiguous direction, consult `Skill: ui-ux-pro-max:ui-ux-pro-max` with stack **SwiftUI**.

## L1 — Tokens (never inline literals)
- Color: semantic tokens in `Styles/Color+Tezco.swift`. No raw hex in a View.
- Spacing scale: 4 / 8 / 12 / 16 / 24 / 32. No magic numbers.
- Typography: type tokens; correct hierarchy; real `–` `—` and curly quotes in copy.
- Corner radius, shadow, elevation: from the token set, consistent across screens.

## L2 — Structure
- Dumb View: layout + bindings only; all logic in the ViewModel.
- Compose small subviews; keep `body` cheap (no heavy compute, stable `ForEach` ids).
- Reuse `Components/` atoms before creating new ones.

## L3 — Motion (mandatory polish)
- State changes via `withAnimation(.spring(response:dampingFraction:))`.
- `.transition(...)` for insert/remove; `matchedGeometryEffect` for hero/shared-element moves.
- `.symbolEffect` / `.contentTransition(.numericText())` for SF Symbols and changing numbers.
- Respect `@Environment(\.accessibilityReduceMotion)` — fall back to a cross-fade or none.

## L4 — Accessibility & i18n
- `accessibilityLabel` (and `accessibilityValue`/`accessibilityHint` where useful) on every interactive element.
- Dynamic Type supported; min 44pt tap targets.
- Every visible string via `String(localized: "screen.element")`. Never hardcode copy.

## L5 — Verify
- `#Preview` for light + dark, plus loading and error states.
- Build: `xcodebuild build -scheme <app> -destination 'generic/platform=iOS Simulator' -quiet`.
- Optional visual check via Playwright/simulator screenshot for regressions.

## Anti-slop (reject these defaults)
- ❌ Purple-on-white cards · ❌ generic full-bleed linear gradients · ❌ everything centered · ❌ uniform 16px-everywhere spacing · ❌ default system fonts with no hierarchy · ❌ emoji as icons.
