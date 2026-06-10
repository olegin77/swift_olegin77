import SwiftUI

/// Read-only view showing the user's crypto balance, cards, and wallets.
struct BalancesView: View {
    let balance: AccountBalance?
    let isLoading: Bool
    let cards: [Card]
    let maskedTronAddress: String?

    @State private var showBalances = true
    @Environment(\.dismiss) private var dismiss

    private var wallets: [Wallet] {
        guard let masked = maskedTronAddress else { return [] }
        let balanceText: String
        if let bal = balance {
            balanceText = "\(bal.balanceString) \(bal.asset)"
        } else {
            balanceText = "0.00 USDT"
        }
        return [Wallet(id: UUID(), name: "home.tronWallet".localized, number: masked, balance: balanceText)]
    }

    var body: some View {
        ZStack {
            AppColors.appBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 20) {
                        // Total crypto balance card
                        GlassCard {
                            VStack(spacing: 8) {
                                HStack(spacing: 8) {
                                    Image("totalBalance")
                                        .renderingMode(.template)
                                    Text("home.totalBalance".localized)
                                        .font(.urbanist(size: 14, weight: .medium))
                                    Spacer()
                                    Button(action: { showBalances.toggle() }) {
                                        Image(showBalances ? "eye" : "eyeClosed")
                                            .renderingMode(.template)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 22, height: 22)
                                    }
                                    .buttonStyle(.plain)
                                }
                                .foregroundColor(AppColors.textPrimary)

                                if isLoading {
                                    BalanceSkeleton()
                                } else {
                                    HStack(alignment: .lastTextBaseline, spacing: 4) {
                                        Text(showBalances ? (balance?.balanceString ?? "0.00") : "••••••")
                                            .font(.urbanist(size: 36, weight: .bold))
                                            .foregroundColor(AppColors.textPrimary)
                                        Text(balance?.asset ?? "USDT")
                                            .font(.urbanist(size: 18, weight: .regular))
                                            .foregroundColor(AppColors.textSecondary)
                                        Spacer(minLength: 0)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.horizontal, 16)

                        // Cards section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("home.myCards".localized)
                                .font(.urbanist(size: 16, weight: .bold))
                                .foregroundColor(AppColors.textPrimary)
                                .padding(.horizontal, 16)

                            if cards.isEmpty {
                                GlassCard {
                                    Text("home.noCards".localized)
                                        .font(.urbanist(size: 14, weight: .regular))
                                        .foregroundColor(AppColors.textSecondary)
                                        .frame(maxWidth: .infinity, alignment: .center)
                                        .padding(.vertical, 12)
                                }
                                .padding(.horizontal, 16)
                            } else {
                                VStack(spacing: 12) {
                                    ForEach(cards) { card in
                                        CardItemView(card: card)
                                    }
                                }
                                .padding(.horizontal, 16)
                            }
                        }

                        // Wallets section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("home.wallets".localized)
                                .font(.urbanist(size: 16, weight: .bold))
                                .foregroundColor(AppColors.textPrimary)
                                .padding(.horizontal, 16)

                            if wallets.isEmpty {
                                GlassCard {
                                    Text("home.noWallets".localized)
                                        .font(.urbanist(size: 14, weight: .regular))
                                        .foregroundColor(AppColors.textSecondary)
                                        .frame(maxWidth: .infinity, alignment: .center)
                                        .padding(.vertical, 12)
                                }
                                .padding(.horizontal, 16)
                            } else {
                                VStack(spacing: 12) {
                                    ForEach(wallets) { wallet in
                                        WalletItemView(wallet: wallet, isLoading: false)
                                    }
                                }
                                .padding(.horizontal, 16)
                            }
                        }
                    }
                    .padding(.top, 16)
                    .padding(.bottom, 120)
                }
                .scrollIndicators(.hidden)
            }
        }
        .navigationTitle("home.myBalances".localized)
        .navigationBarTitleDisplayMode(.inline)
    }
}
