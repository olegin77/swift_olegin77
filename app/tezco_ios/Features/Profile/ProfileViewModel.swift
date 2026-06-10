//
//  ProfileViewModel.swift
//  tezco_ios
//
//  Clean MVVM: ViewModel for Profile screen.
//

import Foundation
import Combine

@MainActor
final class ProfileViewModel: BaseViewModel {

    @Published var userProfile: UserProfile?
    @Published var showLogoutAlert = false
    @Published var notificationsEnabled = true
    @Published var showLanguageSheet = false
    @Published var showAppModeSheet = false
    @Published var showSecuritySettings = false
    @Published var showThemes = false
    @Published var showUserInfo = false

    private var cancellables = Set<AnyCancellable>()

    var phoneNumber: String? {
        StorageService.shared.get(StorageKeys.userPhoneNumber)
    }

    var kycProvided: Bool {
        AppState.shared.kycProvided
    }

    var currentLanguageDisplayName: String {
        AppState.shared.currentLanguage.displayName
    }

    override init() {
        super.init()
        AppState.shared.$isAccountActivated
            .filter { $0 }
            .dropFirst()
            .sink { [weak self] _ in self?.loadUserProfile() }
            .store(in: &cancellables)
    }

    override func onAppear() {
        loadUserProfile()
        loadAccountStatus()
    }

    func loadUserProfile() {
        isLoading = true
        errorMessage = nil
        Task {
            do {
                let response = try await UserService.shared.getUserProfile()
                userProfile = response.data
                AppState.shared.userProfile = response.data
                StorageService.shared.userProfile = response.data
            } catch {
                if let cached = AppState.shared.userProfile {
                    userProfile = cached
                } else {
                    errorMessage = error.localizedDescription
                }
            }
            isLoading = false
        }
    }

    /// PUT /accounts/{id} – called every time profile appears to get current account status (e.g. enabled).
    private func loadAccountStatus() {
        guard let accountId = StorageService.shared.accountId else { return }
        Task {
            do {
                let response = try await AccountService.shared.getAccountStatus(accountId: accountId)
                if let data = response.data, data.success {
                    let status = data.status
                    AppState.shared.accountStatus = status
                    StorageService.shared.accountStatus = status
                    if status == "enabled" {
                        AppState.shared.kycProvided = true
                        StorageService.shared.kycProvided = true
                    }
                }
            } catch {
                // Non-fatal: account status check failed; keep existing kycProvided
            }
        }
    }

    func handleLogout() {
        AppState.shared.logout()
    }

    func setLanguage(_ language: SupportedLanguage) {
        AppState.shared.setLanguage(language)
    }
}
