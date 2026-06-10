import Foundation
import Security

/// Storage service for managing app data persistence
/// Replaces AsyncStorage from React Native
class StorageService {
    static let shared = StorageService()
    
    private let userDefaults = UserDefaults.standard
    
    private init() {
        clearKeychainOnFreshInstall()
    }

    /// Keychain data survives app deletion on iOS. On the very first launch after
    /// a fresh install (detected by absence of a UserDefaults sentinel), wipe any
    /// stale keychain tokens so the user is taken back to the login screen.
    private func clearKeychainOnFreshInstall() {
        let sentinel = "app_has_launched_before"
        guard !userDefaults.bool(forKey: sentinel) else { return }
        removeSecure(StorageKeys.authToken)
        removeSecure(StorageKeys.refreshToken)
        userDefaults.set(true, forKey: sentinel)
    }

    // MARK: - UserDefaults (for non-sensitive data)
    
    func set(_ value: String?, forKey key: String) {
        if let value = value {
            userDefaults.set(value, forKey: key)
        } else {
            userDefaults.removeObject(forKey: key)
        }
    }
    
    func get(_ key: String) -> String? {
        return userDefaults.string(forKey: key)
    }
    
    func setBool(_ value: Bool, forKey key: String) {
        userDefaults.set(value, forKey: key)
    }
    
    func getBool(_ key: String) -> Bool {
        return userDefaults.bool(forKey: key)
    }
    
    func remove(_ key: String) {
        userDefaults.removeObject(forKey: key)
    }
    
    func removeAll(keys: [String]) {
        keys.forEach { userDefaults.removeObject(forKey: $0) }
    }
    
    // MARK: - Keychain (for sensitive data like tokens)
    
    func setSecure(_ value: String, forKey key: String) {
        guard let data = value.data(using: .utf8) else { return }
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]
        
        // Delete existing item
        SecItemDelete(query as CFDictionary)
        
        // Add new item
        SecItemAdd(query as CFDictionary, nil)
    }
    
    func getSecure(_ key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess,
              let data = result as? Data,
              let value = String(data: data, encoding: .utf8) else {
            return nil
        }
        
        return value
    }
    
    func removeSecure(_ key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]
        
        SecItemDelete(query as CFDictionary)
    }
    
    // MARK: - Convenience methods for common keys
    
    var authToken: String? {
        get { getSecure(StorageKeys.authToken) }
        set { 
            if let value = newValue {
                setSecure(value, forKey: StorageKeys.authToken)
            } else {
                removeSecure(StorageKeys.authToken)
            }
        }
    }
    
    var refreshToken: String? {
        get { getSecure(StorageKeys.refreshToken) }
        set { 
            if let value = newValue {
                setSecure(value, forKey: StorageKeys.refreshToken)
            } else {
                removeSecure(StorageKeys.refreshToken)
            }
        }
    }
    
    var accountId: String? {
        get { get(StorageKeys.accountId) }
        set { set(newValue, forKey: StorageKeys.accountId) }
    }

    var accountStatus: String? {
        get { get(StorageKeys.accountStatus) }
        set { set(newValue, forKey: StorageKeys.accountStatus) }
    }

    var kycProvided: Bool {
        get { getBool(StorageKeys.kycProvided) }
        set { setBool(newValue, forKey: StorageKeys.kycProvided) }
    }

    var kycPhotosSubmitted: Bool {
        get { getBool(StorageKeys.kycPhotosSubmitted) }
        set { setBool(newValue, forKey: StorageKeys.kycPhotosSubmitted) }
    }
    
    var pinCodeSet: Bool {
        get { getBool(StorageKeys.pinCodeSet) }
        set { setBool(newValue, forKey: StorageKeys.pinCodeSet) }
    }

    var registrationCompleted: Bool {
        get { getBool(StorageKeys.registrationCompleted) }
        set { setBool(newValue, forKey: StorageKeys.registrationCompleted) }
    }

    var kycInProgress: Bool {
        get { getBool(StorageKeys.kycInProgress) }
        set { setBool(newValue, forKey: StorageKeys.kycInProgress) }
    }
    
    var biometricEnabled: Bool {
        get { getBool(StorageKeys.biometricEnabled) }
        set { setBool(newValue, forKey: StorageKeys.biometricEnabled) }
    }
    
    var appLanguage: String {
        get { get(StorageKeys.appLanguage) ?? "ru" }
        set { set(newValue, forKey: StorageKeys.appLanguage) }
    }
    
    var tronDepositAddress: String? {
        get { get(StorageKeys.tronDepositAddress) }
        set { set(newValue, forKey: StorageKeys.tronDepositAddress) }
    }

    var userProfile: UserProfile? {
        get {
            guard let json = get(StorageKeys.cachedUserProfile),
                  let data = json.data(using: .utf8) else { return nil }
            return try? JSONDecoder().decode(UserProfile.self, from: data)
        }
        set {
            if let profile = newValue,
               let data = try? JSONEncoder().encode(profile),
               let json = String(data: data, encoding: .utf8) {
                set(json, forKey: StorageKeys.cachedUserProfile)
            } else {
                remove(StorageKeys.cachedUserProfile)
            }
        }
    }
    
    // MARK: - KYC Data Storage
    
    func setPersonalData(_ data: [String: String]) {
        if let jsonData = try? JSONSerialization.data(withJSONObject: data, options: []),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            set(jsonString, forKey: StorageKeys.personalDataFormData)
        }
    }
    
    func getPersonalData() -> [String: String] {
        guard let jsonString = get(StorageKeys.personalDataFormData),
              let jsonData = jsonString.data(using: .utf8),
              let data = try? JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: String] else {
            return [:]
        }
        return data
    }
    
    func setPropertySettings(_ settings: [PropertySetting]) {
        if let jsonData = try? JSONEncoder().encode(settings),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            set(jsonString, forKey: StorageKeys.propertySettingsData)
        }
    }
    
    func getPropertySettings() -> [PropertySetting] {
        guard let jsonString = get(StorageKeys.propertySettingsData),
              let jsonData = jsonString.data(using: .utf8),
              let settings = try? JSONDecoder().decode([PropertySetting].self, from: jsonData) else {
            return []
        }
        return settings
    }
    
    var selfieFilename: String? {
        get { get(StorageKeys.selfieFilename) }
        set { set(newValue, forKey: StorageKeys.selfieFilename) }
    }
    
    var passportFrontFilename: String? {
        get { get(StorageKeys.passportFrontFilename) }
        set { set(newValue, forKey: StorageKeys.passportFrontFilename) }
    }
    
    var passportBackFilename: String? {
        get { get(StorageKeys.passportBackFilename) }
        set { set(newValue, forKey: StorageKeys.passportBackFilename) }
    }
    
    func clearKYCData() {
        remove(StorageKeys.personalDataFormData)
        remove(StorageKeys.propertySettingsData)
        remove(StorageKeys.selfieFilename)
        remove(StorageKeys.passportFrontFilename)
        remove(StorageKeys.passportBackFilename)
    }
    
    func clearAuthData() {
        removeAll(keys: [
            StorageKeys.authToken,
            StorageKeys.refreshToken,
            StorageKeys.kycProvided,
            StorageKeys.accountId,
            StorageKeys.accountStatus,
            StorageKeys.pinCodeSet,
            StorageKeys.biometricEnabled,
            StorageKeys.biometricPermissionAsked,
            StorageKeys.userPhoneNumber,
            StorageKeys.identityPhotoFilenames,
            StorageKeys.pendingSessionToken,
            StorageKeys.biometricPinCode,
            StorageKeys.kycInProgress
        ])
        removeSecure(StorageKeys.authToken)
        removeSecure(StorageKeys.refreshToken)
        remove(StorageKeys.cachedUserProfile)
    }
}
