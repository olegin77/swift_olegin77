import Foundation
import Combine

/// App-wide state management
/// Replaces Redux store from React Native
class AppState: ObservableObject {
    static let shared = AppState()
    
    // MARK: - Published Properties
    
    @Published var isAuthenticated: Bool = false
    @Published var currentLanguage: SupportedLanguage = .ru
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    // User data
    @Published var accountId: String?
    @Published var accountStatus: String?
    @Published var kycProvided: Bool = false
    @Published var userProfile: UserProfile?
    @Published var accountBalance: AccountBalance?
    @Published var isAccountActivated: Bool = false
    @Published var isTabBarHidden: Bool = false
    @Published var selectedTab: Int = 0

    private let storage = StorageService.shared
    private var activationPollingTask: Task<Void, Never>?

    private init() {
        loadInitialState()
    }
    
    private func loadInitialState() {
        // Load authentication state
        isAuthenticated = storage.authToken != nil && (storage.pinCodeSet || storage.registrationCompleted) && !storage.kycInProgress

        // Load account info
        accountId = storage.accountId
        accountStatus = storage.accountStatus
        kycProvided = storage.kycProvided
        userProfile = storage.userProfile
        let status = storage.accountStatus?.lowercased() ?? ""
        isAccountActivated = status == "enabled" || status == "disabled"

        // Load language
        let lang = storage.appLanguage
        currentLanguage = SupportedLanguage(rawValue: lang) ?? .ru
    }
    
    func setLanguage(_ language: SupportedLanguage) {
        currentLanguage = language
        storage.appLanguage = language.rawValue
    }
    
    func logout() {
        stopActivationPolling()
        storage.clearAuthData()
        CacheService.shared.clearAllAppDataCache()
isAuthenticated = false
        accountId = nil
        accountStatus = nil
        kycProvided = false
        userProfile = nil
        accountBalance = nil
        isAccountActivated = false
    }

    // MARK: - Activation Polling

    func startActivationPollingIfNeeded() {
        let status = accountStatus?.lowercased() ?? storage.accountStatus?.lowercased() ?? ""
        if status == "enabled" || status == "disabled" {
            isAccountActivated = true
            return
        }
        isAccountActivated = false
        activationPollingTask?.cancel()
        activationPollingTask = Task { [weak self] in
            await self?.pollActivationStatus()
        }
    }

    func stopActivationPolling() {
        activationPollingTask?.cancel()
        activationPollingTask = nil
    }

    private func pollActivationStatus() async {
        while !Task.isCancelled {
            do {
                var id = accountId ?? storage.accountId
                if id == nil && (kycProvided || storage.kycProvided) {
                    let resp = try await AccountService.shared.getAccounts()
                    if let first = resp.data?.first {
                        let fetchedId = first.id
                        let profileFromAccount = first.toUserProfile()
                        await MainActor.run {
                            self.accountId = fetchedId
                            StorageService.shared.accountId = fetchedId
                            if self.userProfile == nil, let p = profileFromAccount {
                                self.userProfile = p
                                StorageService.shared.userProfile = p
                            }
                        }
                        id = fetchedId
                        if first.isActivated {
                            await MainActor.run {
                                self.accountStatus = first.status
                                self.isAccountActivated = true
                                if first.status.lowercased() == "enabled" {
                                    self.kycProvided = true
                                    StorageService.shared.kycProvided = true
                                }
                                StorageService.shared.accountStatus = first.status
                                StorageService.shared.kycPhotosSubmitted = false
                            }
                            activationPollingTask?.cancel()
                            return
                        }
                    }
                }
                guard let accountId = id else {
                    try? await Task.sleep(nanoseconds: 5_000_000_000)
                    continue
                }
                let resp = try await AccountService.shared.getAccountStatus(accountId: accountId)
                if let data = resp.data, data.isActivated {
                    await MainActor.run {
                        self.accountStatus = data.status
                        self.isAccountActivated = true
                        if data.status.lowercased() == "enabled" {
                            self.kycProvided = true
                            StorageService.shared.kycProvided = true
                        }
                        StorageService.shared.accountStatus = data.status
                        StorageService.shared.kycPhotosSubmitted = false
                    }
                    activationPollingTask?.cancel()
                    return
                }
            } catch {}
            try? await Task.sleep(nanoseconds: 5_000_000_000)
        }
    }
}

enum SupportedLanguage: String, CaseIterable {
    case ru = "ru"
    case en = "en"
    case uz = "uz"
    
    var displayName: String {
        switch self {
        case .ru: return "Русский"
        case .en: return "English"
        case .uz: return "O'zbek"
        }
    }
}
