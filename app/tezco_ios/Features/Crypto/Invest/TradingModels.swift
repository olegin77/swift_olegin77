import SwiftUI
import Charts

// MARK: - Chart & Market

struct TradingCoin: Identifiable {
    let id: String; let symbol: String; let name: String
    let price: Double; let change24h: Double
    let marketCap: String; let volume: String
    let iconColor: Color; let chartPoints: [ChartPoint]
}

struct ChartPoint: Identifiable {
    let id = UUID(); let index: Int; let value: Double
}

enum TradingPeriod: String, CaseIterable {
    case hour = "1H", day = "1D", week = "1W", month = "1M"
}

// MARK: - Candlestick

struct CandleBar: Identifiable {
    let id = UUID()
    let timestamp: Date
    let open: Double
    let high: Double
    let low: Double
    let close: Double
    let volume: Double

    var isBullish: Bool { close >= open }

    init?(_ raw: [String]) {
        guard raw.count >= 5,
              let tsMs = Double(raw[0]),
              let o = Double(raw[1]),
              let h = Double(raw[2]),
              let l = Double(raw[3]),
              let c = Double(raw[4]) else { return nil }
        timestamp = Date(timeIntervalSince1970: tsMs / 1000)
        open  = o; high = h; low = l; close = c
        volume = raw.count > 5 ? Double(raw[5]) ?? 0 : 0
    }
}

enum CandleBarInterval: String, CaseIterable {
    case oneMin     = "1m"
    case threeMin   = "3m"
    case fiveMin    = "5m"
    case fifteenMin = "15m"
    case thirtyMin  = "30m"
    case oneHour    = "1H"
    case twoHour    = "2H"
    case fourHour   = "4H"
    case oneDay     = "1D"
    case oneWeek    = "1W"
    case oneMonth   = "1M"
    case threeMonth = "3M"

    var label: String { rawValue }

    var axisFormat: Date.FormatStyle {
        switch self {
        case .oneMin, .threeMin, .fiveMin, .fifteenMin, .thirtyMin:
            return .dateTime.hour().minute()
        case .oneHour, .twoHour, .fourHour:
            return .dateTime.day().hour()
        case .oneDay, .oneWeek:
            return .dateTime.month().day()
        case .oneMonth, .threeMonth:
            return .dateTime.year().month()
        }
    }
}

// MARK: - Order Form Helpers

enum OrderSide: String, CaseIterable { case buy = "Buy", sell = "Sell" }
enum OrderKind: String, CaseIterable { case market = "Market", limit = "Limit" }

// MARK: - Currency Config (static colors and metadata — not mock data)

enum CurrencyConfig {
    static func iconColor(for symbol: String) -> Color {
        switch symbol.uppercased() {
        case "BTC":  return Color(hex: "#F7931A")
        case "ETH":  return Color(hex: "#627EEA")
        case "USDT": return Color(hex: "#26A17B")
        case "LCH":  return Color(hex: "#025D60")
        case "SOL":  return Color(hex: "#9945FF")
        case "BNB":  return Color(hex: "#F3BA2F")
        default:     return Color(hex: "#025D60")
        }
    }

    struct CurrencyInfo: Identifiable {
        let id: String; let symbol: String; let name: String
        let minDeposit: Double; let minWithdrawal: Double
    }

    static let currencies: [CurrencyInfo] = [
        .init(id: "btc",  symbol: "BTC",  name: "Bitcoin",  minDeposit: 0.01, minWithdrawal: 0.01),
        .init(id: "eth",  symbol: "ETH",  name: "Ethereum", minDeposit: 0.01, minWithdrawal: 0.01),
        .init(id: "lch",  symbol: "LCH",  name: "Lachain",  minDeposit: 0.01, minWithdrawal: 0.01),
        .init(id: "sol",  symbol: "SOL",  name: "Solana",   minDeposit: 0.01, minWithdrawal: 0.01),
        .init(id: "bnb",  symbol: "BNB",  name: "BNB",      minDeposit: 0.01, minWithdrawal: 0.01),
        .init(id: "usdt", symbol: "USDT", name: "Tether",   minDeposit: 0.01, minWithdrawal: 0.01),
    ]
}
