import SwiftUI

struct ThemesView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var theme = AppTheme.shared

    @State private var selectedAnimation: String
    @State private var selectedPosition: ThemePosition
    @State private var selectedSpeed: Double

    init() {
        _selectedAnimation = State(initialValue: AppTheme.shared.animationName)
        _selectedPosition  = State(initialValue: AppTheme.shared.position)
        _selectedSpeed     = State(initialValue: AppTheme.shared.speed)
    }

    private var hasChanges: Bool {
        selectedAnimation != AppTheme.shared.animationName ||
        selectedPosition  != AppTheme.shared.position ||
        abs(selectedSpeed - AppTheme.shared.speed) > 0.01
    }

    private let columns = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ZStack {
            AppColors.appBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {

                        // Live preview
                        HStack {
                            Spacer()
                            ZStack {
                                AppColors.appBackground
                                previewContent
                            }
                            .frame(width: 160, height: 300)
                            .cornerRadius(22)
                            .clipped()
                            .overlay(
                                RoundedRectangle(cornerRadius: 22)
                                    .stroke(AppColors.Home.darkTeal.opacity(0.4), lineWidth: 1.5)
                            )
                            .shadow(color: .black.opacity(0.12), radius: 12, x: 0, y: 4)
                            Spacer()
                        }

                        // Position picker
                        VStack(alignment: .leading, spacing: 8) {
                            Text("themes.position".localized)
                                .font(.urbanist(size: 13, weight: .semibold))
                                .foregroundColor(AppColors.textSecondary)
                                .padding(.horizontal, 16)

                            HStack(spacing: 0) {
                                ForEach(ThemePosition.allCases, id: \.self) { pos in
                                    Button(action: { selectedPosition = pos }) {
                                        Text(pos.label)
                                            .font(.urbanist(size: 13, weight: selectedPosition == pos ? .semibold : .regular))
                                            .foregroundColor(selectedPosition == pos ? .white : AppColors.textPrimary)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 10)
                                            .background(selectedPosition == pos ? AppColors.Home.darkTeal : Color.clear)
                                    }
                                }
                            }
                            .background(Color.black.opacity(0.05))
                            .cornerRadius(12)
                            .padding(.horizontal, 16)
                        }

                        // Speed picker
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("themes.speed".localized)
                                    .font(.urbanist(size: 13, weight: .semibold))
                                    .foregroundColor(AppColors.textSecondary)
                                Spacer()
                                Text(String(format: "%.1fx", selectedSpeed))
                                    .font(.urbanist(size: 13, weight: .semibold))
                                    .foregroundColor(AppColors.Home.darkTeal)
                            }
                            .padding(.horizontal, 16)

                            Slider(value: $selectedSpeed, in: 0.25...2.0, step: 0.25)
                                .tint(AppColors.Home.darkTeal)
                                .padding(.horizontal, 16)

                            HStack {
                                Text("0.25x")
                                Spacer()
                                Text("1.0x")
                                Spacer()
                                Text("2.0x")
                            }
                            .font(.urbanist(size: 11, weight: .regular))
                            .foregroundColor(AppColors.textSecondary.opacity(0.6))
                            .padding(.horizontal, 16)
                        }

                        // Animation picker
                        VStack(alignment: .leading, spacing: 8) {
                            Text("themes.selectAnimation".localized)
                                .font(.urbanist(size: 13, weight: .semibold))
                                .foregroundColor(AppColors.textSecondary)
                                .padding(.horizontal, 16)

                            LazyVGrid(columns: columns, spacing: 10) {
                                ForEach(AppTheme.allAnimations, id: \.self) { name in
                                    AnimationTile(name: name, isSelected: selectedAnimation == name) {
                                        selectedAnimation = name
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                    .padding(.vertical, 16)
                }
                .safeAreaInset(edge: .bottom) {
                    PrimaryButton(buttonText: "themes.confirm".localized, onPress: applyTheme, disabled: !hasChanges)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(AppColors.appBackground)
                }
            }
        }
        .navigationTitle("themes.title".localized)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { AppState.shared.isTabBarHidden = true }
        .onDisappear { AppState.shared.isTabBarHidden = false }
    }

    @ViewBuilder
    private var previewContent: some View {
        if selectedAnimation == AppTheme.noAnimation {
            Color.clear
        } else {
            switch selectedPosition {
            case .fullScreen:
                LottieView(animationName: selectedAnimation, speed: selectedSpeed, contentMode: .scaleAspectFill)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipped()
            case .top:
                VStack(spacing: 0) {
                    LottieView(animationName: selectedAnimation, speed: selectedSpeed, contentMode: .scaleAspectFill)
                        .frame(maxWidth: .infinity)
                        .frame(maxHeight: 150)
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            case .center:
                LottieView(animationName: selectedAnimation, speed: selectedSpeed, contentMode: .scaleAspectFill)
                    .frame(maxWidth: .infinity)
                    .frame(maxHeight: .infinity)
            case .bottom:
                VStack(spacing: 0) {
                    Spacer(minLength: 0)
                    LottieView(animationName: selectedAnimation, speed: selectedSpeed, contentMode: .scaleAspectFill)
                        .frame(maxWidth: .infinity)
                        .frame(maxHeight: 150)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            }
        }
    }

    private func applyTheme() {
        theme.animationName = selectedAnimation
        theme.position = selectedPosition
        theme.speed = selectedSpeed
        dismiss()
    }
}

private struct AnimationTile: View {
    let name: String
    let isSelected: Bool
    let onTap: () -> Void

    private var isNone: Bool { name == AppTheme.noAnimation }

    var body: some View {
        Button(action: onTap) {
            ZStack {
                AppColors.appBackground

                if isNone {
                    Image(systemName: "slash.circle")
                        .font(.system(size: 28, weight: .light))
                        .foregroundColor(AppColors.textSecondary.opacity(0.5))
                } else {
                    LottieView(animationName: name, speed: 0.3, contentMode: .scaleAspectFill)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .clipped()
                }

                if isSelected {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(AppColors.Home.darkTeal, lineWidth: 2)

                    VStack {
                        HStack {
                            Spacer()
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 16))
                                .foregroundColor(AppColors.Home.darkTeal)
                                .padding(6)
                        }
                        Spacer()
                    }
                } else {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.black.opacity(0.08), lineWidth: 1)
                }

                VStack {
                    Spacer()
                    Text(isNone ? "themes.none".localized : name)
                        .font(.urbanist(size: 11, weight: .semibold))
                        .foregroundColor(isNone ? AppColors.textSecondary : .white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(isNone ? Color.clear : Color.black.opacity(0.45))
                        .cornerRadius(6)
                        .padding(.bottom, 6)
                }
            }
            .frame(height: 90)
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}
