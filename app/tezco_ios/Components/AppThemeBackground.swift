import SwiftUI

private struct TabActiveKey: EnvironmentKey {
    static let defaultValue: Bool = true
}

extension EnvironmentValues {
    var tabIsActive: Bool {
        get { self[TabActiveKey.self] }
        set { self[TabActiveKey.self] = newValue }
    }
}

struct AppThemeBackground: View {
    @ObservedObject private var theme = AppTheme.shared
    @Environment(\.tabIsActive) private var isActive

    var body: some View {
        if theme.animationName == AppTheme.noAnimation {
            Color.clear
        } else {
            animationContent
        }
    }

    @ViewBuilder
    private var animationContent: some View {
        switch theme.position {
        case .fullScreen:
            LottieView(animationName: theme.animationName, speed: theme.speed, contentMode: .scaleAspectFill, resumeTrigger: theme.resumeTrigger, isActive: isActive)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
        case .top:
            VStack(spacing: 0) {
                LottieView(animationName: theme.animationName, speed: theme.speed, contentMode: .scaleAspectFill, resumeTrigger: theme.resumeTrigger, isActive: isActive)
                    .frame(maxWidth: .infinity)
                    .frame(maxHeight: UIScreen.main.bounds.height * 0.5)
                    .ignoresSafeArea(edges: .top)
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .ignoresSafeArea(edges: .top)
        case .center:
            LottieView(animationName: theme.animationName, speed: theme.speed, contentMode: .scaleAspectFill, resumeTrigger: theme.resumeTrigger, isActive: isActive)
                .frame(maxWidth: .infinity)
                .frame(maxHeight: .infinity)
        case .bottom:
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                LottieView(animationName: theme.animationName, speed: theme.speed, contentMode: .scaleAspectFill, resumeTrigger: theme.resumeTrigger, isActive: isActive)
                    .frame(maxWidth: .infinity)
                    .frame(maxHeight: UIScreen.main.bounds.height * 0.5)
                    .ignoresSafeArea(edges: .bottom)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .ignoresSafeArea(edges: .bottom)
        }
    }
}
