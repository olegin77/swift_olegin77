import SwiftUI

struct TradingView: View {
    @ObservedObject var viewModel: TradingViewModel
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    @Environment(\.tabIsActive) private var tabIsActive
    @State private var isScrolling = false
    @State private var scrollOffset: CGFloat = 0

    var showBackButton: Bool = true
    var onDeposit:  () -> Void = {}
    var onOrders:   () -> Void = {}
    var onWithdraw: () -> Void = {}

    @State private var isBalanceVisible = true

    private var usdtBalance: Double {
        let balances = viewModel.allBalances.filter { $0.assetDisplay.uppercased() == "USDT" }
        return balances.reduce(0) { $0 + (Double($1.amount ?? "0") ?? 0) }
    }

    private var bgColor: Color { colorScheme == .dark ? Color(hex: "#0E0E0E") : Color(hex: "#EFF2F5") }
    private var ink: Color     { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }
    private var sub: Color     { colorScheme == .dark ? Color.white.opacity(0.5) : Color(hex: "#A5A5A5") }
    private var teal: Color    { Color(hex: "#025D60") }

    // Hero: 24 (top pad) + 104 (balance) + 26 (pad) + 65 (quick actions) + 28 (bottom pad)
    private let heroSectionHeight: CGFloat = 288
    private var panelBackgroundTop: CGFloat {
        max(0, heroSectionHeight - scrollOffset * 0.1)
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                bgColor.ignoresSafeArea()

                AppThemeBackground()
                    .environment(\.tabIsActive, tabIsActive && !isScrolling)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    Color.clear.frame(height: panelBackgroundTop)
                    bgColor
                        .clipShape(RoundedCorner(radius: 24, corners: [.topLeft, .topRight]))
                }
                .ignoresSafeArea(edges: .bottom)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .allowsHitTesting(false)

                ScrollView {
                    VStack(spacing: 0) {
                        heroSection
                        contentCards
                            .padding(.top, 16)
                            .padding(.bottom, 96)
                    }
                }
                .scrollIndicators(.hidden)
                .onScrollPhaseChange { _, newPhase in isScrolling = newPhase.isScrolling }
                .onScrollGeometryChange(for: CGFloat.self) { geo in
                    geo.contentOffset.y + geo.contentInsets.top
                } action: { _, value in
                    scrollOffset = value
                }
            }
        }
        .navigationTitle("crypto.trading".localized)
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: - Hero

    private var heroSection: some View {
        VStack(spacing: 0) {
            balanceSection
                .padding(.top, 24)
            quickActionsGrid
                .padding(.top, 26)
                .padding(.bottom, 28)
        }
        .padding(.horizontal, 16)
    }

    // MARK: - Balance section

    private var balanceSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 8) {
                Image("totalBalance")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 16, height: 16)
                    .foregroundColor(ink.opacity(0.6))
                Text("trading.dashboard.totalBalance".localized)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(ink.opacity(0.6))
            }

            HStack(alignment: .lastTextBaseline) {
                if viewModel.isLoadingWallets {
                    TradingBalanceSkeleton()
                } else {
                    HStack(alignment: .lastTextBaseline, spacing: 6) {
                        Text(isBalanceVisible ? String(format: "%.2f", usdtBalance) : "••••••")
                            .font(.system(size: 40, weight: .semibold))
                            .foregroundColor(ink)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        Text("USDT")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(ink.opacity(0.6))
                    }
                }
                Spacer()
                Button(action: { isBalanceVisible.toggle() }) {
                    Image(isBalanceVisible ? "eye" : "eyeClosed")
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                        .foregroundColor(ink)
                }
                .buttonStyle(.plain)
            }
            .frame(height: 28)

            HStack(spacing: 6) {
                Text("+0.00%")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(ink)
                    .padding(.vertical, 4)
                    .padding(.horizontal, 8)
                    .background(Color.white.opacity(0.1))
                    .clipShape(Capsule())
            }
        }
    }

    // MARK: - Quick actions grid

    private var quickActionsGrid: some View {
        LazyVGrid(
            columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)],
            spacing: 10
        ) {
            TradingQuickButton(icon: "arrow-down-02", title: "trading.deposit.title".localized,  action: onDeposit)
            TradingQuickButton(icon: "arrow-up-02",   title: "trading.withdraw.title".localized, action: onWithdraw)
            TradingQuickButton(icon: "diamond-02",    title: "trading.orders.title".localized,   action: onOrders)
        }
    }

    // MARK: - Content cards

    private var contentCards: some View {
        VStack(spacing: 16) {
            coinsCard
            balancesCard
            TradingCandleChartView(viewModel: viewModel)
        }
        .padding(.horizontal, 16)
    }

    private var coinsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("trading.dashboard.prices".localized)
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(ink)

            if viewModel.isLoadingCurrencies && viewModel.currencies.isEmpty {
                TradingHistorySkeleton(count: 2)
            } else if viewModel.currencies.isEmpty {
                Text("trading.dashboard.noPrices".localized)
                    .font(.system(size: 14))
                    .foregroundColor(sub)
                    .padding(.vertical, 8)
            } else {
                let items = Array(viewModel.currencies.prefix(4).enumerated())
                ForEach(items, id: \.element.id) { idx, cur in
                    TradingCoinRow(currency: cur)
                    if idx < items.count - 1 {
                        Divider()
                            .opacity(colorScheme == .dark ? 0.12 : 0.06)
                            .padding(.leading, 58)
                    }
                }
            }
        }
        .padding(20)
        .glassSurface(.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var balancesCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("trading.wallet.myWallets".localized)
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(ink)

            if viewModel.isLoadingWallets {
                TradingHistorySkeleton(count: 2)
            } else if viewModel.allBalances.isEmpty {
                Text("trading.wallet.noWallet".localized)
                    .font(.system(size: 14))
                    .foregroundColor(sub)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                let balances = Array(viewModel.allBalances.enumerated())
                ForEach(balances, id: \.element.id) { idx, b in
                    TradingBalanceRow(balance: b)
                    if idx < balances.count - 1 {
                        Divider()
                            .opacity(colorScheme == .dark ? 0.12 : 0.06)
                            .padding(.leading, 58)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .glassSurface(.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}


// MARK: - Quick Button

private struct TradingQuickButton: View {
    let icon: String
    let title: String
    let action: () -> Void

    @Environment(\.colorScheme) private var colorScheme

    private var contentColor: Color { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(icon)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 22, height: 22)
                    .foregroundColor(contentColor)
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(contentColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background { quickGlass }
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.35), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var quickGlass: some View {
        if #available(iOS 26.0, *) {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .glassEffect(.clear, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        } else if colorScheme == .dark {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.black.opacity(0.25))
        } else {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.ultraThinMaterial)
        }
    }
}

// MARK: - Coin Row

private struct TradingCoinRow: View {
    let currency: TradingCurrencyAPI

    @Environment(\.colorScheme) private var colorScheme

    private var ink: Color { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }
    private var sub: Color { colorScheme == .dark ? Color.white.opacity(0.5) : Color(hex: "#A5A5A5") }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color(hex: "#025D60").opacity(colorScheme == .dark ? 0.25 : 0.1))
                    .frame(width: 42, height: 42)
                Text(String(currency.ccy.prefix(1)))
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(hex: "#025D60"))
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(currency.ccy)
                    .font(.system(size: 16))
                    .foregroundColor(ink)
                if let chain = currency.chain, !chain.isEmpty {
                    Text(chain)
                        .font(.system(size: 14))
                        .foregroundColor(sub)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 3) {
                if let minFee = currency.minFee, !minFee.isEmpty {
                    Text(minFee)
                        .font(.system(size: 14))
                        .foregroundColor(ink)
                }
                if let minWd = currency.minWd, !minWd.isEmpty {
                    Text(minWd)
                        .font(.system(size: 14))
                        .foregroundColor(sub)
                }
            }
        }
        .frame(height: 42)
    }
}

// MARK: - Balance Row

private struct TradingBalanceRow: View {
    let balance: TradingWalletBalanceAPI

    @Environment(\.colorScheme) private var colorScheme

    private var ink: Color { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }
    private var sub: Color { colorScheme == .dark ? Color.white.opacity(0.5) : Color(hex: "#A5A5A5") }

    private var symbol: String    { balance.assetDisplay }
    private var amount: Double    { Double(balance.amount ?? "0") ?? 0 }
    private var locked: Double    { Double(balance.locked ?? "0") ?? 0 }
    private var available: Double { amount - locked }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color(hex: "#025D60").opacity(colorScheme == .dark ? 0.25 : 0.1))
                    .frame(width: 42, height: 42)
                Text(String(symbol.prefix(1)))
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(hex: "#025D60"))
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(symbol)
                    .font(.system(size: 16))
                    .foregroundColor(ink)
                Text("trading.wallet.available".localized)
                    .font(.system(size: 14))
                    .foregroundColor(sub)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 3) {
                Text(String(format: "%.4f", amount))
                    .font(.system(size: 14))
                    .foregroundColor(ink)
                Text(String(format: "%.4f", available))
                    .font(.system(size: 14))
                    .foregroundColor(sub)
            }
        }
        .frame(height: 42)
    }
}
