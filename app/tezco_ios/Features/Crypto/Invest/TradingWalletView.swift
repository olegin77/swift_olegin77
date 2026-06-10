import SwiftUI

struct TradingWalletView: View {
    @ObservedObject var viewModel: TradingViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.tabIsActive) private var tabIsActive

    @State private var isScrolling = false
    @State private var selectedCurrency = "USDT"
    @State private var fundAmount = ""
    @State private var selectedBalance: TradingWalletBalanceAPI?

    private let availableCurrencies = ["USDT", "BTC", "ETH", "SOL", "BNB", "LCH"]

    private var bg: Color    { colorScheme == .dark ? Color(hex: "#0E0E0E") : Color(hex: "#EFF2F5") }
    private var ink: Color   { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }
    private var sub: Color   { colorScheme == .dark ? Color.white.opacity(0.5) : Color(hex: "#0E0E0E").opacity(0.6) }
    private var inputBg: Color { colorScheme == .dark ? Color.white.opacity(0.09) : Color.white }
    private let teal = Color(hex: "#025D60")

    var body: some View {
        GeometryReader { geo in
            ZStack {
                bg.ignoresSafeArea()
                AppThemeBackground()
                    .environment(\.tabIsActive, tabIsActive && !isScrolling)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    Spacer()
                    bg
                        .frame(height: UIScreen.main.bounds.height * 0.62 + geo.safeAreaInsets.bottom)
                        .clipShape(RoundedCorner(radius: 24, corners: [.topLeft, .topRight]))
                }
                .ignoresSafeArea(edges: .bottom)

                VStack(spacing: 0) {
                    if viewModel.isLoadingWallets {
                        ScrollView {
                            VStack(spacing: 0) {
                                ForEach(0..<3, id: \.self) { i in
                                    TradingWalletRowSkeleton()
                                    if i < 2 { Divider().padding(.leading, 20).opacity(0.06) }
                                }
                            }
                            .glassCard(.surface)
                            .padding(.horizontal, 16)
                            .padding(.top, 16)
                        }
                        .scrollIndicators(.hidden)
                    } else {
                        ScrollView {
                            VStack(spacing: 16) {
                                if viewModel.hasWallet {
                                    existingWalletSection
                                } else {
                                    createWalletSection
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.top, 16)
                            .padding(.bottom, 80)
                        }
                        .scrollIndicators(.hidden)
                        .onScrollPhaseChange { _, newPhase in isScrolling = newPhase.isScrolling }
                    }
                }
            }
        }
        .navigationTitle("trading.wallet.title".localized)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $viewModel.showFundSheet) { fundWalletSheet }
        .sheet(item: $selectedBalance) { WalletBalanceDetailSheet(balance: $0) }
        .onAppear { Task { await viewModel.loadWallets() } }
    }

    // MARK: - Existing Wallet

    private var existingWalletSection: some View {
        VStack(spacing: 16) {
            // Total value card
            VStack(alignment: .leading, spacing: 8) {
                Text("trading.wallet.totalValue".localized)
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.75))
                let total = viewModel.allBalances
                    .filter { $0.assetDisplay.uppercased() == "USDT" }
                    .reduce(0.0) { $0 + (Double($1.amount ?? "0") ?? 0) }
                HStack(alignment: .lastTextBaseline, spacing: 6) {
                    Text(String(format: "$%.2f", total))
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(.white)
                    Text("USDT")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .background(
                LinearGradient(
                    colors: [teal, teal.opacity(0.7)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(20)

            // Wallet list
            VStack(spacing: 0) {
                HStack {
                    Text("trading.wallet.myWallets".localized)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(ink)
                    Spacer()
                }
                .padding(.horizontal, 20).padding(.top, 20).padding(.bottom, 12)

                Divider().opacity(colorScheme == .dark ? 0.12 : 0.06)

                ForEach(Array(viewModel.allBalances.enumerated()), id: \.element.id) { idx, balance in
                    Button(action: { selectedBalance = balance }) {
                        WalletAPIRow(balance: balance, colorScheme: colorScheme)
                    }
                    .buttonStyle(.plain)
                    if idx < viewModel.allBalances.count - 1 {
                        Divider().padding(.leading, 20).opacity(colorScheme == .dark ? 0.1 : 0.06)
                    }
                }
                Spacer(minLength: 16)
            }
            .glassCard(.surface)

            HStack(spacing: 6) {
                Image(systemName: "info.circle")
                    .font(.system(size: 13)).foregroundColor(sub)
                Text("trading.wallet.oneWalletNote".localized)
                    .font(.system(size: 12)).foregroundColor(sub)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
        }
    }

    // MARK: - Create Wallet

    private var createWalletSection: some View {
        VStack(spacing: 16) {
            VStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(teal.opacity(colorScheme == .dark ? 0.2 : 0.1))
                        .frame(width: 80, height: 80)
                    Image(systemName: "wallet.pass")
                        .font(.system(size: 32))
                        .foregroundColor(teal)
                }
                Text("trading.wallet.noWallet".localized)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(ink)
                Text("trading.wallet.noWalletDesc".localized)
                    .font(.system(size: 14))
                    .foregroundColor(sub)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 32).padding(.horizontal, 24)
            .glassCard(.surface)

            VStack(spacing: 16) {
                Text("trading.wallet.selectCurrency".localized)
                    .font(.system(size: 14))
                    .foregroundColor(sub)
                    .frame(maxWidth: .infinity, alignment: .leading)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                    ForEach(availableCurrencies, id: \.self) { cur in
                        Button(action: { selectedCurrency = cur }) {
                            Text(cur)
                                .font(.system(size: 14, weight: selectedCurrency == cur ? .semibold : .regular))
                                .foregroundColor(selectedCurrency == cur ? .white : ink)
                                .frame(maxWidth: .infinity).padding(.vertical, 12)
                                .background(selectedCurrency == cur ? teal : inputBg)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(selectedCurrency == cur ? Color.clear : (colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.06)), lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }

                if let err = viewModel.walletError {
                    Text(err)
                        .font(.system(size: 12))
                        .foregroundColor(AppColors.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                Button(action: {
                    Task { await viewModel.createWallet(currency: selectedCurrency) }
                }) {
                    HStack(spacing: 8) {
                        if viewModel.isLoading { ProgressView().tint(.white).scaleEffect(0.8) }
                        Text("trading.wallet.createBtn".localized)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity).frame(height: 50)
                    .background(viewModel.isLoading ? teal.opacity(0.5) : teal)
                    .clipShape(Capsule())
                }
                .disabled(viewModel.isLoading)
                .buttonStyle(.plain)
            }
            .padding(20)
            .glassCard(.surface)
        }
    }

    // MARK: - Fund Sheet

    private var fundWalletSheet: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color.black.opacity(0.15))
                .frame(width: 40, height: 4)
                .padding(.top, 12)

            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 44))
                            .foregroundColor(AppColors.green)
                        Text("trading.wallet.created".localized)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(AppColors.textPrimary)
                        Text("trading.wallet.fundNow".localized)
                            .font(.system(size: 14))
                            .foregroundColor(AppColors.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 12)

                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("trading.wallet.tronBalance".localized)
                                .font(.system(size: 12)).foregroundColor(AppColors.textSecondary)
                            Text(String(format: "%.4f USDT", viewModel.tronBalance))
                                .font(.system(size: 16, weight: .bold)).foregroundColor(AppColors.textPrimary)
                        }
                        Spacer()
                        Button(action: { fundAmount = String(format: "%.4f", viewModel.tronBalance) }) {
                            Text("common.max".localized)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 12).padding(.vertical, 6)
                                .background(teal).cornerRadius(8)
                        }
                    }
                    .padding(14)
                    .background(teal.opacity(0.06))
                    .cornerRadius(12)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("trading.deposit.amount".localized)
                            .font(.system(size: 13)).foregroundColor(AppColors.textSecondary)
                        HStack {
                            TextField("0.00", text: $fundAmount)
                                .font(.system(size: 16))
                                .keyboardType(.decimalPad)
                            Spacer()
                            Text(viewModel.newlyCreatedWallet?.currency ?? "USDT")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(AppColors.textSecondary)
                        }
                        .padding(14)
                        .background(Color.black.opacity(0.04))
                        .cornerRadius(12)

                        let entered = Double(fundAmount) ?? 0
                        if entered > viewModel.tronBalance && entered > 0 {
                            HStack(spacing: 4) {
                                Image(systemName: "exclamationmark.circle").font(.system(size: 12))
                                Text("trading.wallet.exceedsTronBalance".localized).font(.system(size: 12))
                            }
                            .foregroundColor(AppColors.red)
                        }
                    }

                    VStack(spacing: 10) {
                        let amt = Double(fundAmount) ?? 0
                        let canFund = amt > 0 && amt <= viewModel.tronBalance
                        Button(action: {
                            Task {
                                let currency = viewModel.newlyCreatedWallet?.currency ?? "USDT"
                                let success = await viewModel.createDeposit(amount: amt, currency: currency)
                                if success { viewModel.showFundSheet = false; fundAmount = "" }
                            }
                        }) {
                            HStack(spacing: 8) {
                                if viewModel.isSubmittingDeposit { ProgressView().tint(.white).scaleEffect(0.8) }
                                Text("trading.wallet.fundBtn".localized)
                                    .font(.system(size: 16, weight: .medium)).foregroundColor(.white)
                            }
                            .frame(maxWidth: .infinity).frame(height: 50)
                            .background(canFund ? teal : teal.opacity(0.4))
                            .clipShape(Capsule())
                        }
                        .disabled(!canFund || viewModel.isSubmittingDeposit)
                        .buttonStyle(.plain)

                        Button(action: { viewModel.showFundSheet = false; fundAmount = "" }) {
                            Text("trading.wallet.fundLater".localized)
                                .font(.system(size: 15))
                                .foregroundColor(AppColors.textSecondary)
                                .frame(maxWidth: .infinity).frame(height: 44)
                        }
                    }

                    if let err = viewModel.errorMessage {
                        Text(err).font(.system(size: 12)).foregroundColor(AppColors.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(.horizontal, 20).padding(.bottom, 40)
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.hidden)
    }
}

// MARK: - Wallet Row

private struct WalletAPIRow: View {
    let balance: TradingWalletBalanceAPI
    let colorScheme: ColorScheme

    private var ink: Color { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }
    private var sub: Color { colorScheme == .dark ? Color.white.opacity(0.5) : Color(hex: "#0E0E0E").opacity(0.55) }

    private var currency: String  { balance.assetDisplay }
    private var amount: Double    { Double(balance.amount ?? "0") ?? 0 }
    private var locked: Double    { Double(balance.locked ?? "0") ?? 0 }
    private var available: Double { amount - locked }
    private var iconColor: Color  { CurrencyConfig.iconColor(for: currency) }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(iconColor.opacity(colorScheme == .dark ? 0.2 : 0.12)).frame(width: 46, height: 46)
                Text(String(currency.prefix(1)))
                    .font(.system(size: 17, weight: .bold)).foregroundColor(iconColor)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(currency)
                    .font(.system(size: 15, weight: .semibold)).foregroundColor(ink)
                HStack(spacing: 8) {
                    Label(String(format: "%.4f avail.", available), systemImage: "checkmark.circle")
                        .font(.system(size: 11)).foregroundColor(AppColors.green)
                    if locked > 0 {
                        Label(String(format: "%.4f locked", locked), systemImage: "lock")
                            .font(.system(size: 11)).foregroundColor(.orange)
                    }
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(String(format: "%.4f", amount))
                    .font(.system(size: 15, weight: .semibold)).foregroundColor(ink)
                Image(systemName: "chevron.right")
                    .font(.system(size: 11)).foregroundColor(sub)
            }
        }
        .padding(.horizontal, 20).padding(.vertical, 16)
    }
}

// MARK: - Balance Detail Sheet

private struct WalletBalanceDetailSheet: View {
    let balance: TradingWalletBalanceAPI

    @Environment(\.colorScheme) private var colorScheme

    private var ink: Color { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }
    private var sub: Color { colorScheme == .dark ? Color.white.opacity(0.5) : Color(hex: "#0E0E0E").opacity(0.55) }
    private var bg: Color  { colorScheme == .dark ? Color(hex: "#0E0E0E") : Color(hex: "#EFF2F5") }

    private var currency: String  { balance.assetDisplay }
    private var amount: Double    { Double(balance.amount ?? "0") ?? 0 }
    private var locked: Double    { Double(balance.locked ?? "0") ?? 0 }
    private var available: Double { amount - locked }
    private var iconColor: Color  { CurrencyConfig.iconColor(for: currency) }

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color.black.opacity(0.15))
                .frame(width: 40, height: 4)
                .padding(.top, 12)

            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 10) {
                        ZStack {
                            Circle().fill(iconColor.opacity(0.15)).frame(width: 72, height: 72)
                            Text(String(currency.prefix(1)))
                                .font(.system(size: 28, weight: .bold)).foregroundColor(iconColor)
                        }
                        Text(currency)
                            .font(.system(size: 20, weight: .bold)).foregroundColor(ink)
                    }
                    .padding(.top, 8)

                    VStack(spacing: 0) {
                        detailRow("trading.wallet.totalBalance".localized,
                                  value: String(format: "%.4f %@", amount, currency))
                        Divider().opacity(0.08).padding(.horizontal, 20)
                        detailRow("trading.wallet.available".localized,
                                  value: String(format: "%.4f %@", available, currency),
                                  valueColor: AppColors.green)
                        if locked > 0 {
                            Divider().opacity(0.08).padding(.horizontal, 20)
                            detailRow("trading.wallet.locked".localized,
                                      value: String(format: "%.4f %@", locked, currency),
                                      valueColor: .orange)
                        }
                        if let createdAt = balance.createdAt {
                            Divider().opacity(0.08).padding(.horizontal, 20)
                            detailRow("trading.wallet.createdAt".localized, value: formatDate(createdAt))
                        }
                        if let balanceId = balance.balanceId {
                            Divider().opacity(0.08).padding(.horizontal, 20)
                            detailRow("trading.wallet.balanceId".localized, value: balanceId)
                        }
                    }
                    .glassCard(.surface)
                }
                .padding(.horizontal, 16).padding(.bottom, 40)
            }
        }
        .background(bg.ignoresSafeArea())
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.hidden)
    }

    private func detailRow(_ label: String, value: String, valueColor: Color? = nil) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 13, weight: .medium)).foregroundColor(sub)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(valueColor ?? ink)
                .multilineTextAlignment(.trailing)
        }
        .padding(.horizontal, 20).padding(.vertical, 14)
    }

    private func formatDate(_ raw: String) -> String {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = f.date(from: raw) {
            let fmt = DateFormatter()
            fmt.locale = Locale.current
            fmt.dateStyle = .medium
            fmt.timeStyle = .short
            return fmt.string(from: date)
        }
        return raw
    }
}
