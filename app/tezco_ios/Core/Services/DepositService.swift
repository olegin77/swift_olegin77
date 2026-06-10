import Foundation

/// Deposit Service - handles deposit and payment API calls
class DepositService {
    static let shared = DepositService()
    private let apiClient = APIClient.shared
    
    private init() {}
    
    func createDeposit(
        amount: String,
        cardNumber: String,
        cardType: String,
        expirationDate: String
    ) async throws -> APIResponse<CreateDepositResponse> {
        let request = CreateDepositRequest(
            amount: amount,
            paymentMethod: "cards",
            cardNumber: cardNumber,
            cardType: cardType,
            expirationDate: expirationDate
        )
        return try await apiClient.request(
            endpoint: .deposits,
            method: .post,
            body: request
        )
    }
    
    func createTronDeposit(amount: String) async throws -> APIResponse<CreateTronDepositResponse> {
        let request = CreateTronDepositRequest(amount: amount, paymentMethod: "tron")
        return try await apiClient.request(
            endpoint: .deposits,
            method: .post,
            body: request
        )
    }
    
    func confirmDepositPin(
        id: String,
        code: String,
        cardNumber: String,
        cardType: String,
        expirationDate: String
    ) async throws -> APIResponse<CreateDepositResponse> {
        let request = ConfirmDepositPinRequest(
            id: id,
            code: code,
            cardNumber: cardNumber,
            cardType: cardType,
            expirationDate: expirationDate
        )
        return try await apiClient.request(
            endpoint: .depositPin(id),
            method: .post,
            body: request
        )
    }
    
    func getDeposits() async throws -> PaginatedAPIResponse<DepositItem> {
        try await apiClient.requestPaginated(endpoint: .deposits, method: .get)
    }
    
    func getDeposit(id: String) async throws -> APIResponse<DepositItem> {
        return try await apiClient.request(
            endpoint: .deposit(id),
            method: .get
        )
    }
}
