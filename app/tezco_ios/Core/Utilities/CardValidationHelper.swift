import Foundation

/// Shared utility for card validation and formatting
struct CardValidationHelper {
    // MARK: - Card Prefixes
    
    static let uzcardPrefixes = ["8600", "5614"]
    static let humoPrefixes = ["9860"]
    
    // MARK: - Card Type Detection
    
    static func getCardType(_ cardNumber: String) -> String? {
        let cleaned = cardNumber.replacingOccurrences(of: " ", with: "")
        if uzcardPrefixes.contains(where: { cleaned.hasPrefix($0) }) {
            return "UZCARD"
        }
        if humoPrefixes.contains(where: { cleaned.hasPrefix($0) }) {
            return "HUMO"
        }
        return nil
    }
    
    static func isValidCardVendor(_ cardNumber: String) -> Bool {
        let cleaned = cardNumber.replacingOccurrences(of: " ", with: "")
        guard cleaned.count >= 4 else { return false }
        return (uzcardPrefixes + humoPrefixes).contains { cleaned.hasPrefix($0) }
    }
    
    // MARK: - Card Number Validation
    
    static func validateCardNumber(_ cardNumber: String, required: Bool = true, checkLength: Bool = false) -> String {
        let cleaned = cardNumber.replacingOccurrences(of: " ", with: "")
        
        if required && cleaned.isEmpty {
            return "buyCryptoCard.errors.cardRequired".localized
        }
        
        if !cleaned.isEmpty {
            if cleaned.range(of: #"^\d+$"#, options: .regularExpression) == nil {
                return "buyCryptoCard.errors.cardDigits".localized
            }
            
            if checkLength && (cleaned.count < 13 || cleaned.count > 19) {
                return "buyCryptoCard.errors.cardLength".localized
            }
            
            if cleaned.count >= 4 && !isValidCardVendor(cleaned) {
                return "buyCryptoCard.errors.cardVendor".localized
            }
        }
        
        return ""
    }
    
    // MARK: - Card Number Formatting
    
    /// Formats card number in groups of 4 digits and limits to `maxDigits` (default 16).
    static func formatCardNumber(_ text: String, maxDigits: Int = 16) -> String {
        let digitsOnly = text.filter(\.isNumber)
        let limited = String(digitsOnly.prefix(maxDigits))
        let formatted = stride(from: 0, to: limited.count, by: 4).map { idx -> String in
            let endIdx = min(idx + 4, limited.count)
            return String(limited[limited.index(limited.startIndex, offsetBy: idx)..<limited.index(limited.startIndex, offsetBy: endIdx)])
        }.joined(separator: " ")
        return formatted
    }
    
    // MARK: - Expiry Date Validation
    
    static func validateExpiryDate(_ date: String, required: Bool = true) -> String {
        let trimmed = date.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if required && trimmed.isEmpty {
            return "buyCryptoCard.errors.expiryRequired".localized
        }
        
        if !trimmed.isEmpty {
            if trimmed.range(of: #"^\d{2}/\d{2}$"#, options: .regularExpression) == nil {
                return "buyCryptoCard.errors.expiryFormat".localized
            }
            
            let parts = trimmed.split(separator: "/")
            guard parts.count == 2,
                  let monthNum = Int(parts[0]),
                  let yearNum = Int(parts[1]) else {
                return "buyCryptoCard.errors.expiryFormat".localized
            }
            
            if monthNum < 1 || monthNum > 12 {
                return "buyCryptoCard.errors.expiryMonth".localized
            }
            
            let calendar = Calendar.current
            let currentYear = calendar.component(.year, from: Date()) % 100
            let currentMonth = calendar.component(.month, from: Date())
            
            if yearNum < currentYear || (yearNum == currentYear && monthNum < currentMonth) {
                return "buyCryptoCard.errors.cardExpired".localized
            }
        }
        
        return ""
    }
    
    // MARK: - Expiry Date Formatting
    
    static func formatExpiryDate(_ text: String) -> String {
        let digitsOnly = text.filter(\.isNumber)
        var formatted = digitsOnly
        
        if digitsOnly.count >= 2 {
            let index = digitsOnly.index(digitsOnly.startIndex, offsetBy: 2)
            formatted = String(digitsOnly[..<index]) + "/" + String(digitsOnly[index...])
        }
        
        // Limit to MM/YY format (5 characters max)
        if formatted.count > 5 {
            formatted = String(formatted.prefix(5))
        }
        
        return formatted
    }
}
