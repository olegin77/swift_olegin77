import Foundation

// MARK: - Shared payment info (matches tezco_native depositsApi.ts)

struct TransferPaymentInfo: Codable {
    let cardNumber: String?
    let cardType: String?
    let expirationDate: String?
    let tronAddress: String?
    
    let firstName: String?
    let lastName: String?
    let middleName: String?
    let birthDate: String?
    let passportNumber: String?
    let passportSeries: String?
    let passportValidTo: String?
    
    enum CodingKeys: String, CodingKey {
        case cardNumber = "card_number"
        case cardType = "card_type"
        case expirationDate = "expiration_date"
        case tronAddress = "tron_address"
        case firstName = "first_name"
        case lastName = "last_name"
        case middleName = "middle_name"
        case birthDate = "birth_date"
        case passportNumber = "passport_number"
        case passportSeries = "passport_series"
        case passportValidTo = "passport_valid_to"
    }
}

// MARK: - Transfers

struct CreateTransferRequest: Codable {
    let amount: String
    let depositPaymentMethod: String
    let withdrawalPaymentMethod: String
    let depositPaymentInfo: TransferPaymentInfo
    let withdrawalPaymentInfo: TransferPaymentInfo
    
    enum CodingKeys: String, CodingKey {
        case amount
        case depositPaymentMethod = "deposit_payment_method"
        case withdrawalPaymentMethod = "withdrawal_payment_method"
        case depositPaymentInfo = "deposit_payment_info"
        case withdrawalPaymentInfo = "withdrawal_payment_info"
    }
}

struct CreateTransferResponse: Codable {
    let id: String?
    let status: String?
    let message: String?
}

struct ConfirmTransferPinRequest: Codable {
    let id: String
    let code: String
    let cardNumber: String
    let cardType: String
    let expirationDate: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case code
        case cardNumber = "card_number"
        case cardType = "card_type"
        case expirationDate = "expiration_date"
    }
}

struct ConfirmTransferPinResponse: Codable {
    let status: String
}

// MARK: - Transfer list / detail (history)

struct TransferItem: Codable {
    let id: String
    let externalCreatedAt: String?
    let amount: String
    let depositPaymentMethod: String
    let withdrawalPaymentMethod: String
    let status: String
    let statusDescription: String?
    let purpose: String?
    let createdAt: String
    let updatedAt: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case externalCreatedAt = "external_created_at"
        case amount
        case depositPaymentMethod = "deposit_payment_method"
        case withdrawalPaymentMethod = "withdrawal_payment_method"
        case status
        case statusDescription = "status_description"
        case purpose
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

/// Item returned by GET /transfers list (account-to-account transfers; IDs are UUID strings when present).
struct TransferHistoryItem: Codable {
    let id: String
    let externalCreatedAt: String?
    let senderAccountId: String?
    let receiverAccountId: String?
    let amount: String
    let purpose: String?
    let status: String
    let statusDescription: String?
    let senderAddress: String?
    let receiverAddress: String?
    let createdAt: String
    let updatedAt: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case externalCreatedAt = "external_created_at"
        case senderAccountId = "sender_account_id"
        case receiverAccountId = "receiver_account_id"
        case amount
        case purpose
        case status
        case statusDescription = "status_description"
        case senderAddress = "sender_address"
        case receiverAddress = "receiver_address"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct GetTransfersResponse: Codable {
    let data: [TransferItem]
    let pagination: Pagination?
}

