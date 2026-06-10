import SwiftUI

struct FillCardView: View {
    let cards: [Card]

    @State private var fromCard: Card?
    @State private var toCard: Card?
    @State private var amount: String = ""
    @State private var showFromPicker = false
    @State private var showToPicker = false

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @ObservedObject private var appTheme = AppTheme.shared

    private let teal = Color(hex: "#025D60")
    private let accentBlue = Color(hex: "#3578FF")

    private var cardBg: Color {
        colorScheme == .dark ? Color.white.opacity(0.08) : Color.black.opacity(0.05)
    }
    private var inputBg: Color {
        colorScheme == .dark ? Color(hex: "#1A1A1A") : Color(hex: "#EFEFEF")
    }
    private var dimText: Color { AppColors.textSecondary }
    private var primaryText: Color { AppColors.textPrimary }
    private var swapBg: Color {
        colorScheme == .dark ? Color.white.opacity(0.2) : Color.black.opacity(0.08)
    }
    private var feeBoxBg: Color {
        colorScheme == .dark ? Color.white.opacity(0.04) : Color.black.opacity(0.04)
    }

    var body: some View {
        ZStack(alignment: .top) {
            AppColors.appBackground.ignoresSafeArea()

            // Background animation clipped to top section
            GeometryReader { geo in
                if appTheme.animationName != AppTheme.noAnimation {
                    LottieView(
                        animationName: appTheme.animationName,
                        speed: appTheme.speed,
                        contentMode: .scaleAspectFill,
                        resumeTrigger: appTheme.resumeTrigger
                    )
                    .frame(maxWidth: .infinity)
                    .frame(height: UIScreen.main.bounds.height * 0.41)
                    .clipped()
                    .clipShape(RoundedCorner(radius: 24, corners: [.bottomLeft, .bottomRight]))
                }
            }
            .ignoresSafeArea()
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 16) {
                        cardSelectorSection
                            .padding(.horizontal, 16)
                        inputSection
                            .padding(.horizontal, 16)
                        feeBox
                            .padding(.horizontal, 16)
                    }
                    .padding(.top, 16)
                    .padding(.bottom, 16)
                }
                .scrollIndicators(.hidden)
                .scrollDismissesKeyboard(.interactively)
                .safeAreaInset(edge: .bottom) {
                    fillButton
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(AppColors.appBackground)
                }
            }
        }
        .navigationTitle("fill.card.title".localized)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { AppState.shared.isTabBarHidden = true }
        .onDisappear { AppState.shared.isTabBarHidden = false }
        .sheet(isPresented: $showFromPicker) {
            CardPickerSheet(cards: cards, selected: fromCard) { card in
                fromCard = card
                if toCard?.id == card.id { toCard = nil }
            }
        }
        .sheet(isPresented: $showToPicker) {
            CardPickerSheet(cards: cards, selected: toCard) { card in
                toCard = card
                if fromCard?.id == card.id { fromCard = nil }
            }
        }
    }

    // MARK: - Card Selector Section

    private var cardSelectorSection: some View {
        ZStack(alignment: .center) {
            VStack(spacing: 8) {
                cardRow(
                    label: "fill.card.from".localized,
                    card: fromCard
                ) { showFromPicker = true }

                cardRow(
                    label: "fill.card.to".localized,
                    card: toCard
                ) { showToPicker = true }
            }

            // Swap button
            swapButton
        }
    }

    private func cardRow(label: String, card: Card?, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                // Currency badge
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.black.opacity(0.2))
                        .frame(width: 80, height: 48)
                    Text(card?.currency ?? "–")
                        .font(.urbanist(size: 14, weight: .medium))
                        .foregroundColor(accentBlue)
                        .tracking(-0.28)
                        .lineLimit(1)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(card?.bankName ?? label)
                        .font(.urbanist(size: 16, weight: .medium))
                        .foregroundColor(primaryText)
                        .tracking(-0.16)
                        .lineLimit(1)
                    HStack(spacing: 4) {
                        Text(card?.cardNumber ?? "•••• ••••")
                            .font(.urbanist(size: 12, weight: .medium))
                            .foregroundColor(dimText)
                            .tracking(-0.24)
                            .lineLimit(1)
                        Text("•")
                            .font(.urbanist(size: 12, weight: .medium))
                            .foregroundColor(dimText)
                        Text(card != nil ? "fill.card.balance".localized : "fill.card.select".localized)
                            .font(.urbanist(size: 12, weight: .medium))
                            .foregroundColor(dimText)
                            .tracking(-0.24)
                            .lineLimit(1)
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.down")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(primaryText)
                    .frame(width: 20, height: 20)
            }
            .padding(24)
            .frame(maxWidth: .infinity, minHeight: 96)
            .background(cardBg, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var swapButton: some View {
        Button {
            let temp = fromCard
            fromCard = toCard
            toCard = temp
        } label: {
            Image(systemName: "arrow.up.arrow.down")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(primaryText)
                .frame(width: 20, height: 20)
                .padding(12)
                .background(swapBg, in: Circle())
        }
        .buttonStyle(.plain)
        .frame(width: 44, height: 44)
    }

    // MARK: - Input Section

    private var inputSection: some View {
        VStack(spacing: 16) {
            // From wallet / card input
            inputField(
                label: "fill.card.fromLabel".localized,
                text: fromCard.map { "\($0.bankName) · \($0.cardNumber)" } ?? "",
                placeholder: "fill.card.fromPlaceholder".localized,
                showChevron: true
            ) { showFromPicker = true }

            // Amount input
            VStack(alignment: .leading, spacing: 12) {
                Text("fill.card.amount".localized)
                    .font(.urbanist(size: 14, weight: .regular))
                    .foregroundColor(dimText)
                    .tracking(-0.28)

                HStack {
                    TextField("fill.card.amountPlaceholder".localized, text: $amount)
                        .keyboardType(.decimalPad)
                        .font(.urbanist(size: 16, weight: .regular))
                        .foregroundColor(primaryText)
                        .tracking(-0.32)
                        .tint(teal)
                    Spacer(minLength: 0)
                }
                .padding(16)
                .frame(height: 50)
                .background(inputBg, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            // Info labels
            VStack(alignment: .leading, spacing: 12) {
                Text("fill.card.commissionNote".localized)
                    .font(.urbanist(size: 14, weight: .regular))
                    .foregroundColor(teal)
                    .tracking(-0.28)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text("fill.card.limitNote".localized)
                    .font(.urbanist(size: 14, weight: .regular))
                    .foregroundColor(dimText)
                    .tracking(-0.28)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func inputField(
        label: String,
        text: String,
        placeholder: String,
        showChevron: Bool,
        action: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(label)
                .font(.urbanist(size: 14, weight: .regular))
                .foregroundColor(dimText)
                .tracking(-0.28)

            Button(action: action) {
                HStack {
                    Text(text.isEmpty ? placeholder : text)
                        .font(.urbanist(size: 16, weight: .regular))
                        .foregroundColor(text.isEmpty ? dimText : primaryText)
                        .tracking(-0.32)
                        .lineLimit(1)
                    Spacer(minLength: 0)
                    if showChevron {
                        Image(systemName: "chevron.down")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(primaryText)
                            .frame(width: 24, height: 24)
                    }
                }
                .padding(16)
                .frame(height: 50)
                .background(inputBg, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Fee Box

    private var feeBox: some View {
        VStack(spacing: 24) {
            HStack {
                Text("fill.card.commission".localized)
                    .font(.urbanist(size: 12, weight: .medium))
                    .foregroundColor(dimText)
                    .tracking(-0.24)
                Spacer()
                Text("0.00")
                    .font(.urbanist(size: 14, weight: .medium))
                    .foregroundColor(primaryText)
                    .tracking(-0.28)
            }
            Text("fill.card.totalInfo".localized)
                .font(.urbanist(size: 14, weight: .regular))
                .foregroundColor(primaryText)
                .tracking(-0.28)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .background(feeBoxBg, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    // MARK: - Fill Button

    private var fillButton: some View {
        Button {
            // TODO: handle submission
        } label: {
            Text("fill.card.button".localized)
                .font(.urbanist(size: 16, weight: .medium))
                .foregroundColor(.white)
                .tracking(-0.32)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(teal, in: Capsule())
        }
        .buttonStyle(.plain)
        .disabled(fromCard == nil || toCard == nil || amount.isEmpty)
        .opacity(fromCard == nil || toCard == nil || amount.isEmpty ? 0.5 : 1)
    }
}

// MARK: - Card Picker Sheet

private struct CardPickerSheet: View {
    let cards: [Card]
    let selected: Card?
    let onSelect: (Card) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    private var listBg: Color {
        colorScheme == .dark ? Color(hex: "#1A1A1A") : AppColors.surface
    }
    private var handleColor: Color {
        colorScheme == .dark ? Color.white.opacity(0.3) : Color.black.opacity(0.2)
    }
    private var dividerColor: Color {
        colorScheme == .dark ? Color.white.opacity(0.08) : Color.black.opacity(0.06)
    }

    var body: some View {
        VStack(spacing: 0) {
            // Handle
            Capsule()
                .fill(handleColor)
                .frame(width: 36, height: 4)
                .padding(.top, 12)
                .padding(.bottom, 20)

            Text("fill.card.selectCard".localized)
                .font(.urbanist(size: 17, weight: .medium))
                .foregroundColor(AppColors.textPrimary)
                .padding(.bottom, 16)

            VStack(spacing: 0) {
                ForEach(cards) { card in
                    Button {
                        onSelect(card)
                        dismiss()
                    } label: {
                        HStack(spacing: 12) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(Color.black.opacity(0.2))
                                    .frame(width: 44, height: 44)
                                Text(card.currency)
                                    .font(.urbanist(size: 13, weight: .medium))
                                    .foregroundColor(Color(hex: "#3578FF"))
                            }
                            VStack(alignment: .leading, spacing: 4) {
                                Text(card.bankName)
                                    .font(.urbanist(size: 16, weight: .medium))
                                    .foregroundColor(AppColors.textPrimary)
                                Text(card.cardNumber)
                                    .font(.urbanist(size: 13, weight: .regular))
                                    .foregroundColor(AppColors.textSecondary)
                            }
                            Spacer()
                            if card.id == selected?.id {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(Color(hex: "#025D60"))
                            }
                        }
                        .padding(.horizontal, 20)
                        .frame(height: 64)
                    }
                    .buttonStyle(.plain)

                    if card.id != cards.last?.id {
                        Divider()
                            .background(dividerColor)
                            .padding(.leading, 76)
                    }
                }
            }
            .background(listBg, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .padding(.horizontal, 16)

            Spacer(minLength: 0)
        }
        .background(AppColors.appBackground)
        .presentationDetents([.height(CGFloat(cards.count) * 64 + 130)])
        .presentationDragIndicator(.hidden)
        .presentationCornerRadius(24)
    }
}

// MARK: - Preview

#if DEBUG
struct FillCardView_Previews: PreviewProvider {
    static let sampleCards: [Card] = [
        Card(id: UUID(), bankName: "Humo Premium", cardNumber: "•••• 9506",
             balanceAmount: "1 250.00", currency: "UZS", expiryDate: "01/27", network: .humo),
        Card(id: UUID(), bankName: "Uzcard Standard", cardNumber: "•••• 7844",
             balanceAmount: "320.00", currency: "UZS", expiryDate: "03/26", network: .uzcard)
    ]
    static var previews: some View {
        NavigationStack {
            FillCardView(cards: sampleCards)
        }
        .preferredColorScheme(.dark)
    }
}
#endif
