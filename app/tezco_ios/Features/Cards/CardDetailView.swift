import SwiftUI

struct CardDetailView: View {
    let card: Card
    @State private var isFrozen = false
    @State private var showFillCard = false
    @State private var showBuyCrypto = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @ObservedObject private var appTheme = AppTheme.shared

    private var bgColor: Color {
        colorScheme == .dark ? Color(hex: "#0E0E0E") : Color(hex: "#EFF2F5")
    }
    private var primaryText: Color {
        colorScheme == .dark ? .white : Color(hex: "#0E0E0E")
    }
    private var secondaryText: Color {
        colorScheme == .dark ? Color.white.opacity(0.6) : Color(hex: "#0E0E0E").opacity(0.6)
    }
    private var iconBg: Color {
        colorScheme == .dark ? Color(hex: "#2A2A2A") : Color(hex: "#E6E9EB")
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {
                bgColor.ignoresSafeArea()

                if appTheme.animationName != AppTheme.noAnimation {
                    LottieView(
                        animationName: appTheme.animationName,
                        speed: appTheme.speed,
                        contentMode: .scaleAspectFill,
                        resumeTrigger: appTheme.resumeTrigger
                    )
                    .frame(maxWidth: .infinity)
                    .frame(height: geo.size.height * 0.6)
                    .clipped()
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .ignoresSafeArea()
                }

                VStack(spacing: 0) {
                    Spacer()
                    bgColor
                        .frame(height: geo.size.height * 0.52 + geo.safeAreaInsets.bottom)
                        .clipShape(RoundedCorner(radius: 24, corners: [.topLeft, .topRight]))
                }
                .ignoresSafeArea(edges: .bottom)

                VStack(spacing: 0) {
                    ScrollView {
                        VStack(spacing: 0) {
                            cardPreview
                                .padding(.horizontal, 16)
                                .padding(.top, 16)
                            actionButtons
                                .padding(.horizontal, 16)
                                .padding(.top, 12)
                                .padding(.bottom, 24)
                            menuList
                        }
                        .padding(.bottom, geo.safeAreaInsets.bottom + 20)
                    }
                    .scrollIndicators(.hidden)
                }
            }
        }
        .navigationTitle("card.detail.title".localized)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { AppState.shared.isTabBarHidden = true }
        .onDisappear { AppState.shared.isTabBarHidden = false }
        .navigationDestination(isPresented: $showFillCard) {
            FillCardView(cards: [card])
        }
        .navigationDestination(isPresented: $showBuyCrypto) {
            BuyCryptoView()
        }
    }

    // MARK: - Card Preview

    private var cardPreview: some View {
        VStack(alignment: .leading, spacing: 32) {
            HStack {
                Text("card.detail.balance".localized)
                    .font(.urbanist(size: 16, weight: .medium))
                    .foregroundColor(primaryText)
                    .tracking(-0.16)
                Spacer()
                networkBadgeLarge(card.network)
            }

            HStack(alignment: .bottom, spacing: 6) {
                Text(card.balanceAmount)
                    .font(.urbanist(size: 28, weight: .semibold))
                    .foregroundColor(primaryText)
                    .tracking(-0.56)
                Text(card.currency)
                    .font(.urbanist(size: 16, weight: .regular))
                    .foregroundColor(secondaryText)
                    .tracking(-0.32)
                    .padding(.bottom, 3)
            }

            HStack {
                Text(card.cardNumber)
                    .font(.urbanist(size: 16, weight: .regular))
                    .foregroundColor(primaryText)
                    .tracking(-0.32)
                Spacer()
                HStack(spacing: 16) {
                    Text(card.expiryDate)
                        .font(.urbanist(size: 16, weight: .regular))
                        .foregroundColor(primaryText)
                        .tracking(-0.32)
                    networkBadgeSmall(card.network, height: 16)
                }
            }
        }
        .padding(24)
        .glassSurface(.surface, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .background(card.network.tintColor.opacity(0.32), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        HStack(spacing: 10) {
            actionButton(imageName: nil, sfSymbol: "arrow.down.circle", title: "fill.card.button".localized) {
                showFillCard = true
            }
            actionButton(imageName: nil, sfSymbol: "creditcard", title: "card.detail.buyUsdt".localized) {
                showBuyCrypto = true
            }
        }
    }

    private func actionButton(imageName: String?, sfSymbol: String?, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Group {
                    if let name = imageName {
                        Image(name)
                            .resizable()
                            .scaledToFit()
                    } else if let symbol = sfSymbol {
                        Image(systemName: symbol)
                            .font(.system(size: 20, weight: .medium))
                    }
                }
                .frame(width: 24, height: 24)
                .foregroundColor(primaryText)

                Text(title)
                    .font(.urbanist(size: 16, weight: .medium))
                    .foregroundColor(primaryText)
                    .tracking(-0.32)
            }
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    // MARK: - Menu List

    private var menuList: some View {
        VStack(spacing: 0) {
            menuRow(
                icon: .custom("card"),
                title: "card.detail.cardData".localized,
                subtitle: "card.detail.cardDataSubtitle".localized,
                trailing: .eye
            )
            separator
            menuRow(
                icon: .system("sun.max"),
                title: "card.detail.freeze".localized,
                subtitle: isFrozen ? "card.detail.freezeOn".localized : "card.detail.freezeOff".localized,
                trailing: .toggle
            )
            separator
            menuRow(
                icon: .system("clock"),
                title: "card.detail.transactionHistory".localized,
                trailing: .arrow
            )
            separator
            menuRow(
                icon: .custom("faq"),
                title: "card.detail.faq".localized,
                trailing: .arrow
            )
            separator
            menuRow(
                icon: .custom("invoice-01"),
                title: "card.detail.requisites".localized,
                trailing: .arrow
            )
            separator
            menuRow(
                icon: .system("trash"),
                title: "card.detail.deleteCard".localized,
                iconTint: Color(hex: "#AE212C"),
                trailing: .arrow
            )
        }
        .background(bgColor)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .padding(.horizontal, 0)
    }

    private var separator: some View {
        Divider()
            .padding(.leading, 72)
    }

    // MARK: - Menu Row

    private enum MenuIcon {
        case system(String)
        case custom(String)
    }

    private enum MenuTrailing {
        case arrow, eye, toggle
    }

    private func menuRow(
        icon: MenuIcon,
        title: String,
        subtitle: String? = nil,
        iconTint: Color? = nil,
        trailing: MenuTrailing
    ) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(iconBg)
                    .frame(width: 44, height: 44)
                Group {
                    switch icon {
                    case .system(let name):
                        Image(systemName: name)
                            .font(.system(size: 18))
                    case .custom(let name):
                        Image(name)
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                    }
                }
                .foregroundColor(iconTint ?? primaryText)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.urbanist(size: 16, weight: .regular))
                    .foregroundColor(primaryText)
                    .tracking(-0.32)
                if let sub = subtitle {
                    Text(sub)
                        .font(.urbanist(size: 14, weight: .regular))
                        .foregroundColor(secondaryText)
                        .tracking(-0.28)
                }
            }

            Spacer()

            switch trailing {
            case .arrow:
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(hex: "#B8BABC"))
            case .eye:
                Image("eye")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .foregroundColor(Color(hex: "#B8BABC"))
            case .toggle:
                Toggle("", isOn: $isFrozen)
                    .labelsHidden()
                    .tint(Color(hex: "#3D9CFF"))
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 64)
        .contentShape(Rectangle())
        .onTapGesture {
            if case .toggle = trailing { isFrozen.toggle() }
        }
    }

    // MARK: - Network Badges

    @ViewBuilder
    private func networkBadgeLarge(_ network: CardNetwork) -> some View {
        switch network {
        case .visa:
            Text("VISA")
                .font(.urbanist(size: 22, weight: .bold))
                .foregroundColor(primaryText)
                .tracking(1.5)
        case .mastercard:
            ZStack {
                Circle()
                    .fill(Color(hex: "#FF671D"))
                    .frame(width: 28, height: 28)
                    .offset(x: -8)
                Circle()
                    .fill(colorScheme == .dark ? Color.white.opacity(0.85) : Color(hex: "#1A0000").opacity(0.88))
                    .frame(width: 28, height: 28)
                    .offset(x: 8)
            }
            .frame(width: 56)
        case .humo:
            Text("HUMO")
                .font(.urbanist(size: 18, weight: .bold))
                .foregroundColor(primaryText)
        case .uzcard:
            Text("UZCARD")
                .font(.urbanist(size: 16, weight: .bold))
                .foregroundColor(primaryText)
        case .other:
            EmptyView()
        }
    }

    @ViewBuilder
    private func networkBadgeSmall(_ network: CardNetwork, height: CGFloat) -> some View {
        switch network {
        case .mastercard:
            ZStack {
                Circle()
                    .fill(Color(hex: "#FF671D"))
                    .frame(width: height, height: height)
                    .offset(x: -(height * 0.28))
                Circle()
                    .fill(colorScheme == .dark ? Color.white.opacity(0.85) : Color(hex: "#1A0000").opacity(0.88))
                    .frame(width: height, height: height)
                    .offset(x: height * 0.28)
            }
            .frame(width: height * 2.0)
        case .visa:
            Text("VISA")
                .font(.urbanist(size: height * 0.72, weight: .bold))
                .foregroundColor(primaryText)
                .tracking(1.2)
        case .humo:
            Text("HUMO")
                .font(.urbanist(size: height * 0.68, weight: .bold))
                .foregroundColor(primaryText)
        case .uzcard:
            Text("UZCARD")
                .font(.urbanist(size: height * 0.56, weight: .bold))
                .foregroundColor(primaryText)
        case .other:
            EmptyView()
        }
    }
}

// MARK: - Preview

#if DEBUG
struct CardDetailView_Previews: PreviewProvider {
    static let sampleCard = Card(
        id: UUID(),
        bankName: "Visa Premium",
        cardNumber: "•••• •••• •••• 8877",
        balanceAmount: "1 250.00",
        currency: "USD",
        expiryDate: "01/27",
        network: .visa
    )
    static var previews: some View {
        Group {
            NavigationStack { CardDetailView(card: sampleCard) }
                .preferredColorScheme(.light)
            NavigationStack { CardDetailView(card: sampleCard) }
                .preferredColorScheme(.dark)
        }
    }
}
#endif
