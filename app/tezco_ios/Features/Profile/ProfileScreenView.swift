//
//  ProfileScreenView.swift
//  tezco_ios

import SwiftUI

struct ProfileView: View {
    @StateObject private var viewModel = ProfileViewModel()
    @ObservedObject private var localization = Localization.shared
    @ObservedObject private var appTheme = AppTheme.shared
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.tabIsActive) private var tabIsActive
    @State private var isScrolling = false

    private let teal = Color(hex: "#025D60")
    private let heroContentHeight: CGFloat = 266

    private var contentBg: Color {
        colorScheme == .dark ? Color(hex: "#0E0E0E") : Color(hex: "#EFF2F5")
    }
    private var iconContainerBg: Color {
        colorScheme == .dark ? Color(hex: "#2C2C2E") : Color(hex: "#E6E9EB")
    }
    private var iconColor: Color {
        colorScheme == .dark ? .white : Color(hex: "#0E0E0E")
    }
    private var primaryText: Color {
        colorScheme == .dark ? .white : Color(hex: "#0E0E0E")
    }
    private var secondaryText: Color {
        colorScheme == .dark ? Color.white.opacity(0.6) : Color(hex: "#6B7280")
    }
    private var dividerColor: Color {
        colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.06)
    }
    private let chevronColor = Color(hex: "#B8BABC")

    var body: some View {
        GeometryReader { geo in
            ZStack {
                contentBg.ignoresSafeArea()
                AppThemeBackground()
                    .environment(\.tabIsActive, tabIsActive && !isScrolling)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    Spacer()
                    contentBg
                        .frame(height: geo.size.height - heroContentHeight + geo.safeAreaInsets.bottom)
                        .clipShape(RoundedCorner(radius: 24, corners: [.topLeft, .topRight]))
                }
                .ignoresSafeArea(edges: .bottom)

                ScrollView {
                    VStack(spacing: 0) {
                        heroSection
                        menuContent
                    }
                    .frame(minHeight: geo.size.height + geo.safeAreaInsets.bottom, alignment: .top)
                }
                .ignoresSafeArea(edges: .bottom)
                .scrollIndicators(.hidden)
                .scrollContentBackground(.hidden)
                .background(Color.clear)
                .onScrollPhaseChange { _, newPhase in isScrolling = newPhase.isScrolling }
            }
        }
        .navigationTitle("profileScreen.title".localized)
        .navigationBarTitleDisplayMode(.large)
        .onAppear { viewModel.onAppear() }
        .alert("error".localized, isPresented: Binding(
            get: { viewModel.hasError },
            set: { if !$0 { viewModel.clearError() } }
        )) {
            Button("ok".localized, role: .cancel) { viewModel.clearError() }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .alert("profileScreen.logout".localized, isPresented: $viewModel.showLogoutAlert) {
            Button("cancel".localized, role: .cancel) {}
            Button("profileScreen.logoutShort".localized, role: .destructive) {
                viewModel.handleLogout()
            }
        } message: {
            Text("profileScreen.logoutConfirm".localized)
        }
        .sheet(isPresented: $viewModel.showLanguageSheet) {
            LanguageSelectionSheet(
                currentLanguage: AppState.shared.currentLanguage,
                onSelect: { language in
                    viewModel.setLanguage(language)
                    viewModel.showLanguageSheet = false
                }
            )
        }
        .sheet(isPresented: $viewModel.showAppModeSheet) {
            AppModeSelectionSheet(
                current: appTheme.colorSchemeMode,
                onSelect: { mode in
                    appTheme.colorSchemeMode = mode
                    viewModel.showAppModeSheet = false
                }
            )
        }
        .navigationDestination(isPresented: $viewModel.showUserInfo) {
            UserInfoScreenView(
                profile: viewModel.userProfile,
                phoneNumber: viewModel.phoneNumber
            )
        }
        .navigationDestination(isPresented: $viewModel.showSecuritySettings) {
            SecuritySettingsScreenView()
        }
        .navigationDestination(isPresented: $viewModel.showThemes) {
            ThemesView()
        }
    }

    // MARK: - Hero

    private var heroSection: some View {
        VStack(spacing: 16) {
            profileGlassCard
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 24)
        }
    }

    // MARK: - Profile Glass Card

    private var profileGlassCard: some View {
        VStack(spacing: 16) {
            // Avatar
            ZStack(alignment: .bottomTrailing) {
                Circle()
                    .fill(Color(hex: "#EBEBEB"))
                    .frame(width: 80, height: 80)
                    .overlay(avatarContent)
                    .overlay(Circle().stroke(Color(hex: "#F4F4F7"), lineWidth: 2))

                Button(action: { viewModel.showUserInfo = true }) {
                    Image(systemName: "pencil")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 30, height: 30)
                        .background(teal)
                        .clipShape(Circle())
                }
                .offset(x: 4, y: 4)
            }

            // Name + phone
            VStack(spacing: 0) {
                if viewModel.isLoading && viewModel.userProfile == nil {
                    heroSkeleton
                } else {
                    Text(fullName)
                        .font(.urbanist(size: 16, weight: .semibold))
                        .foregroundColor(primaryText)
                        .lineLimit(1)

                    if let phone = viewModel.phoneNumber {
                        Text(phone)
                            .font(.urbanist(size: 14, weight: .regular))
                            .foregroundColor(secondaryText)
                            .padding(.top, 2)
                    }
                }
            }

            // KYC badge
            HStack(spacing: 8) {
                Text("KYC")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(teal)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color(hex: "#EFF2F5"))
                    .clipShape(Capsule())

                Text(viewModel.kycProvided
                    ? "profileScreen.verificationStatus".localized
                    : "profileScreen.notVerified".localized)
                    .font(.urbanist(size: 14, weight: .regular))
                    .foregroundColor(primaryText)
            }
            .padding(.leading, 4)
            .padding(.trailing, 10)
            .padding(.vertical, 4)
            .background(.thinMaterial, in: Capsule())
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .glassSurface(.surfaceClear, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    @ViewBuilder
    private var avatarContent: some View {
        if let profile = viewModel.userProfile,
           let first = (profile.firstName ?? "").first {
            Text(String(first).uppercased())
                .font(.system(size: 28, weight: .semibold))
                .foregroundColor(teal)
        } else {
            Image(systemName: "person.fill")
                .font(.system(size: 28))
                .foregroundColor(teal)
        }
    }

    private var heroSkeleton: some View {
        VStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.white.opacity(0.2))
                .frame(width: 120, height: 14)
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.white.opacity(0.15))
                .frame(width: 90, height: 12)
        }
    }

    private var fullName: String {
        guard let p = viewModel.userProfile else { return "" }
        let parts = [p.firstName ?? "", p.middleName ?? "", p.lastName ?? ""].filter { !$0.isEmpty }
        return parts.isEmpty ? "" : parts.joined(separator: " ")
    }

    // MARK: - Menu Content

    private var menuContent: some View {
        VStack(spacing: 0) {
            // Section 1: Account
            sectionHeader("profileScreen.accountSection".localized)
                .padding(.top, 24)

            menuRow(sfSymbol: "person", title: "personal_data".localized) {
                viewModel.showUserInfo = true
            }
            rowDivider
            menuRow(sfSymbol: "lock", title: "profileScreen.securityLogin".localized) {
                viewModel.showSecuritySettings = true
            }

            // Section 2: Settings
            sectionHeader("profileScreen.appSettings".localized)
                .padding(.top, 16)

            menuRow(
                sfSymbol: "globe",
                title: "profileScreen.language".localized,
                trailingText: viewModel.currentLanguageDisplayName
            ) { viewModel.showLanguageSheet = true }
            rowDivider
            notificationToggleRow
            rowDivider
            menuRow(
                sfSymbol: "circle.lefthalf.filled",
                title: "appearance.title".localized,
                trailingText: appTheme.colorSchemeMode.label
            ) { viewModel.showAppModeSheet = true }
            rowDivider
            menuRow(sfSymbol: "questionmark.bubble", title: "profileScreen.faq".localized) {}

            // Section 3: Support
            sectionHeader("profileScreen.supportSection".localized)
                .padding(.top, 16)

            textRow(title: "profileScreen.privacy".localized) {}
            rowDivider
            textRow(title: "themes.title".localized) { viewModel.showThemes = true }
            rowDivider
            textRow(title: "profileScreen.switchAccount".localized) {}

            // Logout button
            Button(action: { viewModel.showLogoutAlert = true }) {
                Text("profileScreen.logout".localized)
                    .font(.urbanist(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(teal)
                    .clipShape(Capsule())
            }
            .padding(.horizontal, 16)
            .padding(.top, 24)
            .padding(.bottom, 120)

        }
        .frame(maxWidth: .infinity, alignment: .top)
        .background(contentBg)
        .clipShape(RoundedCorner(radius: 24, corners: [.topLeft, .topRight]))
    }

    // MARK: - Row Builders

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.urbanist(size: 16, weight: .semibold))
            .foregroundColor(primaryText)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.bottom, 4)
    }

    private var rowDivider: some View {
        dividerColor
            .frame(height: 0.5)
            .padding(.leading, 72)
    }

    private func menuRow(
        sfSymbol: String,
        title: String,
        trailingText: String? = nil,
        onPress: @escaping () -> Void
    ) -> some View {
        Button(action: onPress) {
            HStack(spacing: 12) {
                Image(systemName: sfSymbol)
                    .font(.system(size: 20))
                    .foregroundColor(iconColor)
                    .frame(width: 44, height: 44)
                    .background(iconContainerBg)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                Text(title)
                    .font(.urbanist(size: 16, weight: .regular))
                    .foregroundColor(primaryText)

                Spacer()

                if let trailingText {
                    Text(trailingText)
                        .font(.urbanist(size: 14, weight: .regular))
                        .foregroundColor(secondaryText)
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(chevronColor)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var notificationToggleRow: some View {
        HStack(spacing: 12) {
            Image(systemName: "bell")
                .font(.system(size: 20))
                .foregroundColor(iconColor)
                .frame(width: 44, height: 44)
                .background(iconContainerBg)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            Text("profileScreen.notifications".localized)
                .font(.urbanist(size: 16, weight: .regular))
                .foregroundColor(primaryText)

            Spacer()

            Toggle("", isOn: $viewModel.notificationsEnabled)
                .tint(teal)
                .labelsHidden()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    private func textRow(title: String, onPress: @escaping () -> Void) -> some View {
        Button(action: onPress) {
            HStack {
                Text(title)
                    .font(.urbanist(size: 16, weight: .regular))
                    .foregroundColor(primaryText)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(chevronColor)
            }
            .padding(.horizontal, 16)
            .frame(minHeight: 54)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Profile Section (used by UserInfoScreenView, SecuritySettingsScreenView, etc.)

struct ProfileSection<Content: View>: View {
    let title: String
    let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.urbanist(size: 13, weight: .semibold))
                .foregroundColor(AppColors.textSecondary)
                .padding(.horizontal, 16)
                .padding(.bottom, 12)

            VStack(spacing: 0) {
                content
            }
        }
        .padding(.vertical, 8)
        .glassCard(.surface)
        .padding(.horizontal, 16)
    }
}

// MARK: - Profile Menu Item (used by security, user info, active devices screens)

struct ProfileMenuItem: View {
    let title: String
    let icon: String?
    var systemImage: String? = nil
    var rightText: String? = nil
    let onPress: () -> Void

    var body: some View {
        Button(action: onPress) {
            HStack(spacing: 12) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 18))
                        .foregroundColor(AppColors.textSecondary)
                        .frame(width: 22, height: 22)
                } else if let icon, !icon.isEmpty {
                    Image(icon)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .foregroundColor(AppColors.textSecondary)
                        .frame(width: 22, height: 22)
                } else {
                    Image(systemName: "doc.text")
                        .font(.system(size: 18))
                        .foregroundColor(AppColors.textSecondary)
                }
                Text(title)
                    .font(.urbanist(size: 15, weight: .regular))
                    .foregroundColor(AppColors.textPrimary)
                Spacer()
                if let rightText {
                    Text(rightText)
                        .font(.urbanist(size: 13, weight: .regular))
                        .foregroundColor(AppColors.textSecondary)
                }
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(AppColors.textSecondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Profile Menu Switch (used by security settings screen)

struct ProfileMenuSwitch: View {
    let title: String
    let icon: String?
    var systemImage: String? = nil
    @Binding var value: Bool

    var body: some View {
        HStack(spacing: 12) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(AppColors.textSecondary)
                    .frame(width: 22, height: 22)
            } else if let icon {
                Image(icon)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .foregroundColor(AppColors.textSecondary)
                    .frame(width: 22, height: 22)
            }
            Text(title)
                .font(.urbanist(size: 15, weight: .regular))
                .foregroundColor(AppColors.textPrimary)
            Spacer()
            Toggle("", isOn: $value)
                .toggleStyle(SwitchToggleStyle(tint: AppColors.Home.darkTeal))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

// MARK: - Language Selection Sheet

struct LanguageSelectionSheet: View {
    let currentLanguage: SupportedLanguage
    let onSelect: (SupportedLanguage) -> Void
    @ObservedObject private var localization = Localization.shared

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text("profileScreen.selectLanguage".localized)
                    .font(.urbanist(size: 18, weight: .bold))
                    .foregroundColor(AppColors.textPrimary)
                    .padding(.top, 20)

                VStack(spacing: 8) {
                    ForEach(SupportedLanguage.allCases, id: \.self) { language in
                        Button(action: { onSelect(language) }) {
                            HStack {
                                Text(language.displayName)
                                    .font(.urbanist(size: 16, weight: .regular))
                                    .foregroundColor(AppColors.textPrimary)
                                Spacer()
                                if currentLanguage == language {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(AppColors.Home.darkTeal)
                                }
                            }
                            .contentShape(Rectangle())
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .glassSurface(.surface, in: RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)

                Spacer()
            }
            .background(AppColors.appBackground)
        }
        .presentationDetents([.medium])
    }
}

// MARK: - App Mode Selection Sheet

struct AppModeSelectionSheet: View {
    let current: AppColorSchemeMode
    let onSelect: (AppColorSchemeMode) -> Void
    @ObservedObject private var localization = Localization.shared

    private func modeIcon(_ mode: AppColorSchemeMode) -> String {
        switch mode {
        case .system: return "circle.lefthalf.filled"
        case .light:  return "sun.max.fill"
        case .dark:   return "moon.fill"
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text("appearance.title".localized)
                    .font(.urbanist(size: 18, weight: .bold))
                    .foregroundColor(AppColors.textPrimary)
                    .padding(.top, 20)

                VStack(spacing: 8) {
                    ForEach(AppColorSchemeMode.allCases, id: \.self) { mode in
                        Button(action: { onSelect(mode) }) {
                            HStack(spacing: 12) {
                                Image(systemName: modeIcon(mode))
                                    .font(.system(size: 18))
                                    .foregroundColor(current == mode ? AppColors.Home.darkTeal : AppColors.textSecondary)
                                    .frame(width: 24)
                                Text(mode.label)
                                    .font(.urbanist(size: 16, weight: .regular))
                                    .foregroundColor(AppColors.textPrimary)
                                Spacer()
                                if current == mode {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(AppColors.Home.darkTeal)
                                }
                            }
                            .contentShape(Rectangle())
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .glassSurface(.surface, in: RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)

                Spacer()
            }
            .background(AppColors.appBackground)
        }
        .presentationDetents([.fraction(0.4)])
    }
}

// MARK: - Switch Toggle Style

struct SwitchToggleStyle: ToggleStyle {
    var tint: Color
    func makeBody(configuration: Configuration) -> some View {
        Toggle(isOn: configuration.$isOn, label: { configuration.label })
            .tint(tint)
    }
}
