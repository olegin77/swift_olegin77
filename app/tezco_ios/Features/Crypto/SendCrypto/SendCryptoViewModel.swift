//
//  SendCryptoViewModel.swift
//  tezco_ios
//
//  Clean MVVM: ViewModel for Send Crypto screen.
//

import Foundation
import UIKit
import Combine

@MainActor
final class SendCryptoViewModel: BaseViewModel {

    enum ReceiverType: String, CaseIterable, Identifiable {
        case tron
        case card

        var id: String { rawValue }

        var title: String {
            switch self {
            case .tron: return "sendCrypto.sendToTron".localized
            case .card: return "sendCrypto.sendToCard".localized
            }
        }
    }

    enum PaymentPurpose: String, CaseIterable, Identifiable {
        case familySupport = "FAMILY_SUPPORT"
        case friendsSupport = "FRIENDS_SUPPORT"
        case debtRepayment = "DEBT_REPAYMENT"
        case rentPayment = "RENT_PAYMENT"
        case gift = "GIFT"
        case servicePayment = "SERVICE_PAYMENT"
        case charity = "CHARITY"

        var id: String { rawValue }

        var title: String {
            "sendCrypto.purposes.\(rawValue)".localized
        }
    }

    // MARK: - State

    @Published var tronAddress: String?
    @Published var maskedTronAddress: String?
    @Published var accountBalance: AccountBalance?
    @Published var isLoadingBalance = false

    @Published var receiverType: ReceiverType?
    @Published var showReceiverTypeSheet = false
    @Published var showPurposeSheet = false

    @Published var recipientAddress = ""
    @Published var cardNumber = ""
    @Published var expiryMonth: Int = Calendar.current.component(.month, from: Date())
    @Published var expiryYear: Int = Calendar.current.component(.year, from: Date())
    @Published var amount = ""
    @Published var purpose: PaymentPurpose?
    @Published var copied = false

    @Published var errors: (recipient: String, cardNumber: String, expiry: String, amount: String, purpose: String) = ("", "", "", "", "")

    var expiryDisplayText: String {
        String(format: "%02d/%02d", expiryMonth, expiryYear % 100)
    }
    var expiryMMYY: String {
        String(format: "%02d%02d", expiryMonth, expiryYear % 100)
    }

    @Published var isSubmitting = false
    @Published var showError = false
    @Published var showSuccess = false

    // MARK: - Dependencies

    private let storage = StorageService.shared
    private let accountService = AccountService.shared
    private let paymentService = PaymentService.shared
    private let withdrawalService = WithdrawalService.shared

    // MARK: - Lifecycle

    override func onAppear() {
        loadInitial()
    }

    // MARK: - Public API (called from View)

    func openReceiverTypeSheet() {
        showReceiverTypeSheet = true
    }

    func openPurposeSheet() {
        showPurposeSheet = true
    }

    func selectReceiverType(_ type: ReceiverType) {
        receiverType = type
        recipientAddress = ""
        cardNumber = ""
        expiryMonth = Calendar.current.component(.month, from: Date())
        expiryYear = Calendar.current.component(.year, from: Date())
        purpose = nil
        errors = ("", "", "", "", "")
    }

    func selectPurpose(_ p: PaymentPurpose) {
        purpose = p
        errors.purpose = ""
    }

    /// Validates and formats the amount field in real time.
    func validateAmountField() {
        guard !amount.isEmpty else { errors.amount = ""; return }
        guard let value = Double(amount), value > 0 else {
            errors.amount = "sendCrypto.errors.amountRequired".localized
            return
        }
        errors.amount = ""
    }

    func handleScannedCard(_ raw: String) {
        let digits = raw.filter(\.isNumber)
        _ = formatCardInput(digits)
    }

    /// Apply card format (used as CustomInput formatWhileTyping). Returns formatted string.
    func formatCardInput(_ value: String) -> String {
        let digits = CardFormatter.parse(value)
        cardNumber = CardFormatter.format(digits: digits)
        let cardError = validateCardVendorOrRequired(cardNumber)
        errors = (errors.recipient, cardError, errors.expiry, errors.amount, errors.purpose)
        return cardNumber
    }

    func handleCopyAddress() {
        guard let tronAddress else { return }
        UIPasteboard.general.string = tronAddress
        copied = true
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            copied = false
        }
    }

    func handleContinue() async {
        let amt = Double(amount.replacingOccurrences(of: ",", with: "."))
        let amountError: String = {
            guard let amt else { return "sendCrypto.errors.amountRequired".localized }
            return amt > 0 ? "" : "sendCrypto.errors.amountRequired".localized
        }()

        var recipientError = ""
        var cardError = ""
        var expiryError = ""
        var purposeError = ""

        if receiverType == .tron {
            recipientError = validateRecipientAddress(recipientAddress)
            if purpose == nil {
                purposeError = "sendCrypto.errors.purposeRequired".localized
            }
        } else if receiverType == .card {
            cardError = validateCardVendorOrRequired(cardNumber)
            expiryError = validateExpiryDate(expiryMonth: expiryMonth, year: expiryYear)
        } else {
            errorMessage = "sendCrypto.selectReceiverType".localized
            showError = true
            return
        }

        if !amountError.isEmpty || !recipientError.isEmpty || !cardError.isEmpty || !expiryError.isEmpty || !purposeError.isEmpty {
            errors = (recipientError, cardError, expiryError, amountError, purposeError)
            return
        }

        if let balance = accountBalance?.balance, let amt, amt > balance {
            errors.amount = "sendCrypto.errors.insufficientBalance".localized
            return
        }

        guard let amt else { return }
        let formattedAmount = String(format: "%.6f", amt)

        do {
            isSubmitting = true

            if receiverType == .tron {
                guard let purpose else { return }
                _ = try await paymentService.createPayment(
                    receiverTronAddress: recipientAddress.trimmingCharacters(in: .whitespacesAndNewlines),
                    amount: formattedAmount,
                    purpose: purpose.rawValue
                )
            } else {
                let cleanedCard = cardNumber.replacingOccurrences(of: " ", with: "")
                let cardType = getCardType(cleanedCard) ?? ""
                let exp = expiryMMYY

                let request = CreateWithdrawalRequest(
                    paymentMethod: "cards",
                    paymentInfo: TransferPaymentInfo(
                        cardNumber: cleanedCard,
                        cardType: cardType,
                        expirationDate: exp,
                        tronAddress: nil,
                        firstName: "string",
                        lastName: "string",
                        middleName: "string",
                        birthDate: "01.01.2000",
                        passportNumber: "string",
                        passportSeries: "string",
                        passportValidTo: "01.01.2030"
                    ),
                    amount: formattedAmount
                )

                _ = try await withdrawalService.createWithdrawal(request)
            }

            if let accountId = storage.accountId {
                accountService.invalidateBalanceCache(accountId: accountId)
            }
            isSubmitting = false
            showSuccess = true
        } catch {
            isSubmitting = false
            if let apiError = error as? APIError {
                switch apiError {
                case .httpError(_, let serverMessage?) where !serverMessage.isEmpty:
                    errorMessage = serverMessage
                case .httpError(let code, _) where (400...499).contains(code):
                    errorMessage = "sendCrypto.errors.invalidRecipient".localized
                case .networkError:
                    errorMessage = "sendCrypto.errors.networkError".localized
                case .timeout:
                    errorMessage = "sendCrypto.errors.networkError".localized
                default:
                    errorMessage = "sendCrypto.errors.sendFailed".localized
                }
            } else {
                errorMessage = "sendCrypto.errors.sendFailed".localized
            }
            showError = true
        }
    }

    // MARK: - Private

    private func loadInitial() {
        if let address = storage.tronDepositAddress {
            tronAddress = address
            maskedTronAddress = maskTronAddress(address)
        }
        Task { await loadBalance() }
    }

    private func loadBalance() async {
        guard let accountId = storage.accountId else { return }
        isLoadingBalance = true
        do {
            let response = try await accountService.getAccountBalance(accountId: accountId)
            accountBalance = response.data
        } catch {
            // Non-fatal
        }
        isLoadingBalance = false
    }

    private func validateRecipientAddress(_ address: String) -> String {
        let trimmed = address.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return "sendCrypto.errors.recipientRequired".localized }
        let base58 = CharacterSet(charactersIn: "123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz")
        if trimmed.count != 34 || !trimmed.hasPrefix("T") || trimmed.unicodeScalars.contains(where: { !base58.contains($0) }) {
            return "sendCrypto.errors.invalidAddress".localized
        }
        if let tronAddress, trimmed == tronAddress { return "sendCrypto.errors.sameAddress".localized }
        return ""
    }

    private func validateCardVendorOrRequired(_ number: String) -> String {
        return CardValidationHelper.validateCardNumber(number, required: true, checkLength: false)
    }

    private func validateExpiryDate(expiryMonth month: Int, year: Int) -> String {
        let date = String(format: "%02d/%02d", month, year % 100)
        return CardValidationHelper.validateExpiryDate(date, required: true)
    }

    private func getCardType(_ cardNum: String) -> String? {
        return CardValidationHelper.getCardType(cardNum)
    }

    private func maskTronAddress(_ address: String) -> String {
        guard address.count > 10 else { return address }
        return "\(address.prefix(6))...\(address.suffix(4))"
    }
}
