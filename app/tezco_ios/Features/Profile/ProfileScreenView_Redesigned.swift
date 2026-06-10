//
//  ProfileScreenView.swift
//  tezco_ios
//
//  Clean MVVM: Redesigned Profile screen with modern components
//

import SwiftUI

struct ProfileView_Redesigned: View {
    @StateObject private var viewModel = ProfileViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            AppColors.appBackground
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 0) {
                    // Header
                    ModernHeader(
                        title: "Profile",
                        showBackButton: false,
                        onBack: {}
                    )
                    
                    VStack(spacing: 16) {
                        // Profile Header Card
                        ProfileHeaderCard(
                            profile: viewModel.userProfile,
                            phoneNumber: viewModel.phoneNumber,
                            kycVerified: viewModel.kycProvided,
                            isLoading: viewModel.isLoading,
                            onEditProfile: { /* Navigate to edit profile */ }
                        )

                        // Account Settings
                        VStack(spacing: 12) {
                            Text("profile.account".localized)
                                .font(.urbanist(size: 14, weight: .bold))
                                .foregroundColor(AppColors.textPrimary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 16)
                            
                            ModernListItem(
                                icon: "lock.fill",
                                title: "profile.security".localized,
                                subtitle: "profile.securitySubtitle".localized,
                                trailing: nil,
                                action: { viewModel.showSecuritySettings = true }
                            )
                            .padding(.horizontal, 16)
                            
                            ModernListItem(
                                icon: "person.circle.fill",
                                title: "profile.switchAccount".localized,
                                subtitle: "profile.switchAccountSubtitle".localized,
                                trailing: nil,
                                action: { /* Handle switch account */ }
                            )
                            .padding(.horizontal, 16)
                        }

                        // App Settings
                        VStack(spacing: 12) {
                            Text("profile.settings".localized)
                                .font(.urbanist(size: 14, weight: .bold))
                                .foregroundColor(AppColors.textPrimary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 16)
                            
                            ModernToggleItem(
                                icon: "bell.fill",
                                title: "profile.notifications".localized,
                                subtitle: "profile.notificationsSubtitle".localized,
                                isOn: $viewModel.notificationsEnabled
                            )
                            .padding(.horizontal, 16)
                            
                            ModernListItem(
                                icon: "globe",
                                title: "profile.language".localized,
                                subtitle: "profile.languageSubtitle".localized,
                                trailing: viewModel.currentLanguageDisplayName,
                                action: { viewModel.showLanguageSheet = true }
                            )
                            .padding(.horizontal, 16)
                        }

                        // Support Section
                        VStack(spacing: 12) {
                            Text("profile.support".localized)
                                .font(.urbanist(size: 14, weight: .bold))
                                .foregroundColor(AppColors.textPrimary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 16)
                            
                            ModernListItem(
                                icon: "questionmark.circle.fill",
                                title: "profile.faq".localized,
                                subtitle: "profile.faqSubtitle".localized,
                                trailing: nil,
                                action: {}
                            )
                            .padding(.horizontal, 16)
                            
                            ModernListItem(
                                icon: "shield.fill",
                                title: "profile.privacy".localized,
                                subtitle: "profile.privacySubtitle".localized,
                                trailing: nil,
                                action: {}
                            )
                            .padding(.horizontal, 16)
                        }

                        // Logout Button
                        Button(action: { viewModel.showLogoutAlert = true }) {
                            HStack(spacing: 12) {
                                Image(systemName: "arrow.left.circle.fill")
                                    .font(.system(size: 18, weight: .semibold))
                                Text("profile.logout".localized)
                                    .font(.urbanist(size: 16, weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(AppColors.Profile.logout)
                            .cornerRadius(14)
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 12)
                    }
                    .padding(.horizontal, 0)
                    .padding(.top, 16)
                    .padding(.bottom, 100)
                }
                .scrollIndicators(.hidden)
            }
        }
        .onAppear { viewModel.onAppear() }
        .alert("error".localized, isPresented: Binding(get: { viewModel.hasError }, set: { if !$0 { viewModel.clearError() } })) {
            Button("ok".localized, role: .cancel) { viewModel.clearError() }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .alert("profile.logout".localized, isPresented: $viewModel.showLogoutAlert) {
            Button("cancel".localized, role: .cancel) { }
            Button("profile.logout".localized, role: .destructive) {
                viewModel.handleLogout()
            }
        } message: {
            Text("profile.logoutConfirm".localized)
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
        .navigationDestination(isPresented: $viewModel.showSecuritySettings) {
            SecuritySettingsScreenView()
        }
    }
}

// MARK: - Profile Header Card

struct ProfileHeaderCard: View {
    let profile: UserProfile?
    let phoneNumber: String?
    let kycVerified: Bool
    let isLoading: Bool
    let onEditProfile: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            // Profile Header
            HStack(spacing: 16) {
                Button(action: onEditProfile) {
                    Circle()
                        .fill(AppColors.Home.darkTeal.opacity(0.1))
                        .frame(width: 64, height: 64)
                        .overlay(
                            Text("AB")
                                .font(.urbanist(size: 24, weight: .bold))
                                .foregroundColor(AppColors.Home.darkTeal)
                        )
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    if isLoading && profile == nil {
                        ProfileSkeleton_Redesigned()
                    } else if let profile = profile {
                        Text(fullName(from: profile))
                            .font(.urbanist(size: 18, weight: .bold))
                            .foregroundColor(AppColors.textPrimary)
                        
                        if let phone = phoneNumber {
                            Text(phone)
                                .font(.urbanist(size: 14, weight: .regular))
                                .foregroundColor(AppColors.textSecondary)
                        }
                    }
                }
                
                Spacer()
                
                Button(action: onEditProfile) {
                    Image(systemName: "pencil.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(AppColors.Home.darkTeal)
                }
            }
            .padding(16)
            
            // KYC Status
            HStack(spacing: 12) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(kycVerified ? .green : .gray)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("profile.kycVerification".localized)
                        .font(.urbanist(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text(kycVerified ? "profile.kycVerified".localized : "profile.kycNotVerified".localized)
                        .font(.urbanist(size: 12, weight: .regular))
                        .foregroundColor(.white.opacity(0.8))
                }
                
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(AppColors.Home.darkTeal)
            .cornerRadius(12)
            .padding(.horizontal, 16)
        }
        .background(Color.white)
        .cornerRadius(16)
        .padding(.horizontal, 16)
    }
    
    private func fullName(from profile: UserProfile) -> String {
        let parts = [
            profile.firstName ?? "",
            profile.middleName ?? "",
            profile.lastName ?? ""
        ].filter { !$0.isEmpty }
        return parts.joined(separator: " ")
    }
}

// MARK: - Profile Skeleton

struct ProfileSkeleton_Redesigned: View {
    @State private var opacity: Double = 0.3
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Rectangle()
                .fill(AppColors.lightSkeleton)
                .frame(width: 150, height: 20)
                .cornerRadius(4)
                .opacity(opacity)
            
            Rectangle()
                .fill(AppColors.lightSkeleton)
                .frame(width: 120, height: 16)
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
