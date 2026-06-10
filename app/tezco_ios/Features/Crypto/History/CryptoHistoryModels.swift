import Foundation

// MARK: - History types

enum CryptoHistoryType: String {
    case deposit
    case payment
    case withdrawal
    case transfer
}

struct CryptoHistoryItem: Identifiable {
    let id: String
    let type: CryptoHistoryType
    let amount: String
    let status: String
    /// Optional human-readable status description from API (e.g. "Pending confirmation").
    let statusDescription: String?
    let createdAtRaw: String
    let depositPaymentMethod: String?
    let withdrawalPaymentMethod: String?
    
    var createdAt: Date {
        DateFormatterHelper.parseDate(createdAtRaw) ?? .distantPast
    }
    
    var operationTitle: String {
        switch type {
        case .deposit:
            return "crypto.walletTopUp".localized
        case .payment:
            return "crypto.transferToTronWallet".localized
        case .withdrawal:
            return "crypto.transferToCard".localized
        case .transfer:
            if depositPaymentMethod == "tron" && withdrawalPaymentMethod == "cards" {
                return "crypto.transferTronToCard".localized
            }
            return "crypto.transferCardToTron".localized
        }
    }
}

struct CryptoHistoryGroup: Identifiable {
    let dateKey: String
    let dateLabel: String
    let items: [CryptoHistoryItem]
    var id: String { dateKey }
}

// MARK: - Grouping helper

func groupedHistoryItems(_ items: [CryptoHistoryItem], limit: Int) -> [CryptoHistoryGroup] {
    let calendar = Calendar.current
    var groups: [String: [CryptoHistoryItem]] = [:]
    var total = 0
    
    for item in items {
        if total >= limit { break }
        let key = DateFormatterHelper.dateKeyFormatter.string(from: item.createdAt)
        groups[key, default: []].append(item)
        total += 1
    }
    
    let sortedKeys = groups.keys.sorted(by: >)
    return sortedKeys.map { key in
        let firstDate = groups[key]?.first?.createdAt ?? Date()
        let label: String
        if calendar.isDateInToday(firstDate) {
            label = "crypto.today".localized
        } else if calendar.isDateInYesterday(firstDate) {
            label = "crypto.yesterday".localized
        } else {
            label = DateFormatterHelper.dateLabelFormatter.string(from: firstDate)
        }
        
        let dayItems = (groups[key] ?? []).sorted { $0.createdAt > $1.createdAt }
        return CryptoHistoryGroup(dateKey: key, dateLabel: label, items: dayItems)
    }
}

