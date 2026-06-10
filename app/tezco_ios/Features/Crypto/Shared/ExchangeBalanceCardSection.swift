import SwiftUI

struct ExchangeBalanceCardSection: View {
    let balance: AccountBalance?
    let isLoading: Bool
    let isBalanceError: Bool
    let balanceErrorText: String?
    let maskedTronAddress: String?
    let copied: Bool
    @Binding var searchText: String
    let onCopyTron: () -> Void
    let onQrPayment: () -> Void
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                SearchBar(text: $searchText, useGlassBackground: true)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 10)

                GlassCard {
                    VStack(spacing: 12) {
                        Text("home.totalBalance".localized)
                            .font(.urbanist(size: 16, weight: .regular))
                            .foregroundColor(AppColors.textSecondary)
                        
                        if isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: AppColors.textPrimary))
                        } else {
                            Text(balanceText)
                                .font(.urbanist(size: 28, weight: .bold))
                                .foregroundColor(AppColors.textPrimary)
                        }
                        
                        if let maskedAddress = maskedTronAddress {
                            ZStack(alignment: .top) {
                                HStack(spacing: 8) {
                                    Text(maskedAddress)
                                        .font(.urbanist(size: 14, weight: .regular))
                                        .foregroundColor(AppColors.textSecondary)
                                    
                                    Button(action: onCopyTron) {
                                        Image("copy")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 18, height: 18)
                                            .foregroundColor(AppColors.textPrimary)
                                    }
                                }
                                
                                if copied {
                                    Text("copied".localized)
                                        .font(.urbanist(size: 12, weight: .regular))
                                        .foregroundColor(AppColors.textPrimary)
                                        .offset(y: -20)
                                }
                            }
                            .padding(.top, 8)
                        }
                        
                        GradientButton(
                            buttonText: "home.qrPayment".localized,
                            onPress: onQrPayment
                        )
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
        }
        .frame(height: 350)
        .cornerRadius(40, corners: [.bottomLeft, .bottomRight])
    }
    
    private var balanceText: String {
        if isBalanceError {
            return balanceErrorText ?? "home.balanceError".localized
        }
        if let balance {
            return "\(balance.balanceString) \(balance.asset)"
        }
        return "0.00 USDT"
    }
}

