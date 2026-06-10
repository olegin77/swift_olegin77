import SwiftUI

struct WhiteButton: View {
    let buttonText: String
    let onPress: () -> Void
    var disabled: Bool = false
    var loading: Bool = false
    var leftIcon: String? = nil
    var rightIcon: String? = nil
    var rightIconRotation: Double = 0
    var rightIconColor: Color? = nil
    
    var body: some View {
        Button(action: onPress) {
            HStack(spacing: 8) {
                if loading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: AppColors.textPrimary))
                } else {
                    if let leftIcon = leftIcon {
                        Image(systemName: leftIcon)
                            .foregroundColor(AppColors.textPrimary)
                    }
                    
                    Text(buttonText)
                        .font(.urbanist(size: 16, weight: .semibold))
                        .foregroundColor(AppColors.textPrimary)
                        .lineSpacing(8) // 150% line-height (16 * 1.5 = 24, spacing = 24 - 16 = 8)
                    
                    Spacer()
                    
                    if let rightIcon = rightIcon {
                        Image(systemName: rightIcon)
                            .foregroundColor(rightIconColor ?? AppColors.textSecondary)
                            .rotationEffect(.degrees(rightIconRotation))
                            .animation(.easeInOut(duration: 0.2), value: rightIconRotation)
                    }
                }
            }
            .contentShape(Rectangle())
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .frame(height: 64)
            .background(AppColors.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(AppColors.border, lineWidth: 1)
            )
            .cornerRadius(24)
        }
        .disabled(disabled || loading)
    }
}
