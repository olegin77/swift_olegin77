import SwiftUI

struct SwapScreenView: View {
    @ObservedObject private var localization = Localization.shared
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    enum SenderType: String, CaseIterable, Identifiable {
        case wallet
        case card

        var id: String { rawValue }

        var title: String {
            switch self {
            case .wallet: return "exchange.senderWallet".localized
            case .card:   return "exchange.senderCard".localized
            }
        }
    }

    // MARK: - State

    @State private var senderType: SenderType? = nil
    @State private var showSenderTypeSheet = false

    @State private var tronAddress: String? = nil
    @State private var maskedTronAddress: String? = nil
    @State private var accountBalance: AccountBalance? = nil
    @State private var isLoadingBalance = false

    @State private var amount = ""
    @State private var cardDigits = ""
    @State private var cardNumber = ""
    @State private var expiryMonth: Int = Calendar.current.component(.month, from: Date())
    @State private var expiryYear: Int  = Calendar.current.component(.year,  from: Date())
    @State private var showExpirySheet  = false
    @State private var receiverWalletAddress = ""
    @State private var useMyTronAddress = false

    @State private var amountError     = ""
    @State private var cardNumberError = ""
    @State private var expiryError     = ""
    @State private var isSubmitting    = false
    @State private var showError       = false
    @State private var errorMessage    = ""
    @State private var showSuccess     = false
    @State private var showTronQRScan  = false
    @State private var showCardScanner = false

    @State private var pinContext: TransferPinContext? = nil

    // MARK: - Services

    private let storage         = StorageService.shared
    private let accountService  = AccountService.shared
    private let transferService = TransferService.shared

    // MARK: - Design tokens

    private let teal = Color(hex: "#025D60")
    private var bgColor:     Color { colorScheme == .dark ? Color(hex: "#0E0E0E") : Color(hex: "#EFF2F5") }
    private var inputBg:     Color { colorScheme == .dark ? Color(hex: "#1C1C1E") : Color.white }
    private var primaryText: Color { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }
    private var dimText:     Color { colorScheme == .dark ? Color.white.opacity(0.6) : Color(hex: "#0E0E0E").opacity(0.6) }

    // MARK: - Body

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                senderCard
                receiverCard

                Text("crypto.disclaimer".localized)
                    .font(.urbanist(size: 14, weight: .regular))
                    .foregroundColor(dimText)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 6)
                    .padding(.bottom, 32)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
        .scrollDismissesKeyboard(.interactively)
        .dismissKeyboardOnTap()
        .scrollIndicators(.hidden)
        .background(bgColor.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            continueButton
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 83)
                .background(bgColor)
        }
        .navigationTitle("tabs.transfers".localized)
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            loadInitial()
        }
        .sheet(isPresented: $showSenderTypeSheet) {
            SenderTypePickerSheet(
                selected: senderType,
                onSelect: { type in
                    handleSelectSenderType(type)
                    showSenderTypeSheet = false
                }
            )
            .presentationDetents([.height(220)])
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showExpirySheet) {
            ExpiryDateSheet(month: $expiryMonth, year: $expiryYear, onDismiss: { showExpirySheet = false })
        }
        .sheet(isPresented: $showTronQRScan) {
            QRScanCameraView(
                onCode: { code in
                    receiverWalletAddress = code.trimmingCharacters(in: .whitespacesAndNewlines)
                    showTronQRScan = false
                },
                onDismiss: { showTronQRScan = false }
            )
        }
        .fullScreenCover(isPresented: $showCardScanner) {
            CardScannerView(
                onCardNumber: { raw in handleScannedCard(raw); showCardScanner = false },
                onDismiss: { showCardScanner = false }
            )
        }
        .navigationDestination(item: $pinContext) { ctx in
            TransferPinScreenView(context: ctx)
        }
        .alert("error".localized, isPresented: $showError) {
            Button("ok".localized, role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
        .alert("exchange.successTitle".localized, isPresented: $showSuccess) {
            Button("ok".localized, role: .cancel) { dismiss() }
        } message: {
            Text("exchange.successDesc".localized)
        }
    }
}

// MARK: - UI

extension SwapScreenView {

    // MARK: Section 1 — sender

    private var senderCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            senderTypeSelector

            if senderType == .wallet {
                walletAddressRow
                amountInputRow
            } else if senderType == .card {
                cardNumberRow
                HStack(alignment: .top, spacing: 16) {
                    amountInputRow
                    expiryInputRow.frame(width: 120)
                }
            }
        }
        .glassSurface(.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    // MARK: Section 2 — receiver

    private var receiverCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            if senderType == .wallet {
                // Destination: card
                cardNumberRow
                expiryInputRow
            } else if senderType == .card {
                // Destination: TRON wallet
                receiverWalletRow
                if tronAddress != nil {
                    useMyWalletButton
                }
            } else {
                Text("exchange.selectSenderFirst".localized)
                    .font(.urbanist(size: 14, weight: .regular))
                    .foregroundColor(dimText)
                    .tracking(-0.28)
                    .padding(.vertical, 4)
            }
        }
        .glassSurface(.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    // MARK: Sender type dropdown (opens bottom sheet)

    private var senderTypeSelector: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("exchange.fromLabel".localized)
                .font(.custom("Onest-Regular", size: 14))
                .foregroundColor(dimText)
                .tracking(-0.28)

            Button(action: { showSenderTypeSheet = true }) {
                HStack(spacing: 8) {
                    Text(senderType?.title ?? "exchange.selectType".localized)
                        .font(.custom("Onest-Regular", size: 16))
                        .foregroundColor(senderType == nil ? dimText : primaryText)
                        .tracking(-0.32)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Image(systemName: "chevron.down")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 14, height: 14)
                        .foregroundColor(primaryText)
                }
                .padding(.horizontal, 16)
                .frame(height: 50)
                .background(inputBg)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: Wallet address display

    private var walletAddressRow: some View {
        VStack(spacing: 14) {
            HStack(spacing: 8) {
                Text(maskedTronAddress ?? "exchange.loading".localized)
                    .font(.urbanist(size: 14, weight: .regular))
                    .foregroundColor(dimText)
                    .tracking(-0.28)
                    .lineLimit(1)
                Spacer()
                if tronAddress != nil {
                    Button(action: handleCopyAddress) {
                        Image("copy")
                            .resizable()
                            .renderingMode(.template)
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                            .foregroundColor(primaryText)
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack {
                if isLoadingBalance {
                    Text("exchange.loadingBalance".localized)
                        .font(.urbanist(size: 14, weight: .regular))
                        .foregroundColor(dimText)
                } else if let bal = accountBalance {
                    Text("exchange.balance".localized + ":")
                        .font(.urbanist(size: 14, weight: .regular))
                        .foregroundColor(primaryText)
                    Spacer()
                    Text("\(bal.balanceString) \(bal.asset)")
                        .font(.urbanist(size: 14, weight: .regular))
                        .foregroundColor(primaryText)
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 16)
        .background(inputBg, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
    }

    // MARK: Card number input

    private var cardNumberRow: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("exchange.cardNumber".localized)
                .font(.urbanist(size: 14, weight: .regular))
                .foregroundColor(dimText)
                .tracking(-0.28)

            HStack(spacing: 12) {
                cardTypeIcon

                TextField(CardFormatter.pattern, text: $cardNumber)
                    .font(.urbanist(size: 16, weight: .regular))
                    .foregroundColor(primaryText)
                    .keyboardType(.numberPad)
                    .textContentType(.creditCardNumber)
                    .tint(teal)
                    .onChange(of: cardNumber) { _, v in
                        let digits = CardFormatter.parse(v)
                        cardDigits = digits
                        let formatted = CardFormatter.format(digits: digits)
                        cardNumberError = validateCardVendor(formatted)
                        if formatted != v { cardNumber = formatted }
                    }

                Button(action: { showCardScanner = true }) {
                    Image(systemName: "camera.viewfinder")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 22, height: 22)
                        .foregroundColor(dimText)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .frame(height: 50)
            .background(inputBg)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(cardNumberError.isEmpty ? Color.clear : Color.red, lineWidth: 1)
            )

            if !cardNumberError.isEmpty {
                Text(cardNumberError)
                    .font(.urbanist(size: 12, weight: .regular))
                    .foregroundColor(.red)
                    .padding(.leading, 4)
            }
        }
    }

    @ViewBuilder
    private var cardTypeIcon: some View {
        let type = getCardType(cardNumber.replacingOccurrences(of: " ", with: ""))
        if type == "visa" {
            Text("VISA")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundColor(Color(hex: "#0015FF"))
                .frame(width: 37, height: 20)
        } else if type == "mastercard" {
            Image(systemName: "m.circle.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 22, height: 22)
                .foregroundColor(.orange)
        } else {
            Image(systemName: "creditcard")
                .resizable()
                .scaledToFit()
                .frame(width: 22, height: 16)
                .foregroundColor(dimText)
        }
    }

    // MARK: Amount input

    private var amountInputRow: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("exchange.amount".localized)
                .font(.urbanist(size: 14, weight: .regular))
                .foregroundColor(dimText)
                .tracking(-0.28)

            HStack {
                TextField("exchange.enterAmount".localized, text: $amount)
                    .font(.urbanist(size: 16, weight: .regular))
                    .foregroundColor(primaryText)
                    .keyboardType(.decimalPad)
                    .tint(teal)
                    .onChange(of: amount) { _, v in
                        let fmt = CustomInput.formatAmount(v)
                        if fmt != v { amount = fmt }
                        if v.isEmpty {
                            amountError = ""
                        } else if let d = Double(v.replacingOccurrences(of: ",", with: ".")), d > 0 {
                            if senderType == .wallet, let bal = accountBalance, d > bal.balance {
                                amountError = "sendCrypto.errors.insufficientBalance".localized
                            } else {
                                amountError = ""
                            }
                        } else {
                            amountError = "sendCrypto.errors.amountRequired".localized
                        }
                    }
                if let asset = accountBalance?.asset, !asset.isEmpty {
                    Text(asset)
                        .font(.urbanist(size: 14, weight: .regular))
                        .foregroundColor(dimText)
                }
            }
            .padding(.horizontal, 16)
            .frame(height: 50)
            .background(inputBg)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(amountError.isEmpty ? Color.clear : Color.red, lineWidth: 1)
            )

            if !amountError.isEmpty {
                Text(amountError)
                    .font(.urbanist(size: 12, weight: .regular))
                    .foregroundColor(.red)
                    .padding(.leading, 4)
            }
        }
    }

    // MARK: Expiry input

    private var expiryDisplayText: String {
        String(format: "%02d/%02d", expiryMonth, expiryYear % 100)
    }

    private var expiryInputRow: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("exchange.expiryDate".localized)
                .font(.urbanist(size: 14, weight: .regular))
                .foregroundColor(dimText)
                .tracking(-0.28)

            Button(action: { showExpirySheet = true }) {
                HStack {
                    Text(expiryDisplayText)
                        .font(.urbanist(size: 16, weight: .regular))
                        .foregroundColor(primaryText)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(dimText)
                }
                .padding(.horizontal, 12)
                .frame(height: 50)
                .background(inputBg)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(expiryError.isEmpty ? Color.clear : Color.red, lineWidth: 1)
                )
            }
            .buttonStyle(.plain)

            if !expiryError.isEmpty {
                Text(expiryError)
                    .font(.urbanist(size: 12, weight: .regular))
                    .foregroundColor(.red)
                    .padding(.leading, 4)
            }
        }
    }

    // MARK: Receiver wallet

    private var receiverWalletRow: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("exchange.receiverWalletAddress".localized)
                .font(.urbanist(size: 14, weight: .regular))
                .foregroundColor(dimText)
                .tracking(-0.28)

            HStack(spacing: 12) {
                TextField("exchange.walletAddressPlaceholder".localized, text: $receiverWalletAddress)
                    .font(.urbanist(size: 16, weight: .regular))
                    .foregroundColor(primaryText)
                    .tint(teal)
                    .disabled(useMyTronAddress)

                Button(action: { showTronQRScan = true }) {
                    Image(systemName: "qrcode.viewfinder")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                        .foregroundColor(dimText)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .frame(height: 50)
            .background(inputBg)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .opacity(useMyTronAddress ? 0.6 : 1)
        }
    }

    private var useMyWalletButton: some View {
        Button(action: toggleUseMyTron) {
            Text(useMyTronAddress
                 ? "exchange.useMyWalletOn".localized
                 : "exchange.useMyWalletOff".localized)
                .font(.urbanist(size: 15, weight: .medium))
                .foregroundColor(primaryText)
                .tracking(-0.15)
                .frame(maxWidth: .infinity)
        }
        .frame(height: 40)
        .background(Color.white.opacity(0.2), in: Capsule())
        .buttonStyle(.plain)
    }

    // MARK: Submit button

    private var continueButton: some View {
        Button(action: { Task { await handleContinue() } }) {
            HStack(spacing: 8) {
                if isSubmitting {
                    ProgressView().progressViewStyle(.circular).tint(.white)
                } else {
                    Text("exchange.continue".localized)
                        .font(.urbanist(size: 16, weight: .medium))
                        .foregroundColor(.white)
                        .tracking(-0.32)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background((senderType != nil && !isSubmitting) ? teal : teal.opacity(0.4))
            .clipShape(Capsule())
        }
        .disabled(senderType == nil || isSubmitting)
        .buttonStyle(.plain)
    }
}

// MARK: - Logic

extension SwapScreenView {

    private func loadInitial() {
        if let address = storage.tronDepositAddress {
            tronAddress = address
            maskedTronAddress = maskTronAddress(address)
        }
        Task { await loadBalance() }
    }

    private func loadBalance() async {
        guard let accountId = storage.accountId else { return }
        await MainActor.run { isLoadingBalance = true }
        do {
            let response = try await accountService.getAccountBalance(accountId: accountId)
            await MainActor.run { accountBalance = response.data; isLoadingBalance = false }
        } catch {
            await MainActor.run { isLoadingBalance = false }
        }
    }

    private func handleSelectSenderType(_ type: SenderType) {
        senderType = type
        cardDigits = ""
        cardNumber = ""
        expiryMonth = Calendar.current.component(.month, from: Date())
        expiryYear  = Calendar.current.component(.year,  from: Date())
        cardNumberError = ""
        expiryError = ""
        if type == .card, let addr = tronAddress {
            useMyTronAddress = true
            receiverWalletAddress = addr
        } else {
            useMyTronAddress = false
            receiverWalletAddress = ""
        }
    }

    private func handleCopyAddress() {
        guard let addr = tronAddress else { return }
        UIPasteboard.general.string = addr
    }

    private func toggleUseMyTron() {
        guard let addr = tronAddress else { return }
        useMyTronAddress.toggle()
        receiverWalletAddress = useMyTronAddress ? addr : ""
    }

    private func handleScannedCard(_ raw: String) {
        let digits = raw.filter(\.isNumber)
        cardDigits = digits
        cardNumber = CardFormatter.format(digits: digits)
        cardNumberError = validateCardVendor(cardNumber)
    }

    private func validateCardVendor(_ number: String) -> String {
        let cleaned = number.replacingOccurrences(of: " ", with: "")
        guard !cleaned.isEmpty else { return "" }
        guard cleaned.range(of: #"^\d+$"#, options: .regularExpression) != nil else { return "" }
        if cleaned.count >= 4 && !CardValidationHelper.isValidCardVendor(cleaned) {
            return "buyCryptoCard.errors.cardVendor".localized
        }
        return ""
    }

    private func validateExpiryDate(month: Int, year: Int) -> String {
        CardValidationHelper.validateExpiryDate(
            String(format: "%02d/%02d", month, year % 100),
            required: true
        )
    }

    private func getCardType(_ cardNum: String) -> String? {
        CardValidationHelper.getCardType(cardNum)
    }

    private func handleContinue() async {
        guard let senderType else {
            errorMessage = "exchange.selectSenderFirst".localized
            showError = true
            return
        }

        let cardError: String = {
            if cardDigits.isEmpty            { return "buyCryptoCard.errors.cardRequired".localized }
            if cardDigits.count != CardFormatter.maxDigits { return "buyCryptoCard.errors.cardLength".localized }
            return CardValidationHelper.validateCardNumber(cardDigits, required: true, checkLength: false)
        }()
        let expError = validateExpiryDate(month: expiryMonth, year: expiryYear)
        cardNumberError = cardError
        expiryError = expError
        guard cardError.isEmpty, expError.isEmpty else { return }

        guard let amt = Double(amount.replacingOccurrences(of: ",", with: ".")), amt > 0 else {
            amountError = "sendCrypto.errors.amountRequired".localized
            return
        }
        if senderType == .wallet, let bal = accountBalance, amt > bal.balance {
            amountError = "sendCrypto.errors.insufficientBalance".localized
            return
        }
        let formattedAmount = String(format: "%.6f", amt)

        let exp = String(format: "%02d%02d", expiryMonth, expiryYear % 100)
        let cardType = getCardType(cardDigits) ?? ""
        let cardInfo = TransferPaymentInfo(
            cardNumber: cardDigits,
            cardType: cardType.isEmpty ? nil : cardType,
            expirationDate: exp,
            tronAddress: nil,
            firstName: "string", lastName: "string", middleName: "string",
            birthDate: "01.01.2000", passportNumber: "string",
            passportSeries: "string", passportValidTo: "01.01.2030"
        )

        isSubmitting = true
        defer { isSubmitting = false }

        do {
            var request: CreateTransferRequest

            if senderType == .card {
                let tronTarget: String = {
                    if useMyTronAddress, let addr = tronAddress { return addr }
                    return receiverWalletAddress.trimmingCharacters(in: .whitespacesAndNewlines)
                }()
                if tronTarget.isEmpty {
                    errorMessage = "exchange.walletAddressRequired".localized
                    showError = true
                    return
                }
                request = CreateTransferRequest(
                    amount: formattedAmount,
                    depositPaymentMethod: "cards",
                    withdrawalPaymentMethod: "tron",
                    depositPaymentInfo: TransferPaymentInfo(
                        cardNumber: cardInfo.cardNumber, cardType: cardInfo.cardType,
                        expirationDate: cardInfo.expirationDate,
                        tronAddress: tronAddress ?? "string",
                        firstName: cardInfo.firstName, lastName: cardInfo.lastName,
                        middleName: cardInfo.middleName, birthDate: cardInfo.birthDate,
                        passportNumber: cardInfo.passportNumber,
                        passportSeries: cardInfo.passportSeries,
                        passportValidTo: cardInfo.passportValidTo
                    ),
                    withdrawalPaymentInfo: TransferPaymentInfo(
                        cardNumber: nil, cardType: nil, expirationDate: nil,
                        tronAddress: tronTarget,
                        firstName: nil, lastName: nil, middleName: nil,
                        birthDate: nil, passportNumber: nil,
                        passportSeries: nil, passportValidTo: nil
                    )
                )
            } else {
                guard let tronAddress else {
                    errorMessage = "exchange.noWallet".localized
                    showError = true
                    return
                }
                request = CreateTransferRequest(
                    amount: formattedAmount,
                    depositPaymentMethod: "tron",
                    withdrawalPaymentMethod: "cards",
                    depositPaymentInfo: TransferPaymentInfo(
                        cardNumber: nil, cardType: nil, expirationDate: nil,
                        tronAddress: tronAddress,
                        firstName: nil, lastName: nil, middleName: nil,
                        birthDate: nil, passportNumber: nil,
                        passportSeries: nil, passportValidTo: nil
                    ),
                    withdrawalPaymentInfo: cardInfo
                )
            }

            let response = try await transferService.createTransfer(request)
            let status = response.data?.status?.lowercased()
            let isSuccess = response.statusCode == 200
                || response.statusCode == 201
                || status == "success"
                || response.success == true

            if isSuccess {
                if senderType == .card, let transferId = response.data?.id {
                    let tronTarget = useMyTronAddress ? (tronAddress ?? "") : receiverWalletAddress
                    pinContext = TransferPinContext(
                        transferId: transferId,
                        cardNumber: cardDigits,
                        cardType: cardType,
                        expirationDate: exp,
                        amount: formattedAmount,
                        receiverWalletAddress: tronTarget
                    )
                } else {
                    if let accountId = storage.accountId {
                        AccountService.shared.invalidateBalanceCache(accountId: accountId)
                    }
                    showSuccess = true
                }
            } else {
                errorMessage = response.data?.message ?? "exchange.transferFailed".localized
                showError = true
            }
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? "exchange.transferFailed".localized
            showError = true
        }
    }

    private func maskTronAddress(_ address: String) -> String {
        guard address.count > 10 else { return address }
        return "\(address.prefix(6))...\(address.suffix(4))"
    }
}

// MARK: - Sender Type Picker Sheet

private struct SenderTypePickerSheet: View {
    let selected: SwapScreenView.SenderType?
    let onSelect: (SwapScreenView.SenderType) -> Void

    @Environment(\.colorScheme) private var colorScheme

    private let teal = Color(hex: "#025D60")
    private var primaryText: Color { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("exchange.fromLabel".localized)
                .font(.urbanist(size: 20, weight: .medium))
                .foregroundColor(primaryText)
                .tracking(-0.4)
                .padding(.horizontal, 20)
                .padding(.top, 24)
                .padding(.bottom, 16)

            VStack(spacing: 0) {
                ForEach(SwapScreenView.SenderType.allCases) { type in
                    Button(action: { onSelect(type) }) {
                        HStack(spacing: 12) {
                            Text(type.title)
                                .font(.urbanist(size: 16, weight: .medium))
                                .foregroundColor(primaryText)
                                .tracking(-0.16)
                            Spacer()
                            if selected == type {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(teal)
                            }
                        }
                        .padding(.horizontal, 20)
                        .frame(height: 54)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)

                    if type != SwapScreenView.SenderType.allCases.last {
                        Rectangle()
                            .fill(Color.primary.opacity(0.06))
                            .frame(height: 1)
                            .padding(.horizontal, 20)
                    }
                }
            }
            .background {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(Color.white.opacity(0.22), lineWidth: 1)
                    }
            }
            .padding(.horizontal, 16)

            Spacer()
        }
        .presentationBackground(.ultraThinMaterial)
    }
}
