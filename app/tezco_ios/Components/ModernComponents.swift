import SwiftUI

// MARK: - Modern Card Component

struct ModernCard<Content: View>: View {
    let content: Content
    var backgroundColor: Color = AppColors.surface
    var cornerRadius: CGFloat = 24
    var padding: CGFloat = 16
    var shadow: Bool = true
    
    init(
        backgroundColor: Color = AppColors.surface,
        cornerRadius: CGFloat = 24,
        padding: CGFloat = 16,
        shadow: Bool = true,
        @ViewBuilder content: () -> Content
    ) {
        self.backgroundColor = backgroundColor
        self.cornerRadius = cornerRadius
        self.padding = padding
        self.shadow = shadow
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(padding)
            .background(backgroundColor)
            .cornerRadius(cornerRadius)
            .if(shadow) { view in
                view.shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
            }
    }
}

// MARK: - Modern Header Component

struct ModernHeader: View {
    let title: String
    let showBackButton: Bool
    let onBack: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            if showBackButton {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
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
    }
}

// MARK: - Section Header Component

struct SectionHeader: View {
    let title: String
    let action: String?
    let onAction: (() -> Void)?
    
    var body: some View {
        HStack {
            Text(title)
                .font(.urbanist(size: 16, weight: .bold))
                .foregroundColor(AppColors.textPrimary)
            
            Spacer()
            
            if let action = action, let onAction = onAction {
                Button(action: onAction) {
                    Text(action)
                        .font(.urbanist(size: 14, weight: .semibold))
                        .foregroundColor(AppColors.Home.darkTeal)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

// MARK: - Modern Tab Bar Component

struct ModernTabBar: View {
    @Binding var selectedTab: Int
    let tabs: [String]
    let icons: [String]
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<tabs.count, id: \.self) { index in
                VStack(spacing: 4) {
                    Image(systemName: icons[index])
                        .font(.system(size: 24))
                        .foregroundColor(selectedTab == index ? AppColors.Home.darkTeal : AppColors.textSecondary)
                    
                    Text(tabs[index])
                        .font(.urbanist(size: 10, weight: .semibold))
                        .foregroundColor(selectedTab == index ? AppColors.Home.darkTeal : AppColors.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(selectedTab == index ? AppColors.Home.darkTeal.opacity(0.05) : Color.clear)
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = index
                    }
                }
            }
        }
        .background(AppColors.surface)
        .border(AppColors.border, width: 1)
    }
}

// MARK: - Modern List Item

struct ModernListItem: View {
    let icon: String
    let title: String
    let subtitle: String?
    let trailing: String?
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(AppColors.Home.darkTeal)
                    .frame(width: 32, height: 32)
                    .background(AppColors.Home.darkTeal.opacity(0.1))
                    .cornerRadius(8)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.urbanist(size: 16, weight: .semibold))
                        .foregroundColor(AppColors.textPrimary)
                    
                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.urbanist(size: 13, weight: .regular))
                            .foregroundColor(AppColors.textSecondary)
                    }
                }
                
                Spacer()
                
                if let trailing = trailing {
                    Text(trailing)
                        .font(.urbanist(size: 14, weight: .medium))
                        .foregroundColor(AppColors.textSecondary)
                }
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(AppColors.textSecondary)
            }
            .padding(12)
            .background(AppColors.surface)
            .cornerRadius(12)
        }
    }
}

// MARK: - Modern Toggle Item

struct ModernToggleItem: View {
    let icon: String
    let title: String
    let subtitle: String?
    @Binding var isOn: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(AppColors.Home.darkTeal)
                .frame(width: 32, height: 32)
                .background(AppColors.Home.darkTeal.opacity(0.1))
                .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.urbanist(size: 16, weight: .semibold))
                    .foregroundColor(AppColors.textPrimary)
                
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(.urbanist(size: 13, weight: .regular))
                        .foregroundColor(AppColors.textSecondary)
                }
            }
            
            Spacer()
            
            Toggle("", isOn: $isOn)
        }
        .padding(12)
        .background(AppColors.surface)
        .cornerRadius(12)
    }
}

// MARK: - Empty State Component

struct EmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String
    let action: String?
    let onAction: (() -> Void)?
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 48, weight: .light))
                .foregroundColor(AppColors.textSecondary.opacity(0.5))
            
            VStack(spacing: 8) {
                Text(title)
                    .font(.urbanist(size: 18, weight: .bold))
                    .foregroundColor(AppColors.textPrimary)
                
                Text(subtitle)
                    .font(.urbanist(size: 14, weight: .regular))
                    .foregroundColor(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            if let action = action, let onAction = onAction {
                GradientButton(buttonText: action, onPress: onAction)
                    .padding(.top, 8)
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity)
        .background(AppColors.appBackground)
        .cornerRadius(16)
    }
}

// MARK: - View Extension for Conditional Modifier

extension View {
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}
