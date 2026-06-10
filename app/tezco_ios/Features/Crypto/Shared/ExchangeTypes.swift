import Foundation

/// Types used by the Exchange/History crypto flows.

enum CryptoHistoryFilter: String, CaseIterable {
    case all = "all"
    case exchanges = "exchanges"
    case payments = "payments"
    
    var localized: String {
        switch self {
        case .all:
            return "crypto.filterAll".localized
        case .exchanges:
            return "crypto.filterExchanges".localized
        case .payments:
            return "crypto.filterPayments".localized
        }
    }
}

