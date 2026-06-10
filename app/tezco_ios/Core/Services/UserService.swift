import Foundation

/// User Service - handles user profile API calls with caching
class UserService {
    static let shared = UserService()
    private let apiClient = APIClient.shared
    private let cache = CacheService.shared

    private init() {}

    /// Returns user profile from cache if valid, otherwise fetches from API and caches.
    func getUserProfile() async throws -> APIResponse<UserProfile> {
        let cachedResponse = cache.get(CacheKeys.userProfile, as: APIResponse<UserProfile>.self)
        if let cached = cachedResponse {
            return cached
        }
        let response: APIResponse<UserProfile> = try await apiClient.request(
            endpoint: .userProfile,
            method: .get
        )
        if response.data != nil {
            cache.set(response, forKey: CacheKeys.userProfile, ttl: CacheService.userProfileTTL)
        }
        return response
    }

    func updateUserProfile(_ profile: UserProfile) async throws -> APIResponse<UserProfile> {
        let response: APIResponse<UserProfile> = try await apiClient.request(
            endpoint: .userProfile,
            method: .put,
            body: profile
        )
        if response.data != nil {
            cache.set(response, forKey: CacheKeys.userProfile, ttl: CacheService.userProfileTTL)
        }
        return response
    }

    /// Call after logout or when profile cache should be dropped.
    func invalidateProfileCache() {
        cache.remove(CacheKeys.userProfile)
    }
}
