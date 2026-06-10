import Foundation
import Combine

/// Auth Service - handles authentication API calls
class AuthService {
    static let shared = AuthService()
    private let apiClient = APIClient.shared
    
    private init() {}
    
    func signup(phone: String) async throws -> APIResponse<EmptyResponse> {
        let request = SignupRequest(phone: phone)
        return try await apiClient.request(
            endpoint: .signup,
            method: .post,
            body: request,
            includeAuth: false
        )
    }
    
    func verifyOTP(phone: String, code: String) async throws -> APIResponse<VerifyOTPResponse> {
        let request = VerifyOTPRequest(phone: phone, code: code)
        return try await apiClient.request(
            endpoint: .verifyOTP,
            method: .put,
            body: request,
            includeAuth: false
        )
    }
    
    func verifyPassword(
        sessionToken: String,
        phone: String,
        password: String
    ) async throws -> APIResponse<VerifyPasswordResponse> {
        let request = VerifyPasswordRequest(
            phone: phone,
            password: password
        )
        return try await apiClient.request(
            endpoint: .verifyPassword,
            method: .put,
            body: request,
            includeAuth: false,
            sessionToken: sessionToken
        )
    }
    
    func refreshToken(refreshToken: String) async throws -> APIResponse<RefreshTokenResponse> {
        let request = RefreshTokenRequest(refreshToken: refreshToken)
        return try await apiClient.request(
            endpoint: .refreshToken,
            method: .post,
            body: request,
            includeAuth: false
        )
    }
}

struct EmptyResponse: Codable {}
