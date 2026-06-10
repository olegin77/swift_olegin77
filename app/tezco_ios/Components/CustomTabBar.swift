import SwiftUI

struct CustomTabBar: View {
    @Binding var selectedTab: Int
    var onSelectedTabTappedAgain: ((Int) -> Void)? = nil
    var onScanTabTapped: (() -> Void)? = nil
    @ObservedObject private var localization = Localization.shared
    @ObservedObject private var appTheme = AppTheme.shared
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: 0) {
            TabBarItem(
                icon: "dashboard",
                selectedIcon: "dashboardSelected",
                label: "tabs.home".localized,
                isSelected: selectedTab == 0,
                action: { tap(0) }
            )
            TabBarItem(
                icon: "transform",
                selectedIcon: "transformSelected",
                label: "tabs.transfers".localized,
                isSelected: selectedTab == 1,
                action: { tap(1) }
            )
            Button(action: { onScanTabTapped?() }) {
                Image("scan-barcode")
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .foregroundColor(.white)
            }
            .frame(width: 64, height: 64)
            .background(Color(hex: "#025D60"))
            .clipShape(Circle())
            .frame(maxWidth: .infinity)
            TabBarItem(
                icon: "crypto",
                selectedIcon: "cryptoSelected",
                label: "tabs.crypto".localized,
                isSelected: selectedTab == 3,
                action: { tap(3) }
            )
            TabBarItem(
                icon: "trading",
                selectedIcon: "trading",
                label: "tabs.trading".localized,
                isSelected: selectedTab == 4,
                action: { tap(4) }
            )
        }
        .frame(width: 360, height: 64)
        .padding(5)
        .background { tabBarGlass }
        .clipShape(Capsule())
        .overlay(Capsule().stroke(Color.white.opacity(0.35), lineWidth: 1))
    }

    @ViewBuilder
    private var tabBarGlass: some View {
        if #available(iOS 26.0, *) {
            Capsule()
                .fill(Color.clear)
                .glassEffect(.regular.interactive(), in: Capsule())
        } else if colorScheme == .dark {
            Capsule()
                .fill(Color.white.opacity(0.07))
        } else {
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay {
                    ZStack {
                        Capsule()
                            .stroke(Color.black.opacity(0.09), lineWidth: 8)
                            .blur(radius: 6)
                            .offset(y: 3.5)
                            .clipShape(Capsule())
                        Capsule()
                            .stroke(Color.white.opacity(0.4), lineWidth: 4)
                            .blur(radius: 3)
                            .offset(y: -2)
                            .clipShape(Capsule())
                    }
                    .allowsHitTesting(false)
                }
        }
    }

    private func tap(_ index: Int) {
        if selectedTab == index { onSelectedTabTappedAgain?(index) } else { selectedTab = index }
    }
}

struct TabBarItem: View {
    let icon: String
    let selectedIcon: String
    let label: String
    let isSelected: Bool
    let action: () -> Void

    @Environment(\.colorScheme) private var colorScheme

    private var activeColor: Color { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }
    private var inactiveColor: Color { Color(hex: "#B8BABC") }
    private var selectedBg: Color { colorScheme == .dark ? Color.white.opacity(0.05) : Color.black.opacity(0.05) }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Image(isSelected ? selectedIcon : icon)
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .foregroundColor(isSelected ? activeColor : inactiveColor)
                Text(label)
                    .font(.system(size: 8, weight: .medium))
                    .foregroundColor(isSelected ? activeColor : inactiveColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(width: 64, height: 64)
            .background(isSelected ? selectedBg : Color.clear)
            .clipShape(Circle())
        }
        .frame(maxWidth: .infinity)
    }
}
