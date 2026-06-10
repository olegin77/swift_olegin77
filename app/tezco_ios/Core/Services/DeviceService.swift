import Foundation

/// Device service – fetches active devices and removes device.
class DeviceService {
    static let shared = DeviceService()
    private let apiClient = APIClient.shared

    private init() {}

    /// Returns list of active devices.
    func getDevices() async throws -> APIResponse<[Device]> {
        try await apiClient.request(
            endpoint: .devices,
            method: .get
        )
    }

    /// Removes device by id. DELETE /devices/{deviceId}
    func deleteDevice(id: String) async throws -> APIResponse<EmptyResponse> {
        try await apiClient.request(
            endpoint: .deleteDevice(id),
            method: .delete
        )
    }

    /// Removes all other devices. DELETE /devices/all (keeps current device).
    func deleteAllDevices() async throws -> APIResponse<EmptyResponse> {
        try await apiClient.request(
            endpoint: .deleteAllDevices,
            method: .delete
        )
    }
}
