import Foundation

/// Shared date formatters to avoid recreating them
struct DateFormatterHelper {
    /// ISO8601 formatter with fractional seconds
    static let iso8601WithFractional: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()
    
    /// ISO8601 formatter without fractional seconds
    static let iso8601: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        return formatter
    }()
    
    /// Date key formatter (yyyy-MM-dd)
    static let dateKeyFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
    
    /// Date label formatter (dd.MM.yyyy)
    static let dateLabelFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateFormat = "dd.MM.yyyy"
        return formatter
    }()
    
    /// Time formatter (HH:mm)
    static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "HH:mm"
        return formatter
    }()
    
    /// Parses a date string, trying ISO8601 formats
    static func parseDate(_ raw: String) -> Date? {
        if raw.contains(".") {
            if let date = iso8601WithFractional.date(from: raw) {
                return date
            }
        }
        return iso8601.date(from: raw)
    }

    /// Converts a date string (e.g. dd.MM.yyyy) to ISO 8601 format.
    static func convertToISO8601(_ dateString: String) -> String? {
        let inputFormatter = DateFormatter()
        inputFormatter.locale = Locale(identifier: "en_US_POSIX")
        inputFormatter.dateFormat = "dd.MM.yyyy"
        guard let date = inputFormatter.date(from: dateString) else { return nil }
        return iso8601WithFractional.string(from: date)
    }
}
