import Foundation

/// Device item from GET /devices (active devices list).
struct Device: Codable, Identifiable {
    var id: String { deviceId }
    let deviceId: String
    let deviceName: String
    let ipAddress: String
    let lastActiveAt: String
    let createdAt: String
    /// If present and true, backend marks this as the device that made the request. Use when device_id match fails.
    let isCurrent: Bool?

    enum CodingKeys: String, CodingKey {
        case deviceId = "device_id"
        case deviceName = "device_name"
        case ipAddress = "ip_address"
        case lastActiveAt = "last_active_at"
        case createdAt = "created_at"
        case isCurrent = "is_current"
    }
}
