import SwiftUI

// MARK: - Reusable shimmer modifier

private struct ShimmerModifier: ViewModifier {
    @State private var opacity: Double = 0.3
    func body(content: Content) -> some View {
        content
            .opacity(opacity)
            .onAppear {
                withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                    opacity = 0.7
                }
            }
    }
}

private extension View {
    func shimmer() -> some View { modifier(ShimmerModifier()) }
}

// MARK: - Wallet card balance skeleton (used in TradingView dashboard)

struct TradingBalanceSkeleton: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Rectangle()
                .fill(Color.white.opacity(0.4))
                .frame(width: 160, height: 32)
                .cornerRadius(8)
                .shimmer()
            Rectangle()
                .fill(Color.white.opacity(0.3))
                .frame(width: 100, height: 14)
                .cornerRadius(6)
                .shimmer()
        }
    }
}

// MARK: - Wallet list row skeleton

struct TradingWalletRowSkeleton: View {
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(AppColors.lightSkeleton)
                .frame(width: 44, height: 44)
                .shimmer()
            VStack(alignment: .leading, spacing: 6) {
                Rectangle()
                    .fill(AppColors.lightSkeleton)
                    .frame(width: 80, height: 14)
                    .cornerRadius(6)
                    .shimmer()
                Rectangle()
                    .fill(AppColors.lightSkeleton)
                    .frame(width: 120, height: 11)
                    .cornerRadius(5)
                    .shimmer()
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 6) {
                Rectangle()
                    .fill(AppColors.lightSkeleton)
                    .frame(width: 70, height: 14)
                    .cornerRadius(6)
                    .shimmer()
                Rectangle()
                    .fill(AppColors.lightSkeleton)
                    .frame(width: 45, height: 11)
                    .cornerRadius(5)
                    .shimmer()
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

// MARK: - History row skeleton (deposit / order / withdrawal)

struct TradingHistoryRowSkeleton: View {
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(AppColors.lightSkeleton)
                .frame(width: 40, height: 40)
                .shimmer()
            VStack(alignment: .leading, spacing: 6) {
                Rectangle()
                    .fill(AppColors.lightSkeleton)
                    .frame(width: 90, height: 13)
                    .cornerRadius(6)
                    .shimmer()
                Rectangle()
                    .fill(AppColors.lightSkeleton)
                    .frame(width: 130, height: 11)
                    .cornerRadius(5)
                    .shimmer()
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 6) {
                Rectangle()
                    .fill(AppColors.lightSkeleton)
                    .frame(width: 70, height: 13)
                    .cornerRadius(6)
                    .shimmer()
                Rectangle()
                    .fill(AppColors.lightSkeleton)
                    .frame(width: 50, height: 18)
                    .cornerRadius(6)
                    .shimmer()
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

// MARK: - Stacked history skeletons helper

struct TradingHistorySkeleton: View {
    var count: Int = 3
    var body: some View {
        VStack(spacing: 0) {
            ForEach(0..<count, id: \.self) { i in
                TradingHistoryRowSkeleton()
                if i < count - 1 {
                    Divider().padding(.leading, 56).opacity(0.06)
                }
            }
        }
    }
}
