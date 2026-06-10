import Foundation
import Combine
import UIKit

/// API Client for making network requests
/// Replaces RTK Query from React Native
class APIClient {
    static let shared = APIClient()
    
    private let session: URLSession
    private let storage = StorageService.shared
    
    private init() {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = APIConfig.timeout
        configuration.timeoutIntervalForResource = APIConfig.timeout
        self.session = URLSession(configuration: configuration)
    }
    
    // MARK: - Request Headers
    
    private func getHeaders(includeAuth: Bool = true) async -> [String: String] {
        var headers: [String: String] = [
            "Content-Type": "application/json",
            "Accept": "application/json"
        ]
        
        // Add language header
        let language = storage.appLanguage
        headers["lang"] = language
        
        // Add device ID
        if let deviceId = await getDeviceId() {
            headers["device-id"] = deviceId
        }
        
        // Add device name
        headers["device-name"] = UIDevice.current.name
        
        // Add User-Agent (app name, version, device model, OS)
        let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let deviceModel = UIDevice.current.model
        let systemVersion = UIDevice.current.systemVersion
        headers["User-Agent"] = "Tezco-iOS/\(appVersion) (\(deviceModel); iOS \(systemVersion))"
        
        // Add auth token if needed
        if includeAuth, let token = storage.authToken {
            headers["Authorization"] = "Bearer \(token)"
        }
        
        if APIConfig.debug {
            print("🔵 [API] Headers prepared: \(headers)")
        }
        
        return headers
    }
    
    // MARK: - Device ID
    
    private func getDeviceId() async -> String? {
        if let existingId = storage.get(StorageKeys.deviceId) {
            return existingId
        }
        
        let deviceId = UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString
        storage.set(deviceId, forKey: StorageKeys.deviceId)
        return deviceId
    }
    
    // MARK: - Generic Request
    
    func request<T: Codable>(
        endpoint: APIEndpoint,
        method: HTTPMethod = .get,
        body: Encodable? = nil,
        queryItems: [URLQueryItem]? = nil,
        includeAuth: Bool = true,
        sessionToken: String? = nil
    ) async throws -> APIResponse<T> {
        if includeAuth && storage.authToken == nil {
            throw APIError.unauthorized
        }

        if includeAuth && endpoint.requiresActivation && !AppState.shared.isAccountActivated {
            throw APIError.accountNotActivated
        }

        var components = URLComponents(string: endpoint.fullURL) ?? URLComponents()
        if let queryItems { components.queryItems = queryItems }
        guard let url = components.url else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        var headers = await getHeaders(includeAuth: includeAuth)
        
        // Add session token to headers if provided
        if let sessionToken = sessionToken {
            headers["session_token"] = sessionToken
        }
        
        request.allHTTPHeaderFields = headers
        
        if let body = body {
            do {
                request.httpBody = try JSONEncoder().encode(body)
            } catch {
                throw APIError.decodingError(error)
            }
        }
        
        // Log request
        if APIConfig.debug {
            print("📤 [API] Request: \(method.rawValue) \(endpoint.fullURL)")
            if let body = body, let bodyData = try? JSONEncoder().encode(body) {
                print("📤 [API] Body: \(String(data: bodyData, encoding: .utf8) ?? "")")
            }
        }
        
        let startTime = Date()
        var responseData: Data?
        
        do {
            let (data, response) = try await session.data(for: request)
            responseData = data
            let duration = Date().timeIntervalSince(startTime)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.unknown
            }
            
            // Log response
            if APIConfig.debug {
                print("✅ [API] Response: \(httpResponse.statusCode) (\(String(format: "%.0f", duration * 1000))ms)")
            }
            
            // Handle 401 Unauthorized
            if httpResponse.statusCode == 401 && includeAuth {
                return try await handleUnauthorized(endpoint: endpoint, method: method, body: body)
            }
            
            // Check for errors
            guard (200...299).contains(httpResponse.statusCode) else {
                let decodedError = try? JSONDecoder().decode(ErrorResponse.self, from: data)
                // Fallback: some APIs return { statusCode, message } — decode as APIResponse to get message
                let messageFromApiResponse = (try? JSONDecoder().decode(APIResponse<EmptyResponse>.self, from: data))?.message
                let message = decodedError?.message ?? messageFromApiResponse

                if APIConfig.debug {
                    let rawBody = String(data: data, encoding: .utf8) ?? "<non-utf8 body>"
                    print("❌ [API] Error: \(httpResponse.statusCode) \(endpoint.fullURL)")
                    print("❌ [API] Error body: \(rawBody)")
                }

                let apiErr = APIError.httpError(httpResponse.statusCode, message)
                TelegramErrorTracker.shared.trackAPIError(apiErr, endpoint: endpoint.fullURL, method: method.rawValue)
                throw apiErr
            }
            
            // Decode response
            do {
                let decoder = JSONDecoder()
                let apiResponse = try decoder.decode(APIResponse<T>.self, from: data)
                return apiResponse
            } catch let decodingError {
                // Log the raw response for debugging
                if APIConfig.debug {
                    let rawBody = String(data: data, encoding: .utf8) ?? "<non-utf8 body>"
                    print("⚠️ [API] Failed to decode as APIResponse<T>, trying direct decode...")
                    print("⚠️ [API] Raw response body: \(rawBody)")
                    print("⚠️ [API] Decoding error: \(decodingError)")
                }
                
                // Try decoding as direct data if APIResponse wrapper fails
                do {
                    let decoder = JSONDecoder()
                    let directData = try decoder.decode(T.self, from: data)
                    return APIResponse(statusCode: httpResponse.statusCode, message: nil, data: directData, success: true)
                } catch let directDecodingError {
                    // Log final failure
                    if APIConfig.debug {
                        let rawBody = String(data: data, encoding: .utf8) ?? "<non-utf8 body>"
                        print("❌ [API] Failed to decode response:")
                        print("❌ [API] Raw response body: \(rawBody)")
                        print("❌ [API] Direct decode error: \(directDecodingError)")
                    }
                    throw APIError.decodingError(directDecodingError)
                }
            }
            
        } catch let error as APIError {
            throw error
        } catch let decodingError as DecodingError {
            // Handle decoding errors specifically
            if APIConfig.debug {
                let rawBody = responseData.flatMap { String(data: $0, encoding: .utf8) } ?? "<no response data>"
                print("❌ [API] Decoding error:")
                print("   URL: \(endpoint.fullURL)")
                print("   Method: \(method.rawValue)")
                print("   Raw response body: \(rawBody)")
                print("   Decoding error: \(decodingError)")
            }
            throw APIError.decodingError(decodingError)
        } catch {
            // Enhanced network error logging
            if APIConfig.debug {
                print("🔴 [API] Network error occurred:")
                print("   URL: \(endpoint.fullURL)")
                print("   Method: \(method.rawValue)")
                
                if let urlError = error as? URLError {
                    print("   URLError code: \(urlError.code.rawValue)")
                    print("   URLError description: \(urlError.localizedDescription)")
                    print("   Failure URL: \(urlError.failureURLString ?? "nil")")
                    
                    // Common URLError codes
                    switch urlError.code {
                    case .notConnectedToInternet:
                        print("   Issue: No internet connection")
                    case .timedOut:
                        print("   Issue: Request timed out")
                    case .cannotFindHost:
                        print("   Issue: Cannot find host")
                    case .cannotConnectToHost:
                        print("   Issue: Cannot connect to host")
                    case .networkConnectionLost:
                        print("   Issue: Network connection lost")
                    case .dnsLookupFailed:
                        print("   Issue: DNS lookup failed")
                    case .secureConnectionFailed:
                        print("   Issue: SSL/TLS connection failed")
                    case .serverCertificateUntrusted:
                        print("   Issue: Server certificate untrusted")
                    default:
                        print("   Issue: Other network error (\(urlError.code.rawValue))")
                    }
                } else {
                    print("   Error type: \(type(of: error))")
                    print("   Error description: \(error.localizedDescription)")
                }
            }
            
            if (error as NSError).code == NSURLErrorTimedOut {
                let timeoutErr = APIError.timeout
                TelegramErrorTracker.shared.trackAPIError(timeoutErr, endpoint: endpoint.fullURL, method: method.rawValue)
                throw timeoutErr
            }
            let netErr = APIError.networkError(error)
            TelegramErrorTracker.shared.trackAPIError(netErr, endpoint: endpoint.fullURL, method: method.rawValue)
            throw netErr
        }
    }
    
    /// Use for list endpoints that return { statusCode, message, data: [Item], pagination } at root.
    func requestPaginated<Item: Codable>(
        endpoint: APIEndpoint,
        method: HTTPMethod = .get,
        queryItems: [URLQueryItem]? = nil,
        body: Encodable? = nil,
        includeAuth: Bool = true
    ) async throws -> PaginatedAPIResponse<Item> {
        if includeAuth && storage.authToken == nil {
            throw APIError.unauthorized
        }

        if includeAuth && endpoint.requiresActivation && !AppState.shared.isAccountActivated {
            throw APIError.accountNotActivated
        }

        var components = URLComponents(string: endpoint.fullURL) ?? URLComponents()
        if let queryItems = queryItems { components.queryItems = queryItems }
        guard let url = components.url else { throw APIError.invalidURL }
        var req = URLRequest(url: url)
        req.httpMethod = method.rawValue
        req.allHTTPHeaderFields = await getHeaders(includeAuth: includeAuth)
        if let body = body {
            req.httpBody = try JSONEncoder().encode(body)
        }
        let (data, resp) = try await session.data(for: req)
        guard let httpResponse = resp as? HTTPURLResponse else {
            throw APIError.unknown
        }
        if httpResponse.statusCode == 401, includeAuth {
            _ = try await handleUnauthorizedForPaginated(endpoint: endpoint, method: method, body: body)
            return try await requestPaginated(endpoint: endpoint, method: method, body: body, includeAuth: true)
        }
        guard (200...299).contains(httpResponse.statusCode) else {
            let decodedError = try? JSONDecoder().decode(ErrorResponse.self, from: data)
            throw APIError.httpError(httpResponse.statusCode, decodedError?.message)
        }
        return try JSONDecoder().decode(PaginatedAPIResponse<Item>.self, from: data)
    }
    
    private func handleUnauthorizedForPaginated(
        endpoint: APIEndpoint,
        method: HTTPMethod,
        body: Encodable?
    ) async throws -> Void {
        guard let refreshToken = storage.refreshToken else {
            await MainActor.run { AppState.shared.logout() }
            throw APIError.unauthorized
        }
        if APIConfig.debug { print("🔄 [API] Attempting to refresh token...") }
        let refreshRequest = RefreshTokenRequest(refreshToken: refreshToken)
        let refreshResponse: APIResponse<RefreshTokenResponse> = try await request(
            endpoint: .refreshToken,
            method: .put,
            body: refreshRequest,
            includeAuth: false
        )
        guard let data = refreshResponse.data else {
            await MainActor.run { AppState.shared.logout() }
            throw APIError.unauthorized
        }
        storage.authToken = data.accessToken
        storage.refreshToken = data.refreshToken
        if APIConfig.debug { print("✅ [API] Token refreshed successfully") }
        return ()
    }
    
    // MARK: - Handle Unauthorized (Token Refresh)
    
    private func handleUnauthorized<T: Codable>(
        endpoint: APIEndpoint,
        method: HTTPMethod,
        body: Encodable?
    ) async throws -> APIResponse<T> {
        guard let refreshToken = storage.refreshToken else {
            await MainActor.run { AppState.shared.logout() }
            throw APIError.unauthorized
        }
        
        if APIConfig.debug {
            print("🔄 [API] Attempting to refresh token...")
        }
        
        // Try to refresh token
        let refreshRequest = RefreshTokenRequest(refreshToken: refreshToken)
        
        do {
            let refreshResponse: APIResponse<RefreshTokenResponse> = try await request(
                endpoint: .refreshToken,
                method: .put,
                body: refreshRequest,
                includeAuth: false
            )
            
            if let data = refreshResponse.data {
                storage.authToken = data.accessToken
                storage.refreshToken = data.refreshToken
                
                if APIConfig.debug {
                    print("✅ [API] Token refreshed successfully, retrying original request...")
                }
                
                // Retry original request
                return try await request(endpoint: endpoint, method: method, body: body, includeAuth: true)
            } else {
                await MainActor.run { AppState.shared.logout() }
                throw APIError.unauthorized
            }
        } catch {
            await MainActor.run { AppState.shared.logout() }
            throw APIError.unauthorized
        }
    }
    
    // MARK: - Upload File
    
    func uploadFile(
        endpoint: APIEndpoint,
        fileData: Data,
        fileName: String,
        mimeType: String,
        additionalFields: [String: String] = [:]
    ) async throws -> APIResponse<[String: AnyCodable]> {
        guard let url = URL(string: endpoint.fullURL) else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = HTTPMethod.post.rawValue
        
        let boundary = UUID().uuidString
        var headers = await getHeaders(includeAuth: true)
        headers["Content-Type"] = "multipart/form-data; boundary=\(boundary)"
        request.allHTTPHeaderFields = headers
        
        var body = Data()
        
        // Add file
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(fileName)\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: \(mimeType)\r\n\r\n".data(using: .utf8)!)
        body.append(fileData)
        body.append("\r\n".data(using: .utf8)!)
        
        // Add additional fields
        for (key, value) in additionalFields {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n".data(using: .utf8)!)
            body.append(value.data(using: .utf8)!)
            body.append("\r\n".data(using: .utf8)!)
        }
        
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError((response as? HTTPURLResponse)?.statusCode ?? 0, nil)
        }
        
        let raw = try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
        let converted = raw.mapValues { AnyCodable($0) }
        return APIResponse(statusCode: httpResponse.statusCode, message: nil, data: converted, success: true)
    }
    
    // MARK: - Upload File to Storage
    
    func uploadFileToStorage(
        fileData: Data,
        fileName: String,
        mimeType: String = "image/png"
    ) async throws -> APIResponse<StorageUploadResponse> {
        guard let url = URL(string: APIEndpoint.storageUpload.fullURL) else {
            print("🔴 [StorageUpload] ERROR: Invalid URL: \(APIEndpoint.storageUpload.fullURL)")
            throw APIError.invalidURL
        }
        
        print("📤 [StorageUpload] Preparing upload request:")
        print("   URL: \(url.absoluteString)")
        print("   File name: \(fileName)")
        print("   File size: \(fileData.count) bytes (\(String(format: "%.2f", Double(fileData.count) / (1024 * 1024))) MB)")
        print("   MIME type: \(mimeType)")
        
        var request = URLRequest(url: url)
        request.httpMethod = HTTPMethod.post.rawValue
        
        let boundary = UUID().uuidString
        var headers = await getHeaders(includeAuth: true)
        headers["Content-Type"] = "multipart/form-data; boundary=\(boundary)"
        request.allHTTPHeaderFields = headers
        
        print("📤 [StorageUpload] Request headers:")
        for (key, value) in headers.sorted(by: { $0.key < $1.key }) {
            if key == "Authorization" {
                print("   \(key): Bearer [REDACTED]")
            } else {
                print("   \(key): \(value)")
            }
        }
        
        var body = Data()
        
        // Add file
        let boundaryPrefix = "--\(boundary)\r\n"
        let contentDisposition = "Content-Disposition: form-data; name=\"file\"; filename=\"\(fileName)\"\r\n"
        let contentType = "Content-Type: \(mimeType)\r\n\r\n"
        let lineBreak = "\r\n"
        let boundarySuffix = "--\(boundary)--\r\n"
        
        body.append(boundaryPrefix.data(using: .utf8)!)
        body.append(contentDisposition.data(using: .utf8)!)
        body.append(contentType.data(using: .utf8)!)
        body.append(fileData)
        body.append(lineBreak.data(using: .utf8)!)
        body.append(boundarySuffix.data(using: .utf8)!)
        
        request.httpBody = body
        
        print("📤 [StorageUpload] Request body size: \(body.count) bytes")
        print("📤 [StorageUpload] Boundary: \(boundary)")
        print("📤 [StorageUpload] Sending request...")
        
        let startTime = Date()
        
        do {
            let (data, response) = try await session.data(for: request)
            
            let duration = Date().timeIntervalSince(startTime)
            print("📥 [StorageUpload] Response received in \(String(format: "%.2f", duration))s")
            
            guard let httpResponse = response as? HTTPURLResponse else {
                print("🔴 [StorageUpload] ERROR: Invalid HTTP response")
                throw APIError.httpError(0, nil)
            }
            
            print("📥 [StorageUpload] Response status: \(httpResponse.statusCode)")
            print("📥 [StorageUpload] Response headers:")
            for (key, value) in httpResponse.allHeaderFields {
                print("   \(key): \(value)")
            }
            
            if let responseString = String(data: data, encoding: .utf8) {
                print("📥 [StorageUpload] Response body: \(responseString)")
            } else {
                print("📥 [StorageUpload] Response body: [Unable to decode as UTF-8] (\(data.count) bytes)")
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = String(data: data, encoding: .utf8) ?? "No error message"
                print("🔴 [StorageUpload] ERROR: HTTP \(httpResponse.statusCode)")
                print("   Error message: \(errorMessage)")
                throw APIError.httpError(httpResponse.statusCode, errorMessage)
            }
            
            let decoder = JSONDecoder()
            let apiResponse = try decoder.decode(APIResponse<StorageUploadResponse>.self, from: data)
            
            print("✅ [StorageUpload] Successfully decoded response")
            print("   Status code: \(apiResponse.statusCode ?? httpResponse.statusCode)")
            print("   Message: \(apiResponse.message ?? "nil")")
            print("   Filename: \(apiResponse.data?.filename ?? "nil")")
            print("   Expires in: \(apiResponse.data?.expiresIn ?? 0)")
            
            return apiResponse
        } catch let decodingError as DecodingError {
            print("🔴 [StorageUpload] Decoding error:")
            switch decodingError {
            case .typeMismatch(let type, let context):
                print("   Type mismatch: \(type) at \(context.codingPath)")
            case .valueNotFound(let type, let context):
                print("   Value not found: \(type) at \(context.codingPath)")
            case .keyNotFound(let key, let context):
                print("   Key not found: \(key) at \(context.codingPath)")
            case .dataCorrupted(let context):
                print("   Data corrupted at \(context.codingPath): \(context.debugDescription)")
            @unknown default:
                print("   Unknown decoding error: \(decodingError)")
            }
            throw decodingError
        } catch {
            print("🔴 [StorageUpload] Request error: \(error)")
            if let urlError = error as? URLError {
                print("   URLError code: \(urlError.code.rawValue)")
                print("   URLError description: \(urlError.localizedDescription)")
            }
            throw error
        }
    }
}

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case patch = "PATCH"
    case delete = "DELETE"
}

struct ErrorResponse: Codable {
    let message: String?
    let errors: [String]?
    let code: String?
}
