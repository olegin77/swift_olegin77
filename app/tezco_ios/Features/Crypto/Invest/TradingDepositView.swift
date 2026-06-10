import SwiftUI

struct TradingDepositView: View {
    @ObservedObject var viewModel: TradingViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.tabIsActive) private var tabIsActive

    @State private var isScrolling = false
    @State private var selectedCurrency = "USDT"
    @State private var amount = ""
    @State private var amountText = ""

    private var bg: Color    { colorScheme == .dark ? Color(hex: "#0E0E0E") : Color(hex: "#EFF2F5") }
    private var ink: Color   { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }
    private var sub: Color   { colorScheme == .dark ? Color.white.opacity(0.5) : Color(hex: "#0E0E0E").opacity(0.6) }
    private var inputBg: Color { colorScheme == .dark ? Color.white.opacity(0.09) : Color.white }
    private let teal = Color(hex: "#025D60")

    private var enteredAmount: Double { Double(amount.replacingOccurrences(of: ",", with: ".")) ?? 0 }
    private var canSubmit: Bool { enteredAmount > 0 && enteredAmount <= viewModel.tronBalance }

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
                    ScrollView {
                        VStack(spacing: 16) {
                            depositFormCard
                            historyCard
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        .padding(.bottom, 80)
                    }
                    .scrollIndicators(.hidden)
                    .scrollDismissesKeyboard(.interactively)
                    .dismissKeyboardOnTap()
                    .onScrollPhaseChange { _, newPhase in isScrolling = newPhase.isScrolling }
                }
            }
        }
        .navigationTitle("trading.deposit.title".localized)
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Deposit Form

    private var depositFormCard: some View {
        VStack(spacing: 20) {
            // Balance info row
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("trading.wallet.tronBalance".localized)
                        .font(.system(size: 13))
                        .foregroundColor(sub)
                    Text(String(format: "%.4f USDT", viewModel.tronBalance))
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(ink)
                }
                Spacer()
                Button(action: { amountText = String(format: "%.4f", viewModel.tronBalance); amount = amountText }) {
                    Text("common.max".localized)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16).padding(.vertical, 8)
                        .background(teal)
                        .clipShape(Capsule())
                }
            }
            .padding(16)
            .background(teal.opacity(colorScheme == .dark ? 0.15 : 0.08))
            .cornerRadius(16)

            // Currency picker
            VStack(alignment: .leading, spacing: 12) {
                Text("trading.deposit.currency".localized)
                    .font(.system(size: 14))
                    .foregroundColor(sub)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(viewModel.currencies) { cur in
                            DepositCurrencyChip(
                                symbol: cur.symbol,
                                isSelected: selectedCurrency == cur.symbol,
                                colorScheme: colorScheme,
                                onTap: { selectedCurrency = cur.symbol }
                            )
                        }
                    }
                    .padding(.vertical, 2)
                }
            }

            // Amount input
            VStack(alignment: .leading, spacing: 12) {
                Text("trading.deposit.amount".localized)
                    .font(.system(size: 14))
                    .foregroundColor(sub)
                HStack {
                    TextField("0.00", text: $amountText)
                        .font(.system(size: 16))
                        .foregroundColor(ink)
                        .keyboardType(.decimalPad)
                        .onChange(of: amountText) { _, v in amount = v }
                        .onAppear { amountText = amount }
                    Text(selectedCurrency)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(sub)
                }
                .padding(.horizontal, 16).padding(.vertical, 14)
                .background(inputBg)
                .cornerRadius(12)

                if enteredAmount > viewModel.tronBalance && enteredAmount > 0 {
                    HStack(spacing: 6) {
                        Image(systemName: "exclamationmark.circle").font(.system(size: 12))
                        Text("trading.wallet.exceedsTronBalance".localized)
                            .font(.system(size: 12))
                    }
                    .foregroundColor(AppColors.red)
                }
            }

            // Min deposit note
            if let minFee = viewModel.currencies.first(where: { $0.symbol == selectedCurrency })?.minFee {
                HStack(spacing: 6) {
                    Image(systemName: "info.circle").font(.system(size: 12)).foregroundColor(sub)
                    Text("Min deposit: \(minFee) \(selectedCurrency)")
                        .font(.system(size: 12)).foregroundColor(sub)
                    Spacer()
                }
            }

            if let err = viewModel.errorMessage {
                Text(err)
                    .font(.system(size: 12))
                    .foregroundColor(AppColors.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            // Submit
            Button(action: {
                Task {
                    let success = await viewModel.createDeposit(amount: enteredAmount, currency: selectedCurrency)
                    if success { amountText = ""; amount = "" }
                }
            }) {
                ZStack {
                    if viewModel.isSubmittingDeposit {
                        ProgressView().progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text("trading.deposit.submit".localized)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                    }
                }
                .frame(maxWidth: .infinity).frame(height: 50)
                .background(canSubmit ? teal : teal.opacity(0.4))
                .clipShape(Capsule())
            }
            .disabled(!canSubmit || viewModel.isSubmittingDeposit)
            .buttonStyle(.plain)
        }
        .padding(20)
        .glassCard(.surface)
    }

    // MARK: - History

    private var historyCard: some View {
        VStack(spacing: 0) {
            HStack {
                Text("trading.deposit.history".localized)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(ink)
                Spacer()
            }
            .padding(.horizontal, 20).padding(.top, 20).padding(.bottom, 12)

            Divider().opacity(colorScheme == .dark ? 0.12 : 0.06)

            if viewModel.isLoadingDeposits {
                TradingHistorySkeleton()
            } else if viewModel.deposits.isEmpty {
                Text("trading.deposit.empty".localized)
                    .font(.system(size: 14))
                    .foregroundColor(sub)
                    .padding(.vertical, 28)
            } else {
                ForEach(Array(viewModel.deposits.enumerated()), id: \.element.id) { idx, dep in
                    DepositHistoryRow(dep: dep, colorScheme: colorScheme)
                    if idx < viewModel.deposits.count - 1 {
                        Divider().padding(.leading, 20).opacity(colorScheme == .dark ? 0.1 : 0.06)
                    }
                }
            }
            Spacer(minLength: 16)
        }
        .glassCard(.surface)
    }
}

// MARK: - Currency Chip

private struct DepositCurrencyChip: View {
    let symbol: String
    let isSelected: Bool
    let colorScheme: ColorScheme
    let onTap: () -> Void

    private let teal = Color(hex: "#025D60")
    private var color: Color { CurrencyConfig.iconColor(for: symbol) }
    private var chipBg: Color {
        isSelected
            ? teal.opacity(0.1)
            : (colorScheme == .dark ? Color.white.opacity(0.08) : Color.white)
    }

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 6) {
                Circle()
                    .fill(isSelected ? color : color.opacity(0.15))
                    .frame(width: 36, height: 36)
                    .overlay(
                        Text(String(symbol.prefix(1)))
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(isSelected ? .white : color)
                    )
                Text(symbol)
                    .font(.system(size: 12, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? teal : Color(hex: "#717680"))
            }
            .frame(width: 64, height: 76)
            .background(chipBg)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? teal : Color.clear, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Deposit History Row

private struct DepositHistoryRow: View {
    let dep: TradingDepositAPI
    let colorScheme: ColorScheme

    private var ink: Color { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }
    private var sub: Color { colorScheme == .dark ? Color.white.opacity(0.5) : Color(hex: "#0E0E0E").opacity(0.55) }

    private var statusColor: Color {
        switch dep.status?.lowercased() {
        case "success", "completed": return AppColors.green
        case "failed", "error":      return AppColors.red
        default:                     return .orange
        }
    }
    private var statusIcon: String {
        switch dep.status?.lowercased() {
        case "success", "completed": return "checkmark"
        case "failed", "error":      return "xmark"
        default:                     return "clock"
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(statusColor.opacity(0.12)).frame(width: 44, height: 44)
                Image(systemName: statusIcon)
                    .font(.system(size: 14, weight: .semibold)).foregroundColor(statusColor)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(dep.currency)
                    .font(.system(size: 15, weight: .medium)).foregroundColor(ink)
                Text(parseDate(dep.createdAt).formatted(date: .abbreviated, time: .shortened))
                    .font(.system(size: 12)).foregroundColor(sub)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text("+\(dep.amount ?? "0")")
                    .font(.system(size: 15, weight: .semibold)).foregroundColor(AppColors.green)
                let label = dep.statusTranslate ?? dep.status?.capitalized ?? "Pending"
                Text(label)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(statusColor)
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .background(statusColor.opacity(0.1)).cornerRadius(8)
            }
        }
        .padding(.horizontal, 20).padding(.vertical, 14)
    }

    private func parseDate(_ str: String?) -> Date {
        guard let str else { return Date() }
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f.date(from: str) ?? Date()
    }
}
