import SwiftUI

struct Header: View {
    let title: String
    let showBackButton: Bool
    var onBack: (() -> Void)? = nil
    
    var body: some View {
        HStack(spacing: 16) {
            if showBackButton {
                Button(action: {
                    onBack?()
                }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(AppColors.textPrimary)
                }
            }
            
            Text(title)
                .font(.urbanist(size: 18, weight: .bold))
                .foregroundColor(AppColors.textPrimary)
            
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(AppColors.appBackground)
    }
}
