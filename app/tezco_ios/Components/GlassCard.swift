import SwiftUI
// Ensure GlassTokens is in scope

struct GlassCard<Content: View>: View {
    let content: Content
    var level: GlassTokens.Level = .surface

    init(level: GlassTokens.Level = .surface, @ViewBuilder content: () -> Content) {
        self.level = level
        self.content = content()
    }

    var body: some View {
        content
            .glassCard(level)
    }
}
