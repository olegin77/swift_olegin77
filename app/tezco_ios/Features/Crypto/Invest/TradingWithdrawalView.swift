import SwiftUI

struct TradingWithdrawalView: View {
    @ObservedObject var viewModel: TradingViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.tabIsActive) private var tabIsActive

    @State private var isScrolling = false
    @State private var amount = ""
    @State private var showConfirmSheet = false

    private let currency = "USDT"
    private var tronAddress: String { StorageService.shared.tronDepositAddress ?? "" }

    private var bg: Color    { colorScheme == .dark ? Color(hex: "#0E0E0E") : Color(hex: "#EFF2F5") }
    private var ink: Color   { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }
    private var sub: Color   { colorScheme == .dark ? Color.white.opacity(0.5) : Color(hex: "#0E0E0E").opacity(0.6) }
    private var inputBg: Color { colorScheme == .dark ? Color.white.opacity(0.09) : Color.white }
    private let teal = Color(hex: "#025D60")
    private let amber = Color(hex: "#F59E0B")

    private var walletBalance: Double {
        let b = viewModel.allBalances.first { $0.assetDisplay == currency }
        let amt = Double(b?.amount ?? "0") ?? 0
        let locked = Double(b?.locked ?? "0") ?? 0
        return amt - locked
    }

    private var enteredAmount: Double { Double(amount) ?? 0 }
    private var canSubmit: Bool { enteredAmount > 0 && enteredAmount <= walletBalance && !tronAddress.isEmpty }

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
                            withdrawalFormCard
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
        .navigationTitle("trading.withdraw.title".localized)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showConfirmSheet) {
            if let calc = viewModel.withdrawalPrecalc {
                WithdrawalConfirmSheet(
                    precalc: calc,
                    currency: currency,
                    colorScheme: colorScheme,
                    isSubmitting: viewModel.isSubmittingWithdrawal,
                    onConfirm: {
                        Task {
                            await viewModel.createWithdrawal(currency: currency, amount: enteredAmount, address: tronAddress)
                            showConfirmSheet = false
                            amount = ""
                        }
                    },
                    onCancel: { showConfirmSheet = false }
                )
            }
        }
    }

    // MARK: - Form

    private var withdrawalFormCard: some View {
        VStack(spacing: 20) {
            // Available balance
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("trading.wallet.available".localized)
                        .font(.system(size: 13))
                        .foregroundColor(sub)
                    Text(String(format: "%.4f %@", walletBalance, currency))
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(ink)
                }
                Spacer()
                Button(action: { amount = String(format: "%.4f", walletBalance) }) {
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

            // Withdrawal address (read-only)
            VStack(alignment: .leading, spacing: 12) {
                Text("trading.withdraw.myAddress".localized)
                    .font(.system(size: 14))
                    .foregroundColor(sub)
                HStack(spacing: 10) {
                    Text(tronAddress.isEmpty ? "—" : tronAddress)
                        .font(.system(size: 13))
                        .foregroundColor(ink)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Spacer()
                    Button(action: { UIPasteboard.general.string = tronAddress }) {
                        Image(systemName: "doc.on.doc")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(teal)
                    }
                }
                .padding(.horizontal, 16).padding(.vertical, 14)
                .background(inputBg)
                .cornerRadius(12)
            }

            // Amount
            VStack(alignment: .leading, spacing: 12) {
                Text("trading.deposit.amount".localized)
                    .font(.system(size: 14))
                    .foregroundColor(sub)
                HStack {
                    TextField("0.00", text: $amount)
                        .font(.system(size: 16))
                        .foregroundColor(ink)
                        .keyboardType(.decimalPad)
                    Text(currency)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(sub)
                }
                .padding(.horizontal, 16).padding(.vertical, 14)
                .background(inputBg)
                .cornerRadius(12)

                if enteredAmount > walletBalance && enteredAmount > 0 {
                    HStack(spacing: 6) {
                        Image(systemName: "exclamationmark.circle").font(.system(size: 12))
                        Text("trading.withdraw.exceedsBalance".localized).font(.system(size: 12))
                    }
                    .foregroundColor(AppColors.red)
                }
            }

            if let err = viewModel.errorMessage {
                Text(err).font(.system(size: 12)).foregroundColor(AppColors.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            // Preview button
            Button(action: {
                Task {
                    let ok = await viewModel.precalcWithdrawal(currency: currency, amount: enteredAmount, address: tronAddress)
                    if ok { showConfirmSheet = true }
                }
            }) {
                ZStack {
                    if viewModel.isLoadingPrecalc {
                        ProgressView().progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text("trading.withdraw.submit".localized)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                    }
                }
                .frame(maxWidth: .infinity).frame(height: 50)
                .background(canSubmit ? amber : amber.opacity(0.4))
                .clipShape(Capsule())
            }
            .disabled(!canSubmit || viewModel.isLoadingPrecalc)
            .buttonStyle(.plain)
        }
        .padding(20)
        .glassCard(.surface)
    }

    // MARK: - History

    private var historyCard: some View {
        VStack(spacing: 0) {
            HStack {
                Text("trading.withdraw.history".localized)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(ink)
                Spacer()
            }
            .padding(.horizontal, 20).padding(.top, 20).padding(.bottom, 12)

            Divider().opacity(colorScheme == .dark ? 0.12 : 0.06)

            if viewModel.isLoadingWithdrawals {
                TradingHistorySkeleton()
            } else if viewModel.withdrawals.isEmpty {
                Text("trading.withdraw.empty".localized)
                    .font(.system(size: 14))
                    .foregroundColor(sub)
                    .padding(.vertical, 28)
            } else {
                ForEach(Array(viewModel.withdrawals.enumerated()), id: \.element.id) { idx, wd in
                    WithdrawalHistoryRow(wd: wd, fallbackCurrency: currency, colorScheme: colorScheme,
                                        showDivider: idx < viewModel.withdrawals.count - 1)
                }
            }
            Spacer(minLength: 16)
        }
        .glassCard(.surface)
    }
}

// MARK: - Confirm Sheet

private struct WithdrawalConfirmSheet: View {
    let precalc: WithdrawalPrecalcAPI
    let currency: String
    let colorScheme: ColorScheme
    let isSubmitting: Bool
    let onConfirm: () -> Void
    let onCancel: () -> Void

    private let amber = Color(hex: "#F59E0B")
    private var ink: Color { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }
    private var sub: Color { colorScheme == .dark ? Color.white.opacity(0.5) : Color(hex: "#0E0E0E").opacity(0.55) }
    private var rowBg: Color { colorScheme == .dark ? Color.white.opacity(0.06) : Color.black.opacity(0.04) }

    var body: some View {
        VStack(spacing: 0) {
            RoundedRectangle(cornerRadius: 3)
                .fill(Color.black.opacity(0.15))
                .frame(width: 40, height: 4)
                .padding(.top, 12).padding(.bottom, 20)

            Text("trading.withdraw.confirm.title".localized)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(ink)
                .padding(.bottom, 20)

            VStack(spacing: 0) {
                feeRow("trading.withdraw.confirm.amount".localized,
                       value: "\(precalc.amount ?? "—") \(currency)")
                Divider().opacity(0.08)
                feeRow("trading.withdraw.confirm.fixedFee".localized,
                       value: "\(precalc.fixedFee ?? "—") \(currency)")
                Divider().opacity(0.08)
                feeRow("trading.withdraw.confirm.percentFee".localized,
                       value: "\(precalc.percentageFee ?? "—") \(currency)")
                Divider().opacity(colorScheme == .dark ? 0.12 : 0.08)
                feeRow("trading.withdraw.confirm.total".localized,
                       value: "\(precalc.total ?? "—") \(currency)", bold: true)
            }
            .background(rowBg)
            .cornerRadius(16)
            .padding(.horizontal, 20).padding(.bottom, 24)

            HStack(spacing: 12) {
                Button(action: onCancel) {
                    Text("cancel".localized)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(ink)
                        .frame(maxWidth: .infinity).frame(height: 50)
                        .background(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.06))
                        .cornerRadius(14)
                }

                Button(action: onConfirm) {
                    HStack(spacing: 8) {
                        if isSubmitting { ProgressView().tint(.white).scaleEffect(0.8) }
                        Text("trading.withdraw.confirm.confirm".localized)
                            .font(.system(size: 15, weight: .medium)).foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity).frame(height: 50)
                    .background(isSubmitting ? amber.opacity(0.5) : amber)
                    .cornerRadius(14)
                }
                .disabled(isSubmitting)
            }
            .padding(.horizontal, 20).padding(.bottom, 32)
        }
        .presentationDetents([.height(400)])
        .presentationDragIndicator(.hidden)
        .presentationBackground(colorScheme == .dark ? Color(hex: "#0E0E0E") : Color(hex: "#EFF2F5"))
    }

    private func feeRow(_ label: String, value: String, bold: Bool = false) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 14, weight: bold ? .semibold : .regular))
                .foregroundColor(bold ? ink : sub)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: bold ? .bold : .semibold))
                .foregroundColor(ink)
        }
        .padding(.horizontal, 16).padding(.vertical, 14)
    }
}

// MARK: - Withdrawal History Row

private struct WithdrawalHistoryRow: View {
    let wd: TradingWithdrawalAPI
    let fallbackCurrency: String
    let colorScheme: ColorScheme
    let showDivider: Bool

    private var ink: Color { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }
    private var sub: Color { colorScheme == .dark ? Color.white.opacity(0.5) : Color(hex: "#0E0E0E").opacity(0.55) }

    private func statusColor(_ status: String?) -> Color {
        switch status?.lowercased() {
        case "completed":  return AppColors.green
        case "failed":     return AppColors.red
        case "processing": return Color(hex: "#3B82F6")
        default:           return .orange
        }
    }
    private func statusIcon(_ status: String?) -> String {
        switch status?.lowercased() {
        case "completed": return "checkmark"
        case "failed":    return "xmark"
        default:          return "clock"
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                let color = statusColor(wd.status)
                ZStack {
                    Circle().fill(color.opacity(0.12)).frame(width: 44, height: 44)
                    Image(systemName: statusIcon(wd.status))
                        .font(.system(size: 14, weight: .semibold)).foregroundColor(color)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(wd.currency ?? fallbackCurrency)
                        .font(.system(size: 15, weight: .medium)).foregroundColor(ink)
                    Text(wd.address ?? "")
                        .font(.system(size: 12)).foregroundColor(sub)
                        .lineLimit(1).truncationMode(.middle)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("-\(wd.amount ?? "0")")
                        .font(.system(size: 15, weight: .semibold)).foregroundColor(AppColors.red)
                    Text((wd.status ?? "pending").capitalized)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(statusColor(wd.status))
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(statusColor(wd.status).opacity(0.1)).cornerRadius(8)
                }
            }
            .padding(.horizontal, 20).padding(.vertical, 14)

            if showDivider {
                Divider().padding(.leading, 20).opacity(colorScheme == .dark ? 0.1 : 0.06)
            }
        }
    }
}
