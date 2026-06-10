import SwiftUI

enum GlassTokens {
    // Shape
    enum Radius {
        static let card: CGFloat = 28
        static let pill: CGFloat = 999
        static let sheet: CGFloat = 34
    }
    // Spacing
    enum Padding {
        static let card = EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16)
        static let pill = EdgeInsets(top: 10, leading: 14, bottom: 10, trailing: 14)
        static let iconButton: CGFloat = 12
    }
    // Strokes and highlights
    enum Stroke {
        static let width: CGFloat = 1
        static let subtleOpacity: Double = 0.22
        static let strongOpacity: Double = 0.35
    }
    // Shadows (keep them soft, Liquid Glass already adds depth)
    enum Shadow {
        static let radius: CGFloat = 18
        static let y: CGFloat = 8
        static let opacity: Double = 0.18
    }
    // "Levels" of glass — map to Apple's GlassEffectStyle in GlassSurfaceModifier:
    // chrome → .regular.interactive(), surfaceClear → .clear, surface/element → .regular
    enum Level: CaseIterable {
        case chrome        // toolbars, floating controls (Apple: interactive)
        case surface       // cards, panels
        case surfaceClear  // transparent glass (Apple: .clear style)
        case element       // small buttons, chips
    }

    // Transparent glass (surfaceClear)
    enum ClearGlass {
        static let materialOpacity: Double = 0.72
        static let strokeOpacity: Double = 0.22
    }
}
