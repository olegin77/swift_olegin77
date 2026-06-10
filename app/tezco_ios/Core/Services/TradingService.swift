import Foundation

class TradingService {
    static let shared = TradingService()
    private let apiClient = APIClient.shared
    private init() {}

    // MARK: - Wallets

    func getWallets() async throws -> PaginatedAPIResponse<TradingWalletAPI> {
        try await apiClient.requestPaginated(endpoint: .tradingWallets)
    }

    func createWallet(currency: String) async throws -> APIResponse<TradingWalletAPI> {
        let req = CreateTradingWalletRequest(currency: currency)
        return try await apiClient.request(endpoint: .tradingWallets, method: .post, body: req)
    }

    // MARK: - Deposits

    func getDeposits(page: Int = 1, limit: Int = 50) async throws -> PaginatedAPIResponse<TradingDepositAPI> {
        try await apiClient.requestPaginated(
            endpoint: .tradingDeposits,
            queryItems: [
                URLQueryItem(name: "number", value: "\(page)"),
                URLQueryItem(name: "limit",  value: "\(limit)")
            ]
        )
    }

    func createDeposit(amount: String, currency: String) async throws -> APIResponse<TradingDepositAPI> {
        let req = CreateTradingDepositRequest(amount: amount, asset: currency)
        return try await apiClient.request(endpoint: .tradingDeposits, method: .post, body: req)
    }

    // MARK: - Orders

    func getOrders(page: Int = 1, limit: Int = 50) async throws -> PaginatedAPIResponse<TradingOrderAPI> {
        try await apiClient.requestPaginated(
            endpoint: .tradingOrders,
            queryItems: [
                URLQueryItem(name: "number", value: "\(page)"),
                URLQueryItem(name: "limit",  value: "\(limit)")
            ]
        )
    }

    func createOrder(sourceAsset: String, targetAsset: String, amount: String, limitPrice: String) async throws -> APIResponse<TradingOrderAPI> {
        let req = CreateTradingOrderRequest(sourceAsset: sourceAsset, targetAsset: targetAsset, amount: amount, limitPrice: limitPrice)
        return try await apiClient.request(endpoint: .tradingOrders, method: .post, body: req)
    }

    func cancelOrder(id: String) async throws -> APIResponse<EmptyResponse> {
        try await apiClient.request(endpoint: .tradingOrder(id), method: .delete)
    }

    // MARK: - Withdrawals

    func getWithdrawals(page: Int = 1, limit: Int = 50) async throws -> PaginatedAPIResponse<TradingWithdrawalAPI> {
        try await apiClient.requestPaginated(
            endpoint: .tradingWithdrawals,
            queryItems: [
                URLQueryItem(name: "number", value: "\(page)"),
                URLQueryItem(name: "limit",  value: "\(limit)")
            ]
        )
    }

    func precalcWithdrawal(currency: String, amount: String, address: String) async throws -> APIResponse<WithdrawalPrecalcAPI> {
        let req = CreateTradingWithdrawalRequest(currency: currency, amount: amount, address: address, precalc: true)
        return try await apiClient.request(endpoint: .tradingWithdrawals, method: .post, body: req)
    }

    func createWithdrawal(currency: String, amount: String, address: String) async throws -> APIResponse<TradingWithdrawalAPI> {
        let req = CreateTradingWithdrawalRequest(currency: currency, amount: amount, address: address, precalc: nil)
        return try await apiClient.request(endpoint: .tradingWithdrawals, method: .post, body: req)
    }

    // MARK: - Currencies

    func getCurrencies() async throws -> PaginatedAPIResponse<TradingCurrencyAPI> {
        try await apiClient.requestPaginated(endpoint: .tradingCurrencies)
    }

    // MARK: - Ticker

    func getTicker(source: String, target: String) async throws -> APIResponse<[TradingTickerAPI]> {
        return try await apiClient.request(
            endpoint: .tradingTicker,
            method: .get,
            queryItems: [
                URLQueryItem(name: "source", value: source),
                URLQueryItem(name: "target", value: target)
            ]
        )
    }

    // MARK: - Candles

    /// - source: quote currency (e.g. "USDT") → sent as filter[source]
    /// - target: base coin (e.g. "BTC")       → sent as filter[target]
    func getCandles(source: String, target: String, bar: String = "5m", limit: Int = 15) async throws -> APIResponse<[CandleDataWrapperAPI]> {
        return try await apiClient.request(
            endpoint: .tradingCandles,
            method: .get,
            queryItems: [
                URLQueryItem(name: "source", value: source),
                URLQueryItem(name: "target", value: target),
                URLQueryItem(name: "bar",    value: bar),
                URLQueryItem(name: "limit",  value: "\(limit)")
            ]
        )
    }
}
