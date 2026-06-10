//
//  ExchangeViewModel.swift
//  tezco_ios
//
//  MVVM: ViewModel for the Exchange (Crypto) tab. Holds state and business logic.
//

import Foundation
import UIKit
import Combine

@MainActor
final class ExchangeViewModel: BaseViewModel {

    // MARK: - Balance & address

    @Published var accountBalance: AccountBalance?
    @Published var isLoadingBalance = false
    @Published var balanceLoadFailed = false
    @Published var balanceErrorText: String?
    @Published var maskedTronAddress: String?
    @Published private(set) var tronAddress: String?
    @Published var copied = false

    // MARK: - History

    @Published var historyFilter: CryptoHistoryFilter = .all
    @Published var searchText = ""
    @Published var isLoadingHistory = false
    @Published var deposits: [DepositItem] = []
    @Published var payments: [PaymentItem] = []
    @Published var withdrawals: [WithdrawalItem] = []
    @Published var transfers: [TransferHistoryItem] = []
    @Published var selectedHistoryItem: CryptoHistoryItem?

    // MARK: - Navigation (View binds to these)

    @Published var showBuy = false
    @Published var showSwap = false
    @Published var showSend = false
    @Published var showInvest = false
    @Published var showTrading = false
    @Published var showFullHistory = false
    @Published var showQRScan = false

    // MARK: - Dependencies (replace with DI later if needed)

    private var accountId: String? {
        StorageService.shared.accountId ?? AppState.shared.accountId
    }

    /// If true, initial data has already been loaded; we skip reload on subsequent tab appearances.
    private var didLoadInitial = false

    /// Call when Crypto tab is selected. Loads balance + history + TRON address only the first time.
    func loadInitialIfNeeded() {
        guard !didLoadInitial else { return }
        didLoadInitial = true
        loadInitialData()
    }

    // MARK: - Outputs (derived)

    var historyItems: [CryptoHistoryItem] {
        var all: [CryptoHistoryItem] = []
        all.reserveCapacity(deposits.count + payments.count + withdrawals.count + transfers.count)

        all.append(contentsOf: deposits.map {
            CryptoHistoryItem(
                id: $0.id,
                type: .deposit,
                amount: $0.amount,
                status: $0.status,
                statusDescription: $0.statusDescription,
                createdAtRaw: $0.createdAt,
                depositPaymentMethod: nil,
                withdrawalPaymentMethod: nil
            )
        })
        all.append(contentsOf: payments.map {
            CryptoHistoryItem(
                id: $0.id,
                type: .payment,
                amount: $0.amount,
                status: $0.status,
                statusDescription: $0.statusDescription,
                createdAtRaw: $0.externalCreatedAt ?? $0.createdAt,
                depositPaymentMethod: nil,
                withdrawalPaymentMethod: nil
            )
        })
        all.append(contentsOf: withdrawals.map {
            CryptoHistoryItem(
                id: $0.id,
                type: .withdrawal,
                amount: $0.amount,
                status: $0.status,
                statusDescription: $0.statusDescription,
                createdAtRaw: $0.externalCreatedAt ?? $0.createdAt,
                depositPaymentMethod: nil,
                withdrawalPaymentMethod: nil
            )
        })
        all.append(contentsOf: transfers.map {
            CryptoHistoryItem(
                id: $0.id,
                type: .transfer,
                amount: $0.amount,
                status: $0.status,
                statusDescription: $0.statusDescription,
                createdAtRaw: $0.externalCreatedAt ?? $0.createdAt,
                depositPaymentMethod: nil,
                withdrawalPaymentMethod: nil
            )
        })
        all.sort { $0.createdAt > $1.createdAt }

        switch historyFilter {
        case .all: return all
        case .exchanges: return all.filter { $0.type == .deposit || $0.type == .transfer }
        case .payments: return all.filter { $0.type == .payment || $0.type == .withdrawal }
        }
    }

    var assetLabel: String { accountBalance?.asset ?? "USDT" }

    // MARK: - ViewModelProtocol / BaseViewModel

    override func onAppear() {
        // Initial load is triggered from MainTabView when user first selects Crypto tab (loadInitialIfNeeded).
        // This avoids loading history while tab is in tree but hidden (opacity 0).
    }

    /// Used by pull-to-refresh. Loads balance + history (not TRON address).
    override func load() async {
        async let balanceTask = loadBalance()
        async let historyTask = loadHistory()
        _ = await (balanceTask, historyTask)
    }

    /// Full initial load: balance, TRON address, history.
    func loadInitialData() {
        Task {
            async let balanceTask = loadBalance()
            async let tronTask = loadTronAddress()
            async let historyTask = loadHistory()
            _ = await (balanceTask, tronTask, historyTask)
        }
    }

    /// Call from View's .refreshable { await viewModel.refresh() }
    func refreshData() async {
        await refresh()
    }

    func copyTronAddress() {
        guard let address = tronAddress else { return }
        UIPasteboard.general.string = address
        copied = true
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            copied = false
        }
    }

    func selectHistoryItem(_ item: CryptoHistoryItem?) {
        selectedHistoryItem = item
    }

    // MARK: - Private loaders

    private func loadBalance() async {
        guard let accountId = accountId, !accountId.isEmpty else {
            if APIConfig.debug { print("⚠️ [Balance] No accountId available") }
            return
        }
        if APIConfig.debug { print("📊 [Balance] Loading balance for accountId: \(accountId)") }

        isLoadingBalance = true
        balanceLoadFailed = false
        balanceErrorText = nil

        do {
            let response = try await AccountService.shared.getAccountBalance(accountId: accountId)
            accountBalance = response.data
            if APIConfig.debug { print("✅ [Balance] Successfully loaded balance") }
        } catch {
            if APIConfig.debug { print("❌ [Balance] Failed to load balance: \(error)") }
            balanceLoadFailed = true
            balanceErrorText = error.localizedDescription
        }
        isLoadingBalance = false
    }

    private func loadTronAddress() async {
        if let address = StorageService.shared.tronDepositAddress, !address.isEmpty {
            tronAddress = address
            maskedTronAddress = AddressHelper.maskTronAddress(address)
            return
        }
        do {
            let response = try await DepositService.shared.createTronDeposit(amount: "0.5")
            if let data = response.data {
                let address = data.tronDepositAddress
                tronAddress = address
                maskedTronAddress = AddressHelper.maskTronAddress(address)
                StorageService.shared.tronDepositAddress = address
            }
        } catch {
            if APIConfig.debug { print("⚠️ [TRON] Failed to load address: \(error)") }
        }
    }

    private func loadHistory() async {
        isLoadingHistory = true
        do {
            async let d = DepositService.shared.getDeposits()
            async let p = PaymentService.shared.getPayments()
            async let w = WithdrawalService.shared.getWithdrawals()
            async let t = TransferService.shared.getTransfers()
            let (depResp, payResp, wdResp, trResp) = try await (d, p, w, t)
            deposits = depResp.data ?? []
            payments = payResp.data ?? []
            withdrawals = wdResp.data ?? []
            transfers = trResp.data ?? []
        } catch {
            if APIConfig.debug { print("❌ [History] Failed: \(error)") }
        }
        isLoadingHistory = false
    }
}
