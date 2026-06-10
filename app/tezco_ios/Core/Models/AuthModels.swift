import Foundation

// MARK: - Auth Request Models

struct SignupRequest: Codable {
    let phone: String
}

struct LoginRequest: Codable {
    let phone: String
}

struct VerifyOTPRequest: Codable {
    let phone: String
    let code: String
}

struct VerifyPasswordRequest: Codable {
    let phone: String
    let password: String
}

struct RefreshTokenRequest: Codable {
    let refreshToken: String
}

// MARK: - Auth Response Models

struct VerifyOTPResponse: Codable {
    let sessionToken: String
    let cloudPasswordExists: Bool
    
    enum CodingKeys: String, CodingKey {
        case sessionToken
        case cloudPasswordExists = "cloud_password_exists"
    }
}

struct VerifyPasswordResponse: Codable {
    let accessToken: String
    let refreshToken: String
    let kyc: KycInfo?
    let kycProvided: Bool? // Legacy field (not in current API response, but kept for backward compatibility)
}

struct KycInfo: Codable {
    let accountId: String?
    let kycProvided: Bool
}

struct RefreshTokenResponse: Codable {
    let accessToken: String
    let refreshToken: String
}
