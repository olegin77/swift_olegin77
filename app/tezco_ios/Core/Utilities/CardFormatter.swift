//
//  CardFormatter.swift
//  tezco_ios
//
//  Formats card number input as XXXX XXXX XXXX XXXX (groups of 4 digits).
//

import Foundation

enum CardFormatter {
    /// Placeholder pattern (e.g. 16 digits in groups of 4).
    static let pattern = "XXXX XXXX XXXX XXXX"
    /// Max digits (16 for standard card number).
    static let maxDigits = 16

    /// Max length of formatted string: 16 digits + 3 spaces = 19 (so keyboard dismisses when full).
    static var maxFormattedLength: Int {
        maxDigits + (maxDigits / 4) - 1
    }

    /// Formats raw digits to "XXXX XXXX ..." (groups of 4).
    static func format(digits: String) -> String {
        let d = String(digits.prefix(maxDigits))
        guard !d.isEmpty else { return "" }
        return stride(from: 0, to: d.count, by: 4).map { idx -> String in
            let start = d.index(d.startIndex, offsetBy: idx)
            let endIdx = min(idx + 4, d.count)
            let end = d.index(d.startIndex, offsetBy: endIdx)
            return String(d[start..<end])
        }.joined(separator: " ")
    }

    /// Extracts digits from user input (strips spaces and non-digits).
    static func parse(_ input: String) -> String {
        let digits = input.replacingOccurrences(of: "[^0-9]", with: "", options: .regularExpression)
        return String(digits.prefix(maxDigits))
    }
}
