//
//  CacheService.swift
//  tezco_ios
//
//  In-memory + persisted cache with TTL. Reduces API calls for user profile and account balance.
//

import Foundation

/// Cache with configurable TTL. Uses UserDefaults for persistence so cached data survives app restart.
final class CacheService {
    static let shared = CacheService()

    private let defaults = UserDefaults.standard
    private let queue = DispatchQueue(label: "com.tezco.cache", attributes: .concurrent)

    /// Default TTLs
    static let userProfileTTL: TimeInterval = 5 * 60   // 5 minutes
    static let accountBalanceTTL: TimeInterval = 2 * 60 // 2 minutes

    private init() {}

    private func expiryKey(_ key: String) -> String { "\(key)_expiry" }

    /// Returns cached value if present and not expired; otherwise nil.
    func get<T: Codable>(_ key: String, as type: T.Type) -> T? {
        queue.sync {
            let expiry = defaults.double(forKey: expiryKey(key))
            guard expiry > 0, Date().timeIntervalSince1970 < expiry else { return nil }
            guard let data = defaults.data(forKey: key) else { return nil }
            return try? JSONDecoder().decode(T.self, from: data)
        }
    }

    /// Stores value with TTL. Persists to UserDefaults.
    func set<T: Codable>(_ value: T, forKey key: String, ttl: TimeInterval) {
        queue.sync(flags: .barrier) {
            let expiresAt = Date().timeIntervalSince1970 + ttl
            if let data = try? JSONEncoder().encode(value) {
                defaults.set(data, forKey: key)
                defaults.set(expiresAt, forKey: expiryKey(key))
            }
        }
    }

    /// Removes cached value and its expiry.
    func remove(_ key: String) {
        queue.sync(flags: .barrier) {
            defaults.removeObject(forKey: key)
            defaults.removeObject(forKey: expiryKey(key))
        }
    }

    /// Removes all keys with the given prefix (e.g. "cache.balance" to clear all balance caches).
    func removeAll(prefix: String) {
        queue.sync(flags: .barrier) {
            let keys = defaults.dictionaryRepresentation().keys
            for key in keys where key.hasPrefix(prefix) {
                defaults.removeObject(forKey: key)
            }
        }
    }

    /// Clears all app data cache (user profile, balances). Call on logout.
    func clearAllAppDataCache() {
        remove(CacheKeys.userProfile)
        removeAll(prefix: CacheKeys.accountBalancePrefix)
    }
}

enum CacheKeys {
    static let userProfile = "cache.userProfile"
    static let accountBalancePrefix = "cache.balance"
    static func accountBalance(accountId: String) -> String { "\(accountBalancePrefix).\(accountId)" }
}
