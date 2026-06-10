import SwiftUI

struct InvestView: View {
    @StateObject private var viewModel = InvestViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            AppColors.appBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 20) {
                        InvestCardView(
                            title: "invest.cardDailyTitle".localized,
                            amount: "invest.cardDailyAmount".localized,
                            rate: "invest.cardDailyRate".localized,
                            badge: "invest.cardDailyBadge".localized,
                            points: [
                                "invest.cardDailyPoint1".localized,
                                "invest.cardDailyPoint2".localized,
                                "invest.cardDailyPoint3".localized,
                                "invest.cardDailyPoint4".localized,
                                "invest.cardDailyPoint5".localized
                            ]
                        )
                        InvestCardView(
                            title: "invest.cardGoalTitle".localized,
                            amount: "invest.cardGoalAmount".localized,
                            rate: "invest.cardGoalRate".localized,
                            badge: "invest.cardGoalBadge".localized,
                            points: [
                                "invest.cardGoalPoint1".localized,
                                "invest.cardGoalPoint2".localized,
                                "invest.cardGoalPoint3".localized,
                                "invest.cardGoalPoint4".localized,
                                "invest.cardGoalPoint5".localized
                            ]
                        )
                        Text("crypto.disclaimer".localized)
                            .font(.urbanist(size: 12, weight: .regular))
                            .foregroundColor(AppColors.textSecondary)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 4)
                            .padding(.bottom, 32)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 20)
                    .padding(.bottom, 80)
                }
                .scrollIndicators(.hidden)
                .scrollContentBackground(.hidden)
                .background(Color.clear)
            }
        }
        .navigationTitle("invest.title".localized)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { viewModel.onAppear() }
    }
}

private struct InvestCardView: View {
    let title: String
    let amount: String
    let rate: String
    let badge: String
    let points: [String]

    var body: some View {
        VStack(spacing: 16) {
            VStack(spacing: 10) {
                Text(title)
                    .font(.urbanist(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(999)

                Text(amount)
                    .font(.urbanist(size: 32, weight: .bold))
                    .foregroundColor(.white)

                Text(rate)
                    .font(.urbanist(size: 16, weight: .regular))
                    .foregroundColor(AppColors.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
            .background(AppColors.Home.darkTeal)
            .cornerRadius(14)

            VStack(alignment: .leading, spacing: 8) {
                InvestPointRow(text: badge)
                ForEach(points, id: \.self) { point in
                    InvestPointRow(text: point)
                }
            }

            Text("invest.comingSoon".localized)
                .font(.urbanist(size: 16, weight: .regular))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(AppColors.Home.darkTeal)
                .cornerRadius(12)
        }
        .padding(.vertical, 20)
        .padding(.horizontal, 16)
        .glassCard(.surface)
    }
}

private struct InvestPointRow: View {
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 20))
                .foregroundColor(AppColors.Home.darkTeal)
            Text(text)
                .font(.urbanist(size: 16, weight: .regular))
                .foregroundColor(AppColors.textPrimary)
            Spacer(minLength: 0)
        }
    }
}

