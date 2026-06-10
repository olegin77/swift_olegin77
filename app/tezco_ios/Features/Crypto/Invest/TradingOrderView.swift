import SwiftUI

struct TradingOrderView: View {
    @ObservedObject var viewModel: TradingViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.tabIsActive) private var tabIsActive

    @State private var isScrolling = false
    @State private var sourceAsset = ""
    @State private var targetAsset = ""
    @State private var amount = ""
    @State private var limitPrice = ""
    @State private var selectedOrder: TradingOrderAPI? = nil
    @State private var isDeletingOrder = false

    private var sourceAssets: [String] {
        let walletAssets = viewModel.allBalances
            .map { $0.assetDisplay }
            .filter { !$0.isEmpty }
        let unique = Array(Set(walletAssets)).sorted()
        return unique.isEmpty ? ["USDT"] : unique
    }
    private var targetAssets: [String] {
        let all = viewModel.currencies.map { $0.symbol }
        let filtered = all.filter { $0 != sourceAsset }
        return filtered.isEmpty ? ["BTC", "ETH", "SOL", "BNB"].filter { $0 != sourceAsset } : filtered
    }
    private var sourceBalance: Double { viewModel.availableBalance(for: sourceAsset) }

    private var bg: Color    { colorScheme == .dark ? Color(hex: "#0E0E0E") : Color(hex: "#EFF2F5") }
    private var ink: Color   { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }
    private var teal: Color  { Color(hex: "#025D60") }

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
                            OrderFormSection(
                                sourceAssets: sourceAssets,
                                targetAssets: targetAssets,
                                sourceAsset: $sourceAsset,
                                targetAsset: $targetAsset,
                                amount: $amount,
                                limitPrice: $limitPrice,
                                availableBalance: sourceBalance,
                                errorMessage: viewModel.errorMessage,
                                isSubmitting: viewModel.isSubmittingOrder,
                                colorScheme: colorScheme,
                                onPlace: {
                                    guard let amt = Double(amount), amt > 0,
                                          let lp = Double(limitPrice), lp > 0 else { return }
                                    Task {
                                        await viewModel.createOrder(
                                            sourceAsset: sourceAsset,
                                            targetAsset: targetAsset,
                                            amount: amt,
                                            limitPrice: lp
                                        )
                                        amount = ""; limitPrice = ""
                                    }
                                }
                            )

                            ordersSection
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
        .navigationTitle("trading.orders.title".localized)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { seedDefaults() }
        .onChange(of: viewModel.currencies.map { $0.symbol }) { _, _ in seedDefaults() }
        .onChange(of: viewModel.allBalances.map { $0.assetDisplay }) { _, _ in seedDefaults() }
        .sheet(item: $selectedOrder) { order in
            OrderDetailSheet(
                order: order,
                isDeletingOrder: $isDeletingOrder,
                onDelete: {
                    Task {
                        isDeletingOrder = true
                        await viewModel.cancelOrder(id: order.id)
                        isDeletingOrder = false
                        selectedOrder = nil
                    }
                }
            )
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }

    private func seedDefaults() {
        guard !sourceAssets.isEmpty else { return }
        if sourceAsset.isEmpty || !sourceAssets.contains(sourceAsset) { sourceAsset = sourceAssets[0] }
        if targetAsset.isEmpty || targetAsset == sourceAsset || !targetAssets.contains(targetAsset) {
            targetAsset = targetAssets.first ?? sourceAssets.first(where: { $0 != sourceAsset }) ?? sourceAsset
        }
    }

    // MARK: - Orders list

    private var ordersSection: some View {
        VStack(spacing: 0) {
            HStack {
                Text("trading.orders.history".localized)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(ink)
                Spacer()
            }
            .padding(.horizontal, 20).padding(.top, 20).padding(.bottom, 12)

            Divider().opacity(colorScheme == .dark ? 0.12 : 0.06)

            if viewModel.isLoadingOrders {
                TradingHistorySkeleton()
            } else if viewModel.orders.isEmpty {
                Text("trading.orders.empty".localized)
                    .font(.system(size: 14))
                    .foregroundColor(colorScheme == .dark ? Color.white.opacity(0.5) : Color(hex: "#0E0E0E").opacity(0.5))
                    .padding(.vertical, 28)
            } else {
                ForEach(Array(viewModel.orders.enumerated()), id: \.element.id) { idx, order in
                    OrderHistoryRow(order: order, colorScheme: colorScheme)
                        .contentShape(Rectangle())
                        .onTapGesture { selectedOrder = order }

                    if idx < viewModel.orders.count - 1 {
                        Divider()
                            .padding(.leading, 20)
                            .opacity(colorScheme == .dark ? 0.1 : 0.06)
                    }
                }
            }
            Spacer(minLength: 16)
        }
        .glassCard(.surface)
    }
}

// MARK: - Order Form Section

private struct OrderFormSection: View {
    let sourceAssets: [String]
    let targetAssets: [String]
    @Binding var sourceAsset: String
    @Binding var targetAsset: String
    @Binding var amount: String
    @Binding var limitPrice: String
    let availableBalance: Double
    let errorMessage: String?
    let isSubmitting: Bool
    let colorScheme: ColorScheme
    let onPlace: () -> Void

    @State private var amountText = ""
    @State private var limitPriceText = ""
    @State private var direction = "buy"

    private let teal = Color(hex: "#025D60")
    private var ink: Color   { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }
    private var sub: Color   { colorScheme == .dark ? Color.white.opacity(0.5) : Color(hex: "#0E0E0E").opacity(0.6) }
    private var inputBg: Color { colorScheme == .dark ? Color.white.opacity(0.09) : Color.white }

    private var enteredAmount: Double { Double(amount) ?? 0 }
    private var isInsufficientBalance: Bool { enteredAmount > 0 && enteredAmount > availableBalance }
    private var canPlace: Bool { enteredAmount > 0 && (Double(limitPrice) ?? 0) > 0 && !isInsufficientBalance }

    private var formattedBalance: String {
        let fmt = NumberFormatter()
        fmt.numberStyle = .decimal
        fmt.maximumFractionDigits = 8
        fmt.minimumFractionDigits = 2
        return fmt.string(from: NSNumber(value: availableBalance)) ?? String(format: "%.2f", availableBalance)
    }

    var body: some View {
        VStack(spacing: 20) {
            // Direction toggle
            fieldSection(label: "trading.orders.direction".localized) {
                directionToggle
            }

            // Source asset
            fieldSection(label: direction == "buy" ? "trading.orders.from".localized : "trading.orders.to".localized) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(sourceAssets, id: \.self) { sym in
                            OrderAssetChip(symbol: sym, isSelected: sourceAsset == sym, colorScheme: colorScheme) {
                                sourceAsset = sym
                                if targetAsset == sym {
                                    targetAsset = targetAssets.first(where: { $0 != sym }) ?? sym
                                }
                            }
                        }
                    }
                    .padding(.vertical, 2)
                }
            }

            // Target asset
            fieldSection(label: direction == "buy" ? "trading.orders.to".localized : "trading.orders.from".localized) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(targetAssets, id: \.self) { sym in
                            OrderAssetChip(symbol: sym, isSelected: targetAsset == sym, colorScheme: colorScheme) {
                                targetAsset = sym
                            }
                        }
                    }
                    .padding(.vertical, 2)
                }
            }

            // Amount
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    Text("trading.orders.amount".localized)
                        .font(.system(size: 14))
                        .foregroundColor(sub)
                    Spacer()
                    Text("\("trading.orders.available".localized): \(formattedBalance) \(sourceAsset)")
                        .font(.system(size: 12))
                        .foregroundColor(sub)
                }
                styledInput(text: $amountText, placeholder: "0.00", suffix: sourceAsset)
                    .onChange(of: amountText) { _, v in amount = v }
                    .onAppear { amountText = amount }
                if isInsufficientBalance {
                    Text("trading.orders.insufficient_balance".localized)
                        .font(.system(size: 12))
                        .foregroundColor(AppColors.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }

            // Limit price
            fieldSection(label: "trading.orders.price".localized) {
                styledInput(text: $limitPriceText, placeholder: "0.00", suffix: sourceAsset)
                    .onChange(of: limitPriceText) { _, v in limitPrice = v }
                    .onAppear { limitPriceText = limitPrice }
            }

            if let err = errorMessage {
                Text(err)
                    .font(.system(size: 12))
                    .foregroundColor(AppColors.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            // CTA
            Button(action: onPlace) {
                ZStack {
                    if isSubmitting {
                        ProgressView().progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text("trading.orders.place".localized)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(canPlace ? teal : teal.opacity(0.4))
                .clipShape(Capsule())
            }
            .disabled(!canPlace || isSubmitting)
            .buttonStyle(.plain)
        }
        .padding(20)
        .glassCard(.surface)
    }

    @ViewBuilder
    private var directionToggle: some View {
        HStack(spacing: 10) {
            directionPill("buy", label: "trading.orders.buy".localized)
            directionPill("sell", label: "trading.orders.sell".localized)
        }
    }

    private func directionPill(_ value: String, label: String) -> some View {
        Button(action: {
            direction = value
            swap(&sourceAsset, &targetAsset)
        }) {
            Text(label)
                .font(.system(size: 16))
                .foregroundColor(direction == value ? teal : Color(hex: "#717680"))
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(direction == value ? teal.opacity(0.1) : inputBg)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(direction == value ? teal : Color.clear, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }

    private func fieldSection<C: View>(label: String, @ViewBuilder content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(sub)
            content()
        }
    }

    private func styledInput(text: Binding<String>, placeholder: String, suffix: String) -> some View {
        HStack {
            TextField(placeholder, text: text)
                .font(.system(size: 16))
                .foregroundColor(ink)
                .keyboardType(.decimalPad)
            Text(suffix)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(sub)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(inputBg)
        .cornerRadius(12)
    }
}

// MARK: - Asset Chip

private struct OrderAssetChip: View {
    let symbol: String
    let isSelected: Bool
    let colorScheme: ColorScheme
    let onTap: () -> Void

    private let teal = Color(hex: "#025D60")
    private var color: Color { CurrencyConfig.iconColor(for: symbol) }
    private var chipBg: Color {
        if isSelected { return teal.opacity(0.1) }
        return colorScheme == .dark ? Color.white.opacity(0.08) : Color.white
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

// MARK: - Order History Row

private struct OrderHistoryRow: View {
    let order: TradingOrderAPI
    let colorScheme: ColorScheme

    private var ink: Color { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }
    private var sub: Color { colorScheme == .dark ? Color.white.opacity(0.5) : Color(hex: "#0E0E0E").opacity(0.55) }

    private var statusColor: Color {
        switch order.status?.lowercased() {
        case "filled":         return AppColors.green
        case "cancelled":      return sub
        case "partial":        return .orange
        case "review_pending": return Color(hex: "#F59E0B")
        default:               return Color(hex: "#3B82F6")
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(statusColor.opacity(0.12))
                    .frame(width: 44, height: 44)
                VStack(spacing: 1) {
                    Text(order.sourceAsset ?? "—")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(statusColor)
                    Image(systemName: "arrow.right")
                        .font(.system(size: 7, weight: .bold))
                        .foregroundColor(sub)
                    Text(order.targetAsset ?? "—")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(ink)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(order.pair)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(ink)
                Text("\(order.amount ?? "0") \(order.sourceAsset ?? "")")
                    .font(.system(size: 13))
                    .foregroundColor(sub)
                Text(parseDate(order.createdAt).formatted(date: .abbreviated, time: .shortened))
                    .font(.system(size: 11))
                    .foregroundColor(sub.opacity(0.7))
            }

            Spacer()

            let label = order.statusTranslate?.isEmpty == false
                ? order.statusTranslate!
                : (order.status ?? "—").capitalized
            Text(label)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(statusColor)
                .padding(.horizontal, 10).padding(.vertical, 4)
                .background(statusColor.opacity(0.1))
                .cornerRadius(8)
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

// MARK: - Order Detail Sheet

private struct OrderDetailSheet: View {
    let order: TradingOrderAPI
    @Binding var isDeletingOrder: Bool
    var onDelete: () -> Void

    @Environment(\.colorScheme) private var colorScheme

    private var ink: Color { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }
    private var sub: Color { colorScheme == .dark ? Color.white.opacity(0.5) : Color(hex: "#0E0E0E").opacity(0.55) }
    private var bg: Color  { colorScheme == .dark ? Color(hex: "#0E0E0E") : Color(hex: "#EFF2F5") }
    private var rowBg: Color { colorScheme == .dark ? Color.white.opacity(0.05) : Color.black.opacity(0.03) }

    private var statusColor: Color {
        switch order.status?.lowercased() {
        case "filled":         return AppColors.green
        case "cancelled":      return sub
        case "partial":        return .orange
        case "review_pending": return Color(hex: "#F59E0B")
        default:               return Color(hex: "#3B82F6")
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("trading.orders.detail.title".localized)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(ink)
                Spacer()
                let displayStatus = order.statusTranslate?.isEmpty == false
                    ? order.statusTranslate!
                    : (order.status ?? "—").capitalized
                Text(displayStatus)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(statusColor)
                    .padding(.horizontal, 12).padding(.vertical, 5)
                    .background(statusColor.opacity(0.1))
                    .cornerRadius(10)
            }
            .padding(.horizontal, 20).padding(.top, 24).padding(.bottom, 20)

            Divider().opacity(colorScheme == .dark ? 0.12 : 0.06)

            ScrollView {
                VStack(spacing: 0) {
                    HStack(spacing: 24) {
                        VStack(spacing: 4) {
                            Text("trading.orders.detail.from".localized)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(sub)
                            Text(order.sourceAsset ?? "—")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(ink)
                        }
                        Image(systemName: "arrow.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(sub)
                        VStack(spacing: 4) {
                            Text("trading.orders.detail.to".localized)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(sub)
                            Text(order.targetAsset ?? "—")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(ink)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
                    .background(rowBg)

                    VStack(spacing: 0) {
                        detailRow("trading.orders.amount".localized,
                                  value: "\(order.amount ?? "—") \(order.sourceAsset ?? "")")
                        if let lp = order.limitPrice, !lp.isEmpty {
                            detailRow("trading.orders.detail.limitPrice".localized,
                                      value: "\(lp) \(order.sourceAsset ?? "")")
                        }
                        if let ra = order.resultingAmount, Double(ra) != 0 {
                            detailRow("trading.orders.detail.resultingAmount".localized,
                                      value: "\(ra) \(order.targetAsset ?? "")")
                        }
                        if let rp = order.resultingPrice, Double(rp) != 0 {
                            detailRow("trading.orders.detail.resultingPrice".localized,
                                      value: "\(rp) \(order.sourceAsset ?? "")")
                        }
                        detailRow("trading.orders.detail.createdAt".localized,
                                  value: parseDate(order.createdAt).formatted(date: .abbreviated, time: .shortened))
                        if let upd = order.updatedAt {
                            detailRow("trading.orders.detail.updatedAt".localized,
                                      value: parseDate(upd).formatted(date: .abbreviated, time: .shortened))
                        }
                        if let reason = order.cancelReason, !reason.isEmpty {
                            detailRow("trading.orders.detail.cancelReason".localized, value: reason)
                        }
                        if let desc = order.statusDescription, !desc.isEmpty {
                            detailRow("status_description".localized, value: desc)
                        }
                    }
                    .padding(.horizontal, 20).padding(.top, 8)

                    Button(action: onDelete) {
                        HStack(spacing: 8) {
                            if isDeletingOrder {
                                ProgressView().progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Image(systemName: "trash.fill")
                                    .font(.system(size: 15, weight: .medium))
                                Text("trading.orders.detail.delete".localized)
                                    .font(.system(size: 16, weight: .medium))
                            }
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity).frame(height: 56)
                        .background(isDeletingOrder ? AppColors.grey : AppColors.Profile.logout)
                        .clipShape(Capsule())
                    }
                    .disabled(isDeletingOrder)
                    .padding(.horizontal, 20).padding(.top, 20).padding(.bottom, 36)
                }
            }
        }
        .background(bg.ignoresSafeArea())
    }

    private func detailRow(_ label: String, value: String) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text(label)
                    .font(.system(size: 13))
                    .foregroundColor(sub)
                Spacer()
                Text(value)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(ink)
                    .multilineTextAlignment(.trailing)
            }
            .padding(.vertical, 14)
            Divider().opacity(colorScheme == .dark ? 0.1 : 0.06)
        }
    }

    private func parseDate(_ str: String?) -> Date {
        guard let str else { return Date() }
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f.date(from: str) ?? Date()
    }
}
