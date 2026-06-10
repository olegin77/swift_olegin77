//
//  PhoneFormatter.swift
//  tezco_ios
//
//  Formats phone input as XX XXX XX XX (e.g. Uzbekistan 9 digits after +998).
//

import Foundation

enum PhoneFormatter {
    /// Format: XX XXX XX XX (2, 3, 2, 2 digits with spaces).
    static let pattern = "XX XXX XX XX"
    static let maxDigits = 9

    /// Formats raw digits to "XX XXX XX XX".
    static func format(digits: String) -> String {
        let d = String(digits.prefix(maxDigits))
        guard !d.isEmpty else { return "" }
        let parts = [
            String(d.prefix(2)),
            String(d.dropFirst(2).prefix(3)),
            String(d.dropFirst(5).prefix(2)),
            String(d.dropFirst(7).prefix(2))
        ]
        return [parts[0], parts[1], parts[2], parts[3]]
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    /// Extracts up to 9 digits from user input (strips spaces and non-digits, removes leading 998).
    static func parse(_ input: String) -> String {
        let digits = input
            .replacingOccurrences(of: "[^0-9]", with: "", options: .regularExpression)
            .replacingOccurrences(of: "^998", with: "")
        return String(digits.prefix(maxDigits))
    }
}
