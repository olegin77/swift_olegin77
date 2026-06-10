//
//  HomeViewModel.swift
//  tezco_ios
//
//  Clean MVVM: ViewModel for Home screen. Holds state and business logic.
//

import Foundation
import UIKit
import Combine

@MainActor
final class HomeViewModel: BaseViewModel {

    @Published var usdtAmount: String = "10.000"
    @Published var showCardBalances = true
    @Published var accountBalance: AccountBalance?
    @Published var isLoadingBalance = false
    @Published var exchangeRate: Double?
    @Published var isRateLoading = true
    @Published var maskedTronAddress: String?
    @Published private(set) var tronAddress: String?
    @Published var copied = false
    /// Mock cards shown on Home and My Cards (same data).
    @Published var cards: [Card] = HomeViewModel.mockCards

    private static let mockCards: [Card] = [
        Card(
            id: UUID(),
            bankName: "Visa Premium",
            cardNumber: "•••• •••• •••• 4521",
            balanceAmount: "1 250.00",
            currency: "USD",
            expiryDate: "01/27",
            network: .visa
        ),
        Card(
            id: UUID(),
            bankName: "Mastercard",
            cardNumber: "•••• •••• •••• 8834",
            balanceAmount: "540.50",
            currency: "USD",
            expiryDate: "05/28",
            network: .mastercard
        )
    ]

    private var accountId: String? {
        AppState.shared.accountId ?? StorageService.shared.accountId
    }

    override func onAppear() {
        loadInitialData()
    }

    override func load() async {
        await loadAccountBalance()
        await fetchTronAddress()
        await loadExchangeRate()
    }

    func loadInitialData() {
        Task {
            await load()
        }
    }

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

    var kycProvided: Bool {
        AppState.shared.kycProvided
    }

    /// User display name from profile (firstName + lastName), nil if no profile.
    var displayName: String? {
        guard let profile = AppState.shared.userProfile else { return nil }
        let parts = [profile.firstName ?? "", profile.lastName ?? ""].filter { !$0.isEmpty }
        return parts.isEmpty ? nil : parts.joined(separator: " ")
    }

    // MARK: - Private

    private func loadAccountBalance() async {
        guard let accountId = accountId else { return }
        isLoadingBalance = true
        do {
            let response = try await AccountService.shared.getAccountBalance(accountId: accountId)
            accountBalance = response.data
        } catch APIError.accountNotActivated {
            // Expected before activation — no alert
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoadingBalance = false
    }

    private func fetchTronAddress() async {
        if let existing = StorageService.shared.tronDepositAddress {
            tronAddress = existing
            maskedTronAddress = AddressHelper.maskTronAddress(existing)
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
            // Non-fatal; address optional
        }
    }

    private func loadExchangeRate() async {
        isRateLoading = true
        do {
            let url = URL(string: "https://api.stage.locktonhub.com/integrations/api-gateway-svc/exchange-rates")!
            let (data, _) = try await URLSession.shared.data(from: url)
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            if let saleValue = json?["data"] as? [String: Any],
               let attributes = saleValue["attributes"] as? [String: Any],
               let rateString = attributes["sale_value"] as? String,
               let rate = Double(rateString) {
                exchangeRate = rate
            }
        } catch {
            exchangeRate = nil
        }
        isRateLoading = false
    }
}
