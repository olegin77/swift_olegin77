import Foundation

/// Utility for address formatting and masking
struct AddressHelper {
    /// Masks a TRON address showing first 12 and last 8 characters for longer display
    static func maskTronAddress(_ address: String) -> String {
        guard address.count > 20 else { return address }
        let prefix = String(address.prefix(12))
        let suffix = String(address.suffix(8))
        return "\(prefix)...\(suffix)"
    }
}
