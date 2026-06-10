import Foundation
import Combine

@MainActor
final class TradingViewModel: BaseViewModel {

    @MainActor
    deinit {
        // Ensure we execute on the main actor to match BaseViewModel's actor isolation
        priceRefreshTask?.cancel()
    }

    // MARK: - Wallets
    @Published var wallets: [TradingWalletAPI] = []
    @Published var isLoadingWallets = false
    @Published var walletError: String?

    var hasWallet: Bool { !wallets.isEmpty }

    /// All balances across all wallets (one wallet can have multiple assets).
    var allBalances: [TradingWalletBalanceAPI] {
        wallets.flatMap { $0.balances ?? [] }
    }

    /// Available (unlocked) balance for the given asset symbol.
    func availableBalance(for asset: String) -> Double {
        allBalances
            .filter { $0.assetDisplay.uppercased() == asset.uppercased() }
            .reduce(0) { $0 + ((Double($1.amount ?? "0") ?? 0) - (Double($1.locked ?? "0") ?? 0)) }
    }

    // MARK: - TRON Balance (from main account)
    @Published var tronBalance: Double = 0
    @Published var isLoadingTronBalance = false

    // MARK: - Deposits
    @Published var deposits: [TradingDepositAPI] = []
    @Published var isLoadingDeposits = false
    @Published var isSubmittingDeposit = false

    // MARK: - Orders
    @Published var orders: [TradingOrderAPI] = []
    @Published var isLoadingOrders = false
    @Published var isSubmittingOrder = false

    // MARK: - Withdrawals
    @Published var withdrawals: [TradingWithdrawalAPI] = []
    @Published var isLoadingWithdrawals = false
    @Published var isSubmittingWithdrawal = false
    @Published var withdrawalPrecalc: WithdrawalPrecalcAPI?
    @Published var isLoadingPrecalc = false

    // MARK: - Currencies / Price Dashboard
    @Published var currencies: [TradingCurrencyAPI] = []
    @Published var isLoadingCurrencies = false
    private var priceRefreshTask: Task<Void, Never>?

    // MARK: - Ticker
    @Published var ticker: TradingTickerAPI?
    @Published var isLoadingTicker = false

    var tickerPriceChange: Double? {
        guard let t = ticker,
              let last = Double(t.last ?? ""),
              let open = Double(t.open24h ?? ""),
              open > 0 else { return nil }
        return ((last - open) / open) * 100
    }

    // MARK: - Candles
    @Published var candles: [CandleBar] = []
    @Published var isLoadingCandles = false
    @Published var candleError: String?
    @Published var candleSource = "USDT" // quote currency → filter[source]
    @Published var candleTarget = "BTC"  // base coin      → filter[target]
    @Published var candleInterval: CandleBarInterval = .fiveMin

    /// Available base coins to chart (everything except the quote currency).
    var candleSources: [String] {
        let coins = currencies.map { $0.ccy }.filter { $0.uppercased() != "USDT" }
        return coins.isEmpty ? ["BTC", "ETH", "SOL", "BNB"] : Array(coins.prefix(6))
    }

    var candleLastPrice: Double? { candles.last?.close }

    var candlePriceChange: Double? {
        guard let first = candles.first?.open, let last = candles.last?.close, first > 0 else { return nil }
        return ((last - first) / first) * 100
    }

    // MARK: - Fund wallet sheet (shown right after wallet creation)
    @Published var showFundSheet = false
    @Published var newlyCreatedWallet: TradingWalletAPI?

    private var accountId: String? {
        StorageService.shared.accountId ?? AppState.shared.accountId
    }

    // MARK: - Initial Load

    override func onAppear() {
        Task { await loadAll() }
    }

    private func loadAll() async {
        async let w = loadWallets()
        async let b = loadTronBalance()
        async let d = loadDeposits()
        async let o = loadOrders()
        async let r = loadWithdrawals()
        async let c = loadCurrencies()
        _ = await (w, b, d, o, r, c)
        // Pick first available base coin for the chart
        if let firstCoin = candleSources.first {
            candleTarget = firstCoin
        }
        async let candles = loadCandles()
        async let ticker = loadTicker()
        _ = await (candles, ticker)
        startPriceRefresh()
    }

    func startPriceRefresh() {
        priceRefreshTask?.cancel()
        priceRefreshTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 30_000_000_000)
                guard !Task.isCancelled else { return }
                await self?.loadCurrencies()
                await self?.loadTicker()
            }
        }
    }

    func stopPriceRefresh() {
        priceRefreshTask?.cancel()
        priceRefreshTask = nil
    }

    // MARK: - Wallets

    func loadWallets() async {
        isLoadingWallets = true
        walletError = nil
        do {
            let resp = try await TradingService.shared.getWallets()
            wallets = resp.data ?? []
        } catch {
            walletError = error.localizedDescription
            if let apiError = error as? APIError {
                TelegramErrorTracker.shared.trackAPIError(apiError, endpoint: APIEndpoint.tradingWallets.fullURL, method: "GET")
            } else {
                TelegramErrorTracker.shared.track(error, context: "TradingViewModel.loadWallets")
            }
        }
        isLoadingWallets = false
    }

    func createWallet(currency: String) async {
        guard !hasWallet else { return }
        _ = await runWithState {
            let resp = try await TradingService.shared.createWallet(currency: currency)
            if let wallet = resp.data {
                self.wallets = [wallet]
                self.newlyCreatedWallet = wallet
                self.showFundSheet = true
            }
        }
    }

    // MARK: - TRON Balance

    func loadTronBalance() async {
        guard let accountId else { return }
        isLoadingTronBalance = true
        do {
            let resp = try await AccountService.shared.getAccountBalance(accountId: accountId)
            tronBalance = resp.data?.balance ?? 0
        } catch {
            if APIConfig.debug { print("⚠️ [Trading] Failed to load TRON balance: \(error)") }
            if let apiError = error as? APIError {
                TelegramErrorTracker.shared.trackAPIError(apiError, endpoint: APIEndpoint.accountBalance(accountId ?? "").fullURL, method: "GET")
            } else {
                TelegramErrorTracker.shared.track(error, context: "TradingViewModel.loadTronBalance")
            }
        }
        isLoadingTronBalance = false
    }

    // MARK: - Deposits

    func loadDeposits() async {
        isLoadingDeposits = true
        do {
            let resp = try await TradingService.shared.getDeposits()
            deposits = resp.data ?? []
        } catch {
            if APIConfig.debug { print("⚠️ [Trading] Failed to load deposits: \(error)") }
            if let apiError = error as? APIError {
                TelegramErrorTracker.shared.trackAPIError(apiError, endpoint: APIEndpoint.tradingDeposits.fullURL, method: "GET")
            } else {
                TelegramErrorTracker.shared.track(error, context: "TradingViewModel.loadDeposits")
            }
        }
        isLoadingDeposits = false
    }

    /// Returns false if amount exceeds TRON balance.
    func createDeposit(amount: Double, currency: String) async -> Bool {
        guard amount > 0, amount <= tronBalance else { return false }
        isSubmittingDeposit = true
        defer { isSubmittingDeposit = false }
        do {
            let resp = try await TradingService.shared.createDeposit(
                amount: String(amount),
                currency: currency
            )
            if let dep = resp.data {
                deposits.insert(dep, at: 0)
                tronBalance -= amount
                return true
            }
        } catch {
            errorMessage = error.localizedDescription
            if let apiError = error as? APIError {
                TelegramErrorTracker.shared.trackAPIError(apiError, endpoint: APIEndpoint.tradingDeposits.fullURL, method: "POST")
            } else {
                TelegramErrorTracker.shared.track(error, context: "TradingViewModel.createDeposit")
            }
        }
        return false
    }

    // MARK: - Orders

    func loadOrders() async {
        isLoadingOrders = true
        do {
            let resp = try await TradingService.shared.getOrders()
            orders = resp.data ?? []
        } catch {
            if APIConfig.debug { print("⚠️ [Trading] Failed to load orders: \(error)") }
            if let apiError = error as? APIError {
                TelegramErrorTracker.shared.trackAPIError(apiError, endpoint: APIEndpoint.tradingOrders.fullURL, method: "GET")
            } else {
                TelegramErrorTracker.shared.track(error, context: "TradingViewModel.loadOrders")
            }
        }
        isLoadingOrders = false
    }

    func createOrder(sourceAsset: String, targetAsset: String, amount: Double, limitPrice: Double) async {
        guard amount <= availableBalance(for: sourceAsset) else {
            errorMessage = "trading.orders.insufficient_balance".localized
            return
        }
        isSubmittingOrder = true
        defer { isSubmittingOrder = false }
        do {
            let resp = try await TradingService.shared.createOrder(
                sourceAsset: sourceAsset,
                targetAsset: targetAsset,
                amount: String(amount),
                limitPrice: String(limitPrice)
            )
            if let order = resp.data { orders.insert(order, at: 0) }
        } catch {
            errorMessage = error.localizedDescription
            if let apiError = error as? APIError {
                TelegramErrorTracker.shared.trackAPIError(apiError, endpoint: APIEndpoint.tradingOrders.fullURL, method: "POST")
            } else {
                TelegramErrorTracker.shared.track(error, context: "TradingViewModel.createOrder")
            }
        }
    }

    func cancelOrder(id: String) async {
        do {
            _ = try await TradingService.shared.cancelOrder(id: id)
            orders.removeAll { $0.id == id }
            await loadOrders()
        } catch {
            errorMessage = error.localizedDescription
            if let apiError = error as? APIError {
                TelegramErrorTracker.shared.trackAPIError(apiError, endpoint: APIEndpoint.tradingOrder(id).fullURL, method: "DELETE")
            } else {
                TelegramErrorTracker.shared.track(error, context: "TradingViewModel.cancelOrder")
            }
        }
    }

    // MARK: - Currencies

    func loadCurrencies() async {
        isLoadingCurrencies = currencies.isEmpty  // only show loader on first load
        do {
            let resp = try await TradingService.shared.getCurrencies()
            currencies = resp.data ?? []
        } catch {
            if APIConfig.debug { print("⚠️ [Trading] Failed to load currencies: \(error)") }
            if let apiError = error as? APIError {
                TelegramErrorTracker.shared.trackAPIError(apiError, endpoint: APIEndpoint.tradingCurrencies.fullURL, method: "GET")
            } else {
                TelegramErrorTracker.shared.track(error, context: "TradingViewModel.loadCurrencies")
            }
        }
        isLoadingCurrencies = false
    }

    // MARK: - Withdrawals

    func loadWithdrawals() async {
        isLoadingWithdrawals = true
        do {
            let resp = try await TradingService.shared.getWithdrawals()
            withdrawals = resp.data ?? []
        } catch {
            if APIConfig.debug { print("⚠️ [Trading] Failed to load withdrawals: \(error)") }
            if let apiError = error as? APIError {
                TelegramErrorTracker.shared.trackAPIError(apiError, endpoint: APIEndpoint.tradingWithdrawals.fullURL, method: "GET")
            } else {
                TelegramErrorTracker.shared.track(error, context: "TradingViewModel.loadWithdrawals")
            }
        }
        isLoadingWithdrawals = false
    }

    func precalcWithdrawal(currency: String, amount: Double, address: String) async -> Bool {
        isLoadingPrecalc = true
        defer { isLoadingPrecalc = false }
        do {
            let resp = try await TradingService.shared.precalcWithdrawal(
                currency: currency,
                amount: String(amount),
                address: address
            )
            withdrawalPrecalc = resp.data
            return resp.data != nil
        } catch {
            errorMessage = error.localizedDescription
            if let apiError = error as? APIError {
                TelegramErrorTracker.shared.trackAPIError(apiError, endpoint: APIEndpoint.tradingWithdrawals.fullURL, method: "POST")
            } else {
                TelegramErrorTracker.shared.track(error, context: "TradingViewModel.precalcWithdrawal")
            }
            return false
        }
    }

    func createWithdrawal(currency: String, amount: Double, address: String) async {
        isSubmittingWithdrawal = true
        defer { isSubmittingWithdrawal = false }
        do {
            let resp = try await TradingService.shared.createWithdrawal(
                currency: currency,
                amount: String(amount),
                address: address
            )
            if let wd = resp.data { withdrawals.insert(wd, at: 0) }
        } catch {
            errorMessage = error.localizedDescription
            if let apiError = error as? APIError {
                TelegramErrorTracker.shared.trackAPIError(apiError, endpoint: APIEndpoint.tradingWithdrawals.fullURL, method: "POST")
            } else {
                TelegramErrorTracker.shared.track(error, context: "TradingViewModel.createWithdrawal")
            }
        }
    }

    // MARK: - Candles

    func loadCandles() async {
        isLoadingCandles = true
        candleError = nil
        do {
            let resp = try await TradingService.shared.getCandles(
                source: candleSource,  // quote = USDT → filter[source]
                target: candleTarget,  // coin  = BTC  → filter[target]
                bar: candleInterval.rawValue
            )
            let raw = resp.data?.first?.data ?? []
            let parsed = raw.compactMap { CandleBar($0) }.sorted { $0.timestamp < $1.timestamp }
            if APIConfig.debug {
                print("📊 [Candles] \(candleTarget)/\(candleSource) \(candleInterval.rawValue): \(raw.count) raw → \(parsed.count) parsed")
            }
            candles = parsed
            if parsed.isEmpty { candleError = "No candle data returned for \(candleTarget)/\(candleSource)" }
        } catch {
            candleError = error.localizedDescription
            if APIConfig.debug { print("⚠️ [Trading] Candles load failed: \(error)") }
        }
        isLoadingCandles = false
    }

    func loadTicker() async {
        isLoadingTicker = true
        do {
            let resp = try await TradingService.shared.getTicker(
                source: candleSource,
                target: candleTarget
            )
            ticker = resp.data?.first
        } catch {
            if APIConfig.debug { print("⚠️ [Trading] Ticker load failed: \(error)") }
        }
        isLoadingTicker = false
    }

    func changeCandleInterval(_ interval: CandleBarInterval) {
        candleInterval = interval
        Task { await loadCandles() }
    }

    func changeCandlePair(source: String) {
        candleTarget = source  // user picks the base coin; quote stays USDT
        Task {
            async let c = loadCandles()
            async let t = loadTicker()
            _ = await (c, t)
        }
    }

    func changePair(source: String, target: String) {
        candleSource = source
        candleTarget = target
        Task {
            async let c = loadCandles()
            async let t = loadTicker()
            _ = await (c, t)
        }
    }
}
