import Foundation

final class PaymentService {
    static let shared = PaymentService()
    private let apiClient = APIClient.shared
    
    private init() {}
    
    func createPayment(
        receiverTronAddress: String,
        amount: String,
        purpose: String
    ) async throws -> APIResponse<CreatePaymentResponse> {
        let request = CreatePaymentRequest(
            receiverTronAddress: receiverTronAddress,
            amount: amount,
            purpose: purpose
        )
        
        return try await apiClient.request(
            endpoint: .payments,
            method: .post,
            body: request
        )
    }
    
    func getPayments() async throws -> PaginatedAPIResponse<PaymentItem> {
        try await apiClient.requestPaginated(endpoint: .payments, method: .get)
    }
    
    func getPayment(id: String) async throws -> APIResponse<PaymentItem> {
        try await apiClient.request(
            endpoint: .payment(id),
            method: .get
        )
    }
}

