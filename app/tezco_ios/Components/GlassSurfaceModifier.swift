import SwiftUI
// Uses Apple's native Liquid Glass (glassEffect) on iOS 26+ for a 1:1 Apple look.

struct GlassSurfaceModifier<S: InsettableShape>: ViewModifier {
    let level: GlassTokens.Level
    let shape: S
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    func body(content: Content) -> some View {
        content
            .padding(paddingForLevel)
            .background {
                backgroundLayer
                    .overlay { innerShadowOverlay }
            }
            .overlay {
                shape
                    .stroke(strokeColor, lineWidth: GlassTokens.Stroke.width)
            }
            .shadow(color: .clear, radius: 0)
    }

    /// Simulates a glass inner shadow: top-edge white highlight + bottom-edge dark shadow,
    /// both clipped inside the shape so depth reads on any background.
    private var innerShadowOverlay: some View {
        ZStack {
            // Bottom inner shadow
            shape
                .stroke(Color.black.opacity(0.09), lineWidth: 8)
                .blur(radius: 6)
                .offset(y: 3.5)
                .clipShape(shape)

            // Top inner highlight
            shape
                .stroke(Color.white.opacity(0.4), lineWidth: 4)
                .blur(radius: 3)
                .offset(y: -2)
                .clipShape(shape)
        }
        .allowsHitTesting(false)
    }

    private var paddingForLevel: EdgeInsets {
        switch level {
        case .chrome:
            return EdgeInsets(top: 10, leading: 12, bottom: 10, trailing: 12)
        case .surface, .surfaceClear:
            return GlassTokens.Padding.card
        case .element:
            return GlassTokens.Padding.pill
        }
    }

    @ViewBuilder
    private var backgroundLayer: some View {
        if reduceTransparency {
            shape.fill(Color(.secondarySystemBackground))
        } else if #available(iOS 26.0, *) {
            let base = shape.fill(Color.clear)
            switch level {
            case .chrome:
                base.glassEffect(.regular.interactive(), in: shape)
            case .surfaceClear:
                base.glassEffect(.clear, in: shape)
            case .surface, .element:
                base.glassEffect(.regular, in: shape)
            }
        } else {
            // Pre–iOS 26 fallback: ultraThinMaterial for a more transparent look.
            switch level {
            case .chrome, .surfaceClear, .surface, .element:
                shape.fill(.ultraThinMaterial)
            }
        }
    }

    private var strokeColor: Color {
        switch level {
        case .chrome:
            return Color.white.opacity(GlassTokens.Stroke.strongOpacity)
        case .surfaceClear:
            return Color.white.opacity(GlassTokens.ClearGlass.strokeOpacity)
        case .surface, .element:
            return Color.white.opacity(GlassTokens.Stroke.subtleOpacity)
        }
    }
}

extension View {
    func glassSurface<S: InsettableShape>(
        _ level: GlassTokens.Level = .surface,
        in shape: S
    ) -> some View {
        modifier(GlassSurfaceModifier(level: level, shape: shape))
    }
    func glassCard(_ level: GlassTokens.Level = .surface) -> some View {
        glassSurface(level, in: RoundedRectangle(cornerRadius: GlassTokens.Radius.card, style: .continuous))
    }
    func glassPill(_ level: GlassTokens.Level = .element) -> some View {
        glassSurface(level, in: Capsule())
    }
}
