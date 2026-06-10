import Foundation

final class WithdrawalService {
    static let shared = WithdrawalService()
    private let apiClient = APIClient.shared
    
    private init() {}
    
    func createWithdrawal(_ request: CreateWithdrawalRequest) async throws -> APIResponse<CreateWithdrawalResponse> {
        try await apiClient.request(
            endpoint: .withdrawals,
            method: .post,
            body: request
        )
    }
    
    func getWithdrawals() async throws -> PaginatedAPIResponse<WithdrawalItem> {
        try await apiClient.requestPaginated(endpoint: .withdrawals, method: .get)
    }
    
    func getWithdrawal(id: String) async throws -> APIResponse<WithdrawalItem> {
        try await apiClient.request(
            endpoint: .withdrawal(id),
            method: .get
        )
    }
}

