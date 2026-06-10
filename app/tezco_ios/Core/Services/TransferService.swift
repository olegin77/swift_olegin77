import Foundation

final class TransferService {
    static let shared = TransferService()
    private let apiClient = APIClient.shared
    
    private init() {}
    
    func createTransfer(_ request: CreateTransferRequest) async throws -> APIResponse<CreateTransferResponse> {
        try await apiClient.request(
            endpoint: .transfers,
            method: .post,
            body: request
        )
    }
    
    func confirmTransferPin(
        id: String,
        code: String,
        cardNumber: String,
        cardType: String,
        expirationDate: String
    ) async throws -> APIResponse<ConfirmTransferPinResponse> {
        let request = ConfirmTransferPinRequest(
            id: id,
            code: code,
            cardNumber: cardNumber,
            cardType: cardType,
            expirationDate: expirationDate
        )
        
        return try await apiClient.request(
            endpoint: .transferPin(id),
            method: .post,
            body: request
        )
    }
    
    func getTransfers() async throws -> PaginatedAPIResponse<TransferHistoryItem> {
        try await apiClient.requestPaginated(endpoint: .transfers, method: .get)
    }
    
    func getTransfer(id: String) async throws -> APIResponse<TransferItem> {
        try await apiClient.request(
            endpoint: .transfer(id),
            method: .get
        )
    }
}

