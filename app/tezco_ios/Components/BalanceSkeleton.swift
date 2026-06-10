import SwiftUI

struct BalanceSkeleton: View {
    @State private var opacity: Double = 0.3
    
    var body: some View {
        VStack(spacing: 12) {
            // Skeleton for "Total Balance" label (already visible, so no skeleton needed)
            
            // Skeleton for balance amount (large text)
            Rectangle()
                .fill(AppColors.lightSkeleton)
                .frame(height: 32)
                .cornerRadius(8)
                .opacity(opacity)
            
            // Skeleton for TRON address
            Rectangle()
                .fill(AppColors.lightSkeleton)
                .frame(height: 20)
                .cornerRadius(4)
                .opacity(opacity)
        }
        .onAppear {
            withAnimation(
                Animation.easeInOut(duration: 1.0)
                    .repeatForever(autoreverses: true)
            ) {
                opacity = 0.7
            }
        }
    }
}

#Preview {
    BalanceSkeleton()
        .padding()
}
