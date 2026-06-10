import Foundation

// MARK: - Deposit Request Models

struct CreateDepositRequest: Codable {
    let amount: String
    let paymentMethod: String
    let cardNumber: String
    let cardType: String
    let expirationDate: String
    
    enum CodingKeys: String, CodingKey {
        case amount
        case paymentMethod = "payment_method"
        case cardNumber = "card_number"
        case cardType = "card_type"
        case expirationDate = "expiration_date"
    }
}

struct CreateTronDepositRequest: Codable {
    let amount: String
    let paymentMethod: String
    
    enum CodingKeys: String, CodingKey {
        case amount
        case paymentMethod = "payment_method"
    }
}

struct ConfirmDepositPinRequest: Codable {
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

// MARK: - Deposit Response Models

struct CreateDepositResponse: Codable {
    let id: String
    let status: String
}

struct CreateTronDepositResponse: Codable {
    let id: String
    let tronDepositAddress: String
    let status: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case tronDepositAddress = "tron_deposit_address"
        case status
    }
}

struct DepositItem: Codable {
    let id: String
    let amount: String
    let total: String
    let fixedFee: String
    let percentageFee: String
    let paymentMethod: String
    let invoiceId: String
    let tronDepositAddress: String?
    let status: String
    let statusDescription: String?
    let createdAt: String
    let updatedAt: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case amount
        case total
        case fixedFee = "fixed_fee"
        case percentageFee = "percentage_fee"
        case paymentMethod = "payment_method"
        case invoiceId = "invoice_id"
        case tronDepositAddress = "tron_deposit_address"
        case status
        case statusDescription = "status_description"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct GetDepositsResponse: Codable {
    let data: [DepositItem]
    let pagination: Pagination?
}

struct Pagination: Codable {
    let page: Int
    let perPage: Int
    let total: Int
    
    enum CodingKeys: String, CodingKey {
        case page
        case perPage = "per_page"
        case total
    }
}
