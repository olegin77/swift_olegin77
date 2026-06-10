import SwiftUI

/// Utility for status formatting and colors
struct StatusHelper {
    /// Formats status string (removes underscores, capitalizes)
    static func formatStatus(_ status: String) -> String {
        let s = status.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.isEmpty { return "-" }
        return s.replacingOccurrences(of: "_", with: " ").capitalized
    }
    
    /// Returns color for a given status
    static func statusColor(_ status: String) -> Color {
        let s = status.lowercased()
        if s.contains("success") || s.contains("paid") || s.contains("approved") {
            return AppColors.green
        }
        if s.contains("pending") {
            return AppColors.yellow
        }
        if s.contains("fail") || s.contains("reject") || s.contains("error") {
            return AppColors.red
        }
        return AppColors.textSecondary
    }
}
