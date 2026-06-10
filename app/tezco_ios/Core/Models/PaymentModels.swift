import Foundation

struct CreatePaymentRequest: Codable {
    let receiverTronAddress: String
    let amount: String
    let purpose: String
    
    enum CodingKeys: String, CodingKey {
        case receiverTronAddress = "receiver_tron_address"
        case amount
        case purpose
    }
}

struct CreatePaymentResponse: Codable {
    let id: String?
    let status: String?
    let message: String?
}

// MARK: - Payment list / detail (history)

struct PaymentItem: Codable {
    let id: String
    let externalCreatedAt: String?
    /// UUID string from API (list may omit; detail may provide).
    let senderAccountId: String?
    let receiverAccountId: String?
    let amount: String
    let status: String
    let statusDescription: String?
    let senderAddress: String?
    let receiverAddress: String?
    let purpose: String?
    let createdAt: String
    let updatedAt: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case externalCreatedAt = "external_created_at"
        case senderAccountId = "sender_account_id"
        case receiverAccountId = "receiver_account_id"
        case amount
        case status
        case statusDescription = "status_description"
        case senderAddress = "sender_address"
        case receiverAddress = "receiver_address"
        case purpose
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct GetPaymentsResponse: Codable {
    let data: [PaymentItem]
    let pagination: Pagination?
}

