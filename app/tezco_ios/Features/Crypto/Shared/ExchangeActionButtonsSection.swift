import SwiftUI

struct ActionButtonsSection: View {
    var onBuyTap: () -> Void = {}
    var onExchangeTap: () -> Void = {}
    var onSendTap: () -> Void = {}
    var onInvestTap: () -> Void = {}
    var onTradingTap: () -> Void = {}

    var body: some View {
        let threeColumns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 3)
        let twoColumns   = Array(repeating: GridItem(.flexible(), spacing: 8), count: 2)

        VStack(spacing: 8) {
            LazyVGrid(columns: threeColumns, spacing: 8) {
                ActionButton(icon: "plus",     title: "crypto.buy".localized,      color: Color(hex: "#025D60"), action: onBuyTap)
                ActionButton(icon: "exchange", title: "crypto.exchange".localized,  color: Color(hex: "#025D60"), action: onExchangeTap)
                ActionButton(icon: "cards",    title: "crypto.send".localized,      color: Color(hex: "#025D60"), action: onSendTap)
            }

            LazyVGrid(columns: twoColumns, spacing: 8) {
                ActionButton(icon: "cards",    title: "crypto.invest".localized,    color: Color(hex: "#FF671D"), action: onInvestTap)
                ActionButton(icon: "exchange", title: "crypto.trading".localized,   color: Color(hex: "#FF671D"), action: onTradingTap)
            }
        }
    }
}

struct ActionButton: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            GlassCard {
                VStack(spacing: 4) {
                    Image(icon)
                        .resizable()
                        .renderingMode(.template)
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                        .foregroundColor(AppColors.textPrimary)

                    Text(title)
                        .font(.urbanist(size: 13, weight: .semibold))
                        .foregroundColor(AppColors.textPrimary)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                }
                .frame(maxWidth: .infinity)
                .frame(minHeight: 66)
            }
            .background(
                RoundedRectangle(cornerRadius: GlassTokens.Radius.card, style: .continuous)
                    .fill(color.opacity(0.6))
            )
        }
        .buttonStyle(.plain)
    }
}

