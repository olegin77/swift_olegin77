import SwiftUI

struct CardsWalletSection: View {
    @Binding var showCardBalances: Bool
    let maskedTronAddress: String?
    let balance: AccountBalance?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("home.myCards".localized)
                    .font(.urbanist(size: 18, weight: .bold))
                    .foregroundColor(AppColors.textPrimary)
                Spacer()
                Toggle("Show balances", isOn: $showCardBalances)
                    .labelsHidden()
            }

            // Simple placeholder content showing TRON wallet and balance
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("home.tronWallet".localized)
                        .font(.urbanist(size: 14, weight: .semibold))
                        .foregroundColor(AppColors.textPrimary)
                    Spacer()
                    if let masked = maskedTronAddress {
                        Text(masked)
                            .font(.urbanist(size: 12, weight: .regular))
                            .foregroundColor(AppColors.textSecondary)
                    }
                }

                if showCardBalances {
                    if let bal = balance {
                        Text("\(bal.balanceString) \(bal.asset)")
                            .font(.urbanist(size: 16, weight: .bold))
                            .foregroundColor(AppColors.textPrimary)
                    } else {
                        Text("0.00 USDT")
                            .font(.urbanist(size: 16, weight: .bold))
                            .foregroundColor(AppColors.textPrimary)
                    }
                } else {
                    Text("••••••")
                        .font(.urbanist(size: 16, weight: .bold))
                        .foregroundColor(AppColors.textPrimary)
                }
            }
            .padding(16)
            .background(AppColors.surface)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(AppColors.border, lineWidth: 1)
            )
        }
        .padding(16)
    }
}
