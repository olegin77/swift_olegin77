import Foundation

/// Account Service - handles account-related API calls with caching
class AccountService {
    static let shared = AccountService()
    private let apiClient = APIClient.shared
    private let cache = CacheService.shared

    private init() {}

    func createAccount(role: String, phone: String, kyc: KycData) async throws -> APIResponse<CreateAccountResponse> {
        let request = CreateAccountRequest(role: role, phone: phone, kyc: kyc)
        return try await apiClient.request(
            endpoint: .accounts,
            method: .post,
            body: request
        )
    }

    /// Returns account balance from cache if valid, otherwise fetches from API and caches.
    /// Does not call the balance API when account is not active (status != "enabled").
    func getAccountBalance(accountId: String) async throws -> APIResponse<AccountBalance> {
        var status = StorageService.shared.accountStatus
        if status == nil {
            let statusResponse = try? await getAccountStatus(accountId: accountId)
            if let data = statusResponse?.data, data.success {
                status = data.status
                StorageService.shared.accountStatus = status
                AppState.shared.accountStatus = status
                if status == "enabled" {
                    AppState.shared.kycProvided = true
                    StorageService.shared.kycProvided = true
                }
            }
        }
        guard status == "enabled" else {
            let key = CacheKeys.accountBalance(accountId: accountId)
            if let cached = cache.get(key, as: APIResponse<AccountBalance>.self) {
                return cached
            }
            return APIResponse<AccountBalance>(statusCode: 200, message: nil, data: nil, success: false)
        }
        let key = CacheKeys.accountBalance(accountId: accountId)
        if let cached = cache.get(key, as: APIResponse<AccountBalance>.self) {
            return cached
        }
        let response: APIResponse<AccountBalance> = try await apiClient.request(
            endpoint: .accountBalance(accountId),
            method: .get
        )
        if response.data != nil {
            cache.set(response, forKey: key, ttl: CacheService.accountBalanceTTL)
        }
        return response
    }

    /// GET /accounts – returns list of user's accounts.
    func getAccounts() async throws -> APIResponse<[AccountListItem]> {
        return try await apiClient.request(endpoint: .accounts, method: .get)
    }

    /// PUT /accounts/{id} – fetches current account status (e.g. enabled). Call on profile appear; not cached.
    func getAccountStatus(accountId: String) async throws -> APIResponse<AccountStatusData> {
        return try await apiClient.request(
            endpoint: .account(accountId),
            method: .put
        )
    }

    func getPropertySettings() async throws -> APIResponse<[PropertySetting]> {
        return try await apiClient.request(
            endpoint: .propertySettings,
            method: .get
        )
    }

    /// Call when balance cache for an account should be dropped (e.g. after transfer).
    func invalidateBalanceCache(accountId: String) {
        cache.remove(CacheKeys.accountBalance(accountId: accountId))
    }
}
