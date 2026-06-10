# SwiftUI Design — Motion, Tokens, Anti-Slop

Companion to `Skill: swiftui-design`. Concrete patterns.

## Tokens

```swift
// Styles/Color+Tezco.swift — semantic, not raw hex at call sites
extension Color {
    static let tzBrand      = Color(hex: 0xFF6B2B)   // orange
    static let tzAccent     = Color(hex: 0x0099CC)   // blue
    static let tzBackground = Color(hex: 0x0B0B0F)   // dark-first
    static let tzSurface    = Color(hex: 0x16161C)
    static let tzTextPrimary   = Color.white.opacity(0.92)
    static let tzTextSecondary = Color.white.opacity(0.60)
}
enum Spacing { static let xs=4.0, sm=8.0, md=12.0, lg=16.0, xl=24.0, xxl=32.0 }
```

## Motion patterns

```swift
withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { isExpanded.toggle() }

.transition(.move(edge: .bottom).combined(with: .opacity))

// shared element between two layouts
.matchedGeometryEffect(id: card.id, in: namespace)

// changing numbers (balances)
Text(balance, format: .currency(code: "UZS"))
    .contentTransition(.numericText())

// SF Symbols
Image(systemName: "checkmark.circle.fill").symbolEffect(.bounce, value: didSucceed)
```

Respect reduce-motion:
```swift
@Environment(\.accessibilityReduceMotion) private var reduceMotion
withAnimation(reduceMotion ? nil : .spring()) { ... }
```

## Premium feel checklist
- Generous negative space; asymmetric, intentional layout (not everything centered).
- One clear focal point per screen; strong type hierarchy.
- Monochrome icons; brand color used sparingly for emphasis/CTA only.
- Subtle depth: soft shadows or material backgrounds (`.ultraThinMaterial`), not heavy drop shadows.
- Skeleton/redacted placeholders for loading, not spinners-only.

## Anti-slop (reject)
❌ purple-on-white cards · ❌ full-bleed rainbow/linear gradients · ❌ uniform 16px everywhere · ❌ emoji as UI icons · ❌ default font weights with no hierarchy · ❌ centered everything.

## Verify
`#Preview` for light + dark + loading + error. Optional simulator screenshot via Playwright MCP for visual regression.
