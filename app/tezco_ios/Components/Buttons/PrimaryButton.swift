import SwiftUI

struct PrimaryButton: View {
    let buttonText: String
    let onPress: () -> Void
    var disabled: Bool = false
    var loading: Bool = false
    
    var body: some View {
        Button(action: onPress) {
            HStack(spacing: 8) {
                if loading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text(buttonText)
                        .font(.urbanist(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .lineSpacing(8) // 150% line-height (16 * 1.5 = 24, spacing = 24 - 16 = 8)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .frame(height: 64)
            .background((disabled || loading) ? AppColors.grey : AppColors.primaryButton)
            .cornerRadius(24)
        }
        .disabled(disabled || loading)
    }
}

// Keep GradientButton as an alias for backward compatibility during migration
typealias GradientButton = PrimaryButton
