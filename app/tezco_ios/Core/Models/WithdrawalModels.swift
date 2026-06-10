import Foundation

struct CreateWithdrawalRequest: Codable {
    let paymentMethod: String
    let paymentInfo: TransferPaymentInfo
    let amount: String
    
    enum CodingKeys: String, CodingKey {
        case paymentMethod = "payment_method"
        case paymentInfo = "payment_info"
        case amount
    }
}

struct CreateWithdrawalResponse: Codable {
    let id: String?
    let status: String?
    let message: String?
}

// MARK: - Withdrawal list / detail (history)

struct WithdrawalItem: Codable {
    let id: String
    let externalCreatedAt: String?
    let paymentMethod: String
    let paymentInfo: TransferPaymentInfo?
    let amount: String
    let status: String
    let statusDescription: String?
    let createdAt: String
    let updatedAt: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case externalCreatedAt = "external_created_at"
        case paymentMethod = "payment_method"
        case paymentInfo = "payment_info"
        case amount
        case status
        case statusDescription = "status_description"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct GetWithdrawalsResponse: Codable {
    let data: [WithdrawalItem]
    let pagination: Pagination?
}

