import Foundation

enum APIError: LocalizedError {
    case invalidURL
    case noData
    case decodingError(Error)
    case networkError(Error)
    case httpError(Int, String?)
    case unauthorized
    case timeout
    case unknown
    case accountNotActivated

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .noData:
            return "No data received"
        case .decodingError(let error):
            return "Decoding error: \(error.localizedDescription)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .httpError(let statusCode, let message):
            if let message = message {
                return message
            }
            return "HTTP error: \(statusCode)"
        case .unauthorized:
            return "Unauthorized. Please login again."
        case .timeout:
            return "Request timeout. Please try again."
        case .unknown:
            return "Unknown error occurred"
        case .accountNotActivated:
            return "error.accountNotActivated".localized
        }
    }
    
    var statusCode: Int? {
        switch self {
        case .httpError(let code, _): return code
        default: return nil
        }
    }
}

struct APIResponse<T: Codable>: Codable {
    let statusCode: Int?
    let message: String?
    let data: T?
    let success: Bool?
    
    enum CodingKeys: String, CodingKey {
        case statusCode
        case message
        case data
        case success
    }
}

/// Use for list endpoints that return { statusCode, message, data: [Item], pagination } at root.
struct PaginatedAPIResponse<Item: Codable>: Codable {
    let statusCode: Int?
    let message: String?
    let data: [Item]?
    let pagination: Pagination?
    
    enum CodingKeys: String, CodingKey {
        case statusCode
        case message
        case data
        case pagination
    }
}
