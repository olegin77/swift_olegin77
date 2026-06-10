import Foundation

// MARK: - Account Request Models

struct CreateAccountRequest: Codable {
    let role: String
    let phone: String
    let kyc: KycData
}

struct KycData: Codable {
    let attributes: [String: AnyCodable]
}

struct KycAttributes: Codable {
    let photos: KycPhotos
    // Dynamic groups
}

struct KycPhotos: Codable {
    let selfie: String
    let passportFront: String
    let passportBack: String
    
    enum CodingKeys: String, CodingKey {
        case selfie
        case passportFront = "passport_front"
        case passportBack = "passport_back"
    }
}

struct PropertySetting: Codable {
    let id: String
    let createdAt: String
    let updatedAt: String
    let propertyName: String
    let propertyDesc: String
    let isRequired: Bool
    let status: String
    let group: String
    let type: String
    let role: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case propertyName = "property_name"
        case propertyDesc = "property_desc"
        case isRequired = "is_required"
        case status
        case group
        case type
        case role
    }
}

struct AccountBalance: Codable {
    let walletId: String?
    let balance: Double
    let locked: Double
    let asset: String
    
    // Store original string values from API
    let balanceString: String
    let lockedString: String
    
    enum CodingKeys: String, CodingKey {
        case walletId = "wallet_id"
        case balance
        case locked
        case asset
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        walletId = try container.decodeIfPresent(String.self, forKey: .walletId)
        asset = try container.decode(String.self, forKey: .asset)
        
        // Handle balance as string or number - store original string
        if let balanceString = try? container.decode(String.self, forKey: .balance) {
            self.balanceString = balanceString
            self.balance = Double(balanceString) ?? 0.0
        } else {
            let balanceValue = try container.decode(Double.self, forKey: .balance)
            self.balance = balanceValue
            self.balanceString = String(balanceValue)
        }
        
        // Handle locked as string or number - store original string
        if let lockedString = try? container.decode(String.self, forKey: .locked) {
            self.lockedString = lockedString
            self.locked = Double(lockedString) ?? 0.0
        } else {
            let lockedValue = try container.decode(Double.self, forKey: .locked)
            self.locked = lockedValue
            self.lockedString = String(lockedValue)
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(walletId, forKey: .walletId)
        try container.encode(asset, forKey: .asset)
        // Encode original string values if they exist, otherwise encode as numbers
        try container.encode(balanceString, forKey: .balance)
        try container.encode(lockedString, forKey: .locked)
    }
}

struct CreateAccountResponse: Codable {
    let id: String?
    let status: String?
}

/// Response item for GET /accounts
struct AccountListItem: Codable {
    let id: String
    let status: String
    let statusTranslate: String?
    let phone: String?
    let kyc: AccountKyc?

    enum CodingKeys: String, CodingKey {
        case id, status, phone, kyc
        case statusTranslate = "status_translate"
    }

    var isActivated: Bool {
        let s = status.lowercased()
        return s == "enabled" || s == "disabled"
    }

    func toUserProfile() -> UserProfile? {
        guard let p = kyc?.personalData else { return nil }
        return UserProfile(
            firstName: p.firstName,
            lastName: p.lastName,
            middleName: p.middleName,
            dateOfBirth: p.dateOfBirth,
            pinfl: p.pinfl,
            tax: p.tax,
            sex: p.sex,
            email: p.email
        )
    }
}

struct AccountKyc: Codable {
    let personalData: KycPersonalData?
    enum CodingKeys: String, CodingKey {
        case personalData = "personal_data"
    }
}

struct KycPersonalData: Codable {
    let firstName: String?
    let lastName: String?
    let middleName: String?
    let dateOfBirth: String?
    let pinfl: String?
    let tax: String?
    let sex: String?
    let email: String?

    enum CodingKeys: String, CodingKey {
        case firstName = "first_name"
        case lastName = "last_name"
        case middleName = "middle_name"
        case dateOfBirth = "date_of_birth"
        case pinfl, tax, sex, email
    }
}

/// Response data for PUT /accounts/{id} – account status (e.g. enabled).
struct AccountStatusData: Codable {
    let success: Bool
    let status: String
    let statusTranslate: String?

    enum CodingKeys: String, CodingKey {
        case success, status
        case statusTranslate = "status_translate"
    }

    var isActivated: Bool {
        let s = status.lowercased()
        return s == "enabled" || s == "disabled"
    }
}

// MARK: - Storage Upload Models

struct StorageUploadResponse: Codable {
    let filename: String
    let expiresIn: Int
    
    // API returns camelCase (expiresIn), not snake_case (expires_in)
    // No CodingKeys needed as property name matches API response
}

// Helper for dynamic JSON
struct AnyCodable: Codable {
    let value: Any
    
    init(_ value: Any) {
        self.value = value
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        
        if let bool = try? container.decode(Bool.self) {
            value = bool
        } else if let int = try? container.decode(Int.self) {
            value = int
        } else if let double = try? container.decode(Double.self) {
            value = double
        } else if let string = try? container.decode(String.self) {
            value = string
        } else if let array = try? container.decode([AnyCodable].self) {
            value = array.map { $0.value }
        } else if let dictionary = try? container.decode([String: AnyCodable].self) {
            value = dictionary.mapValues { $0.value }
        } else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "AnyCodable value cannot be decoded")
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        
        switch value {
        case let bool as Bool:
            try container.encode(bool)
        case let int as Int:
            try container.encode(int)
        case let double as Double:
            try container.encode(double)
        case let string as String:
            try container.encode(string)
        case let array as [Any]:
            try container.encode(array.map { AnyCodable($0) })
        case let dictionary as [String: Any]:
            try container.encode(dictionary.mapValues { AnyCodable($0) })
        default:
            throw EncodingError.invalidValue(value, EncodingError.Context(codingPath: container.codingPath, debugDescription: "AnyCodable value cannot be encoded"))
        }
    }
}
