import Foundation
import Combine

private let mockCards: [Card] = [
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

@MainActor
final class MyCardsViewModel: BaseViewModel {

    @Published var accountBalance: AccountBalance?
    @Published var maskedTronAddress: String?
    @Published var isLoadingBalance = false
    @Published var cards: [Card] = mockCards

    private var accountId: String? {
        AppState.shared.accountId ?? StorageService.shared.accountId
    }

    private let tronWalletId = UUID()

    var tronWallet: Wallet? {
        guard let masked = maskedTronAddress else { return nil }
        let balanceText: String
        if let bal = accountBalance {
            balanceText = "\(bal.balanceString) \(bal.asset)"
        } else {
            balanceText = "0.00 USDT"
        }
        return Wallet(
            id: tronWalletId,
            name: "home.tronWallet".localized,
            number: masked,
            balance: balanceText
        )
    }

    override func onAppear() {
        Task { await load() }
    }

    override func load() async {
        await loadAccountBalance()
        await fetchTronAddress()
    }

    private func loadAccountBalance() async {
        guard let accountId = accountId else { return }
        isLoadingBalance = true
        do {
            let response = try await AccountService.shared.getAccountBalance(accountId: accountId)
            accountBalance = response.data
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoadingBalance = false
    }

    private func fetchTronAddress() async {
        if let existing = StorageService.shared.tronDepositAddress {
            maskedTronAddress = AddressHelper.maskTronAddress(existing)
            return
        }
        do {
            let response = try await DepositService.shared.createTronDeposit(amount: "0.5")
            if let data = response.data {
                let address = data.tronDepositAddress
                maskedTronAddress = AddressHelper.maskTronAddress(address)
                StorageService.shared.tronDepositAddress = address
            }
        } catch {
            // Non-fatal
        }
    }
}
