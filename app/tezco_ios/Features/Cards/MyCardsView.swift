import SwiftUI

// MARK: - Card Network

enum CardNetwork: Hashable {
    case visa, mastercard, humo, uzcard, other

    var tintColor: Color {
        switch self {
        case .visa:       return Color(hex: "#C8923A")
        case .mastercard: return Color(hex: "#CC4A20")
        case .humo:       return Color(hex: "#2A9660")
        case .uzcard:     return Color(hex: "#2A5FCC")
        case .other:      return Color(hex: "#6060A0")
        }
    }
}

// MARK: - Models

struct Card: Identifiable, Hashable {
    let id: UUID
    let bankName: String
    let cardNumber: String
    let balanceAmount: String
    let currency: String
    let expiryDate: String
    let network: CardNetwork
}

struct Wallet: Identifiable {
    let id: UUID
    let name: String
    let number: String
    let balance: String
}

// MARK: - MyCardsView

struct MyCardsView: View {
    @StateObject private var viewModel = MyCardsViewModel()
    @State private var showAddCard = false
    @State private var showAddWallet = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @ObservedObject private var appTheme = AppTheme.shared

    private var wallets: [Wallet] {
        viewModel.tronWallet.map { [$0] } ?? []
    }

    private var bgColor: Color {
        colorScheme == .dark ? Color(hex: "#0E0E0E") : Color(hex: "#EFF2F5")
    }

    private var primaryText: Color {
        colorScheme == .dark ? .white : Color(hex: "#0E0E0E")
    }

    private var secondaryText: Color {
        colorScheme == .dark ? Color.white.opacity(0.6) : Color(hex: "#0E0E0E").opacity(0.6)
    }

    var body: some View {
        ZStack {
            bgColor.ignoresSafeArea()

            if appTheme.animationName != AppTheme.noAnimation {
                LottieView(
                    animationName: appTheme.animationName,
                    speed: appTheme.speed,
                    contentMode: .scaleAspectFill,
                    resumeTrigger: appTheme.resumeTrigger
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea()
            }

            VStack(spacing: 0) {
                addCardPill
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .padding(.bottom, 4)
                cardList
            }
        }
        .navigationTitle("home.myCards".localized)
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showAddCard) { AddCardDetailsView() }
        .navigationDestination(isPresented: $showAddWallet) { AddWalletView() }
        .onAppear { viewModel.onAppear() }
    }

    // MARK: - Add Card Pill

    private var addCardPill: some View {
        Button { showAddCard = true } label: {
            HStack {
                HStack(spacing: 12) {
                    Image("credit-card")
                        .resizable()
                        .renderingMode(.template)
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                        .foregroundColor(primaryText)
                    Text("home.addCard".localized)
                        .font(.urbanist(size: 16, weight: .medium))
                        .foregroundColor(primaryText)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(primaryText)
                    .frame(width: 20, height: 20)
            }
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .glassEffect(.clear)
    }

    // MARK: - Card List

    private var cardList: some View {
        ScrollView {
            VStack(spacing: 16) {
                ForEach(viewModel.cards) { card in
                    NavigationLink {
                        CardDetailView(card: card)
                    } label: {
                        CardItemView(card: card)
                    }
                    .buttonStyle(.plain)
                }
                ForEach(wallets) { wallet in
                    WalletItemView(wallet: wallet, isLoading: viewModel.isLoadingBalance)
                }
                if viewModel.cards.isEmpty && wallets.isEmpty && !viewModel.isLoadingBalance {
                    emptyState
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 120)
        }
        .scrollIndicators(.hidden)
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image("credit-card")
                .resizable()
                .scaledToFit()
                .frame(width: 52, height: 52)
                .foregroundColor(primaryText.opacity(0.3))
            VStack(spacing: 8) {
                Text("home.noCards".localized)
                    .font(.urbanist(size: 18, weight: .semibold))
                    .foregroundColor(primaryText)
                Text("home.noCardsSubtitle".localized)
                    .font(.urbanist(size: 14, weight: .regular))
                    .foregroundColor(secondaryText)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

// MARK: - Card Item View

struct CardItemView: View {
    let card: Card
    @Environment(\.colorScheme) private var colorScheme

    private var textColor: Color {
        colorScheme == .dark ? .white : Color(hex: "#0E0E0E")
    }

    private var subtleText: Color {
        colorScheme == .dark ? Color.white.opacity(0.6) : Color(hex: "#0E0E0E").opacity(0.6)
    }

    private let cardShape = RoundedRectangle(cornerRadius: 24, style: .continuous)

    var body: some View {
        VStack(alignment: .leading, spacing: 32) {
            topRow
            balanceRow
            bottomRow
        }
        .padding(8)
        .glassSurface(.surface, in: cardShape)
        .background(card.network.tintColor.opacity(0.32), in: cardShape)
    }

    private var topRow: some View {
        HStack(alignment: .center) {
            Text(card.bankName)
                .font(.urbanist(size: 16, weight: .medium))
                .foregroundColor(textColor)
                .tracking(-0.16)
            Spacer()
            networkBadge(card.network, height: 20)
        }
    }

    private var balanceRow: some View {
        HStack(alignment: .bottom, spacing: 6) {
            Text(card.balanceAmount)
                .font(.urbanist(size: 28, weight: .semibold))
                .foregroundColor(textColor)
                .tracking(-0.56)
            Text(card.currency)
                .font(.urbanist(size: 16, weight: .regular))
                .foregroundColor(subtleText)
                .tracking(-0.32)
                .padding(.bottom, 3)
        }
    }

    private var bottomRow: some View {
        HStack {
            Text(card.cardNumber)
                .font(.urbanist(size: 16, weight: .regular))
                .foregroundColor(textColor)
                .tracking(-0.32)
            Spacer()
            HStack(spacing: 16) {
                Text(card.expiryDate)
                    .font(.urbanist(size: 16, weight: .regular))
                    .foregroundColor(textColor)
                    .tracking(-0.32)
                networkBadge(card.network, height: 16)
            }
        }
    }

    @ViewBuilder
    private func networkBadge(_ network: CardNetwork, height: CGFloat) -> some View {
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
                .foregroundColor(textColor)
                .tracking(1.2)
        case .humo:
            Text("HUMO")
                .font(.urbanist(size: height * 0.68, weight: .bold))
                .foregroundColor(textColor)
        case .uzcard:
            Text("UZCARD")
                .font(.urbanist(size: height * 0.56, weight: .bold))
                .foregroundColor(textColor)
        case .other:
            EmptyView()
        }
    }
}

// MARK: - Wallet Item View

struct WalletItemView: View {
    let wallet: Wallet
    let isLoading: Bool
    @Environment(\.colorScheme) private var colorScheme

    private var textColor: Color {
        colorScheme == .dark ? .white : Color(hex: "#0E0E0E")
    }

    private var subtleText: Color {
        colorScheme == .dark ? Color.white.opacity(0.6) : Color(hex: "#0E0E0E").opacity(0.6)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 32) {
            HStack {
                Text(wallet.name)
                    .font(.urbanist(size: 16, weight: .medium))
                    .foregroundColor(textColor)
                Spacer()
                Image("logotron")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 24)
            }

            if isLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: textColor))
                    .frame(height: 34)
            } else {
                walletBalanceRow
            }

            Text(wallet.number)
                .font(.urbanist(size: 16, weight: .regular))
                .foregroundColor(textColor)
                .lineLimit(1)
                .truncationMode(.middle)
        }
        .padding(8)
        .glassSurface(.surface, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .background(Color(hex: "#2AA880").opacity(0.32), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var walletBalanceRow: some View {
        let parts = wallet.balance.components(separatedBy: " ")
        let amount = parts.first ?? wallet.balance
        let currency = parts.count > 1 ? parts.dropFirst().joined(separator: " ") : ""
        return HStack(alignment: .bottom, spacing: 6) {
            Text(amount)
                .font(.urbanist(size: 28, weight: .semibold))
                .foregroundColor(textColor)
                .tracking(-0.56)
            if !currency.isEmpty {
                Text(currency)
                    .font(.urbanist(size: 16, weight: .regular))
                    .foregroundColor(subtleText)
                    .tracking(-0.32)
                    .padding(.bottom, 3)
            }
        }
    }
}

// MARK: - Preview

struct MyCardsView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            NavigationStack { MyCardsView() }
                .preferredColorScheme(.light)
            NavigationStack { MyCardsView() }
                .preferredColorScheme(.dark)
        }
    }
}
