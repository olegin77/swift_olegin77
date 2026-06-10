import Foundation

// MARK: - Response Models

struct TradingWalletBalanceAPI: Codable, Identifiable {
    let id: String
    let balanceId: String?
    let amount: String?
    let asset: String?
    let locked: String?
    let createdAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case balanceId = "balance_id"
        case amount, asset, locked
        case createdAt = "created_at"
    }

    /// Strips the "is" prefix used in Stellar assets (e.g. "isUSDT" → "USDT").
    var assetDisplay: String {
        let a = asset ?? ""
        return a.hasPrefix("is") ? String(a.dropFirst(2)) : a
    }
}

struct TradingWalletAPI: Codable, Identifiable {
    let id: String
    let accountId: String?
    let createdAt: String?
    let balances: [TradingWalletBalanceAPI]?

    enum CodingKeys: String, CodingKey {
        case id
        case accountId = "account_id"
        case createdAt = "created_at"
        case balances
    }

    // MARK: Convenience computed properties (used by views)

    var currency: String {
        balances?.first?.assetDisplay ?? "USDT"
    }

    var balance: Double? {
        Double(balances?.first?.amount ?? "")
    }

    var available: Double? {
        guard let bal = balances?.first,
              let amount = Double(bal.amount ?? "0"),
              let locked = Double(bal.locked ?? "0") else { return nil }
        return amount - locked
    }

    var locked: Double? {
        Double(balances?.first?.locked ?? "")
    }
}

struct TradingDepositAPI: Codable, Identifiable {
    let id: String
    let accountId: String?
    let amount: String?
    let asset: String?
    let depositAddress: String?
    let status: String?
    let statusTranslate: String?
    let statusDescription: String?
    let requestId: String?
    let createdAt: String?
    let updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case accountId      = "account_id"
        case amount, asset
        case depositAddress = "deposit_address"
        case status
        case statusTranslate    = "status_translate"
        case statusDescription  = "status_description"
        case requestId          = "request_id"
        case createdAt          = "created_at"
        case updatedAt          = "updated_at"
    }

    /// Display name for the asset (e.g. "USDT").
    var currency: String { asset ?? "USDT" }
}

struct TradingOrderAPI: Codable, Identifiable {
    let id: String
    let accountId: String?
    let amount: String?
    let sourceAsset: String?
    let targetAsset: String?
    let status: String?
    let statusTranslate: String?
    let statusDescription: String?
    let statusCode: Int?
    let resultingAmount: String?
    let resultingPrice: String?
    let limitPrice: String?
    let cancelReason: String?
    let cancelCode: String?
    let createdAt: String?
    let updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case accountId          = "account_id"
        case amount
        case sourceAsset        = "source_asset"
        case targetAsset        = "target_asset"
        case status
        case statusTranslate    = "status_translate"
        case statusDescription  = "status_description"
        case statusCode         = "status_code"
        case resultingAmount    = "resulting_amount"
        case resultingPrice     = "resulting_price"
        case limitPrice         = "limit_price"
        case cancelReason       = "cancel_reason"
        case cancelCode         = "cancel_code"
        case createdAt          = "created_at"
        case updatedAt          = "updated_at"
    }

    /// e.g. "BTC/USDT"
    var pair: String {
        let src = sourceAsset ?? ""
        let tgt = targetAsset ?? ""
        if src.isEmpty && tgt.isEmpty { return "—" }
        return "\(tgt)/\(src)"
    }
}

struct TradingWithdrawalAPI: Codable, Identifiable {
    let id: String
    let currency: String?
    let amount: String?
    let address: String?
    let status: String?
    let createdAt: String?

    enum CodingKeys: String, CodingKey {
        case id, currency, amount, address, status
        case createdAt = "created_at"
    }
}

struct TradingCurrencyAPI: Codable, Identifiable {
    let ccy: String
    let chain: String?
    let name: String?
    let minFee: String?
    let minWd: String?
    let canDep: Bool?
    let canWd: Bool?

    var id: String { ccy + (chain ?? "") }
    var symbol: String { ccy }

    enum CodingKeys: String, CodingKey {
        case ccy, chain, name
        case minFee = "minFee"
        case minWd  = "minWd"
        case canDep, canWd
    }
}

// MARK: - Ticker

struct TradingTickerAPI: Codable {
    let askPx: String?
    let askSz: String?
    let bidPx: String?
    let bidSz: String?
    let high24h: String?
    let instId: String?
    let last: String?
    let low24h: String?
    let open24h: String?
    let vol24h: String?
    let volCcy24h: String?
    let ts: String?
}

// MARK: - Candles

struct CandleDataWrapperAPI: Codable {
    let data: [[String]]
}

// MARK: - Request Models

struct GetCandlesRequest: Codable {
    let source: String
    let target: String
    let bar: String
    let limit: Int
}

struct CreateTradingWalletRequest: Codable {
    let currency: String
}

struct CreateTradingDepositRequest: Codable {
    let amount: String
    let asset: String
}

struct CreateTradingOrderRequest: Codable {
    let sourceAsset: String
    let targetAsset: String
    let amount: String
    let limitPrice: String

    enum CodingKeys: String, CodingKey {
        case sourceAsset = "source_asset"
        case targetAsset = "target_asset"
        case amount
        case limitPrice  = "limit_price"
    }
}

struct CreateTradingWithdrawalRequest: Codable {
    let currency: String
    let amount: String
    let address: String
    let precalc: Bool?
}

struct WithdrawalPrecalcAPI: Codable {
    let amount: String?
    let fixedFee: String?
    let percentageFee: String?
    let total: String?

    enum CodingKeys: String, CodingKey {
        case amount
        case fixedFee       = "fixed_fee"
        case percentageFee  = "percentage_fee"
        case total
    }
}
