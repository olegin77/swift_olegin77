//
//  BuyCryptoViewModel.swift
//  tezco_ios
//
//  Clean MVVM: ViewModel for Buy Crypto screen.
//

import Foundation
import UIKit
import Combine

@MainActor
final class BuyCryptoViewModel: BaseViewModel {

    @Published var cardNumber: String = ""
    @Published var cvv: String = ""
    @Published var expiryMonth: Int = Calendar.current.component(.month, from: Date())
    @Published var expiryYear: Int = Calendar.current.component(.year, from: Date())
    @Published var amount: String = ""
    @Published var isRateLoading = true
    @Published var exchangeRate: Double?
    @Published var rateError = false
    @Published var copied = false
    @Published var maskedTronAddress: String?
    @Published var errors: (cardNumber: String, expiryDate: String, amount: String) = ("", "", "")

    var expiryDisplayText: String {
        String(format: "%02d/%02d", expiryMonth, expiryYear % 100)
    }
    var expiryMMYY: String {
        String(format: "%02d%02d", expiryMonth, expiryYear % 100)
    }
    @Published var isSubmitting = false
    @Published var depositContext: DepositPinContext?

    private let storage = StorageService.shared
    private let depositService = DepositService.shared
    let initialAmount: String?

    init(initialAmount: String? = nil) {
        self.initialAmount = initialAmount
        super.init()
    }

    override func onAppear() {
        if let initialAmount, !initialAmount.isEmpty {
            amount = initialAmount
        }
        loadTronAddress()
        Task { await loadRate() }
    }

    // MARK: - Computed Properties

    var parsedAmount: Double? {
        let numeric = Double(amount.replacingOccurrences(of: ",", with: "."))
        return numeric
    }

    var isAmountFilled: Bool {
        guard let parsedAmount else { return false }
        return parsedAmount >= 0.005 && parsedAmount <= 10000
    }

    var cleanedCard: String {
        cardNumber.replacingOccurrences(of: " ", with: "")
    }

    var isCardValidLength: Bool {
        cleanedCard.count == 16
    }

    var isCardFilled: Bool {
        isCardValidLength && validateCardNumber(cardNumber).isEmpty
    }

    var isExpiryValid: Bool {
        let error = validateExpiryDate(expiryMonth: expiryMonth, year: expiryYear)
        return error.isEmpty
    }

    var isFormFilled: Bool {
        isAmountFilled && errors.amount.isEmpty && isCardFilled && isExpiryValid && !isSubmitting
    }

    var formattedRateNumber: String? {
        guard let exchangeRate else { return nil }
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: exchangeRate))
    }

    var convertedAmountText: String? {
        guard let exchangeRate, let parsedAmount else { return nil }
        let uzs = parsedAmount * exchangeRate
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        guard let s = formatter.string(from: NSNumber(value: uzs)) else { return nil }
        return "\(s) \("buyCryptoCard.amount.currency".localized)"
    }

    var convertedAmountValue: String? {
        guard let exchangeRate, let parsedAmount else { return nil }
        let uzs = parsedAmount * exchangeRate
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: uzs))
    }

    var oneUsdText: String {
        if isRateLoading { return "buyCryptoCard.amount.rateLoading".localized }
        if rateError || exchangeRate == nil { return "buyCryptoCard.amount.rateError".localized }
        let value = (formattedRateNumber ?? "—") + " " + "buyCryptoCard.amount.currency".localized
        let template = "buyCryptoCard.amount.oneUsd".localized
        return String(format: template, value)
    }

    var rateValueText: String {
        if isRateLoading { return "buyCryptoCard.amount.rateLoading".localized }
        if rateError || exchangeRate == nil {
            return "buyCryptoCard.amount.rateError".localized
        }
        let template = "buyCryptoCard.amount.rateValue".localized
        return String(format: template, convertedAmountText ?? "—")
    }

    // MARK: - Actions

    /// Apply card format (used as CustomInput formatWhileTyping). Returns formatted string.
    func formatCardInput(_ value: String) -> String {
        let digits = CardFormatter.parse(value)
        cardNumber = CardFormatter.format(digits: digits)
        let trimmed = cardNumber.replacingOccurrences(of: " ", with: "")
        let vendorMismatch = trimmed.count >= 4 && !CardValidationHelper.isValidCardVendor(trimmed)
        errors.cardNumber = vendorMismatch ? "buyCryptoCard.errors.cardVendor".localized : ""
        return cardNumber
    }

    func handleQuickAmount(_ value: String) {
        amount = value
        errors.amount = ""
    }

    func handleAmountChange(_ value: String) {
        let normalized = value.replacingOccurrences(of: ",", with: ".")
        if normalized.isEmpty {
            amount = ""
            errors.amount = ""
            return
        }

        amount = normalized

        guard let numeric = Double(normalized) else {
            errors.amount = ""
            return
        }

        if numeric > 10000 {
            amount = "10000"
            errors.amount = "buyCryptoCard.errors.amountMax".localized
        } else if numeric < 0.005 {
            errors.amount = "buyCryptoCard.errors.amountMin".localized
        } else {
            errors.amount = ""
        }
    }

    func handleScannedCard(_ raw: String) {
        let digits = raw.filter(\.isNumber)
        _ = formatCardInput(digits)
    }

    func validateExpiry() {
        errors.expiryDate = validateExpiryDate(expiryMonth: expiryMonth, year: expiryYear)
    }

    func handleCopyRate() {
        let valueToCopy = convertedAmountValue ?? formattedRateNumber ?? ""
        guard !valueToCopy.isEmpty else { return }
        UIPasteboard.general.string = valueToCopy
        copied = true
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            copied = false
        }
    }

    func handleContinue() async {
        let cardError = validateCardNumber(cardNumber)
        let expiryError = validateExpiryDate(expiryMonth: expiryMonth, year: expiryYear)
        let amountError: String = {
            guard let parsedAmount else { return "buyCryptoCard.errors.amountMin".localized }
            if parsedAmount < 0.005 { return "buyCryptoCard.errors.amountMin".localized }
            if parsedAmount > 10000 { return "buyCryptoCard.errors.amountMax".localized }
            return ""
        }()

        errors = (cardError, expiryError, amountError)

        guard cardError.isEmpty, expiryError.isEmpty, amountError.isEmpty else { return }

        isSubmitting = true
        defer { isSubmitting = false }

        do {
            let cleanedCardNumber = cleanedCard
            let cardType = getCardType(cleanedCardNumber)
            let exp = expiryMMYY
            let amountToSend: String = {
                if let parsedAmount { return String(parsedAmount) }
                return amount.isEmpty ? "0" : amount
            }()

            let response = try await depositService.createDeposit(
                amount: amountToSend,
                cardNumber: cleanedCardNumber,
                cardType: cardType,
                expirationDate: exp
            )

            guard let data = response.data else {
                throw APIError.noData
            }

            depositContext = DepositPinContext(
                depositId: data.id,
                cardNumber: cleanedCardNumber,
                cardType: cardType,
                expirationDate: exp,
                amount: amountToSend
            )
        } catch {
            errorMessage = "buyCryptoCard.depositError".localized
        }
    }

    // MARK: - Private

    private func loadTronAddress() {
        if let address = storage.tronDepositAddress {
            let prefix = String(address.prefix(6))
            let suffix = String(address.suffix(4))
            maskedTronAddress = "\(prefix)...\(suffix)"
        } else {
            maskedTronAddress = nil
        }
    }

    private func loadRate() async {
        isRateLoading = true
        rateError = false

        do {
            let url = URL(string: "https://api.stage.locktonhub.com/integrations/api-gateway-svc/exchange-rates")!
            let (data, _) = try await URLSession.shared.data(from: url)
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]

            if let saleValue = json?["data"] as? [String: Any],
               let attributes = saleValue["attributes"] as? [String: Any],
               let rateString = attributes["sale_value"] as? String,
               let rate = Double(rateString) {
                exchangeRate = rate
            } else {
                rateError = true
                exchangeRate = nil
            }
        } catch {
            rateError = true
            exchangeRate = nil
        }

        isRateLoading = false
    }

    private func validateCardNumber(_ number: String) -> String {
        return CardValidationHelper.validateCardNumber(number, required: true, checkLength: true)
    }

    private func validateExpiryDate(expiryMonth month: Int, year: Int) -> String {
        let date = String(format: "%02d/%02d", month, year % 100)
        return CardValidationHelper.validateExpiryDate(date, required: true)
    }

    private func getCardType(_ number: String) -> String {
        return CardValidationHelper.getCardType(number) ?? "cards"
    }
}
