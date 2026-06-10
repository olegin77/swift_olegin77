import SwiftUI

struct SendCryptoView: View {
    @StateObject private var viewModel = SendCryptoViewModel()
    @ObservedObject private var localization = Localization.shared
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.tabIsActive) private var tabIsActive
    @State private var isScrolling = false
    @State private var scrollOffset: CGFloat = 0

    @State private var showExpirySheet  = false
    @State private var showTronQRScan   = false
    @State private var showCardScanner  = false

    var showBackButton: Bool = true

    // MARK: - Theme

    private var bg: Color      { colorScheme == .dark ? Color(hex: "#0E0E0E") : Color(hex: "#EFF2F5") }
    private var ink: Color     { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }
    private var sub: Color     { colorScheme == .dark ? Color.white.opacity(0.5) : Color(hex: "#0E0E0E").opacity(0.6) }
    private var inputBg: Color { colorScheme == .dark ? Color.white.opacity(0.09) : Color.white }
    private var border: Color  { colorScheme == .dark ? Color.white.opacity(0.12) : Color(hex: "#D5D7DA") }
    private let teal = Color(hex: "#025D60")

    var body: some View {
        GeometryReader { geo in
            ZStack {
                bg.ignoresSafeArea()
                AppThemeBackground()
                    .environment(\.tabIsActive, tabIsActive && !isScrolling)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    Color.clear.frame(height: max(0, UIScreen.main.bounds.height * 0.32 - scrollOffset * 0.15))
                    bg
                        .clipShape(RoundedCorner(radius: 24, corners: [.topLeft, .topRight]))
                }
                .ignoresSafeArea(edges: .bottom)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .allowsHitTesting(false)

                ScrollView {
                    VStack(spacing: 16) {
                        fromSection
                        toSection
                        amountSection

                        sendButton
                            .padding(.top, 4)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .padding(.bottom, 100)
                }
                .scrollIndicators(.hidden)
                .onScrollPhaseChange { _, newPhase in isScrolling = newPhase.isScrolling }
                .onScrollGeometryChange(for: CGFloat.self) { geo in
                    geo.contentOffset.y + geo.contentInsets.top
                } action: { _, value in
                    scrollOffset = value
                }
                .scrollDismissesKeyboard(.interactively)
                .dismissKeyboardOnTap()
            }
        }
        .navigationTitle("transfers.title".localized)
        .navigationBarTitleDisplayMode(.large)
        .enableSwipeBack()
        .onAppear { viewModel.onAppear() }
        .sheet(isPresented: $viewModel.showReceiverTypeSheet) {
            ReceiverTypeSheet(
                selected: viewModel.receiverType,
                colorScheme: colorScheme,
                onSelect: { type in
                    viewModel.selectReceiverType(type)
                    viewModel.showReceiverTypeSheet = false
                },
                onClose: { viewModel.showReceiverTypeSheet = false }
            )
            .presentationDetents([.height(260)])
            .presentationDragIndicator(.visible)
            .presentationBackground(bg)
        }
        .sheet(isPresented: $viewModel.showPurposeSheet) {
            PurposeSheet(
                selected: viewModel.purpose,
                colorScheme: colorScheme,
                onSelect: { p in
                    viewModel.selectPurpose(p)
                    viewModel.showPurposeSheet = false
                },
                onClose: { viewModel.showPurposeSheet = false }
            )
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
            .presentationBackground(bg)
        }
        .sheet(isPresented: $showTronQRScan) {
            QRScanCameraView(
                onCode: { code in
                    viewModel.recipientAddress = code.trimmingCharacters(in: .whitespacesAndNewlines)
                    showTronQRScan = false
                },
                onDismiss: { showTronQRScan = false }
            )
        }
        .sheet(isPresented: $showExpirySheet) {
            ExpiryDateSheet(
                month: Binding(get: { viewModel.expiryMonth }, set: { viewModel.expiryMonth = $0 }),
                year:  Binding(get: { viewModel.expiryYear  }, set: { viewModel.expiryYear  = $0 }),
                onDismiss: { showExpirySheet = false }
            )
        }
        .fullScreenCover(isPresented: $showCardScanner) {
            CardScannerView(
                onCardNumber: { raw in
                    viewModel.handleScannedCard(raw)
                    showCardScanner = false
                },
                onDismiss: { showCardScanner = false }
            )
        }
        .alert("error".localized, isPresented: $viewModel.showError) {
            Button("ok".localized, role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .alert("sendCrypto.successTitle".localized, isPresented: $viewModel.showSuccess) {
            Button("ok".localized, role: .cancel) { if showBackButton { dismiss() } }
        } message: {
            Text("sendCrypto.successDesc".localized)
        }
    }

    // MARK: - From Section

    private var fromSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionLabel("sendCrypto.fromAddress".localized)

            // Address row
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(teal.opacity(colorScheme == .dark ? 0.2 : 0.1))
                        .frame(width: 40, height: 40)
                    Image(systemName: "wallet.pass.fill")
                        .font(.system(size: 16))
                        .foregroundColor(teal)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("sendCrypto.myWallet".localized)
                        .font(.system(size: 11))
                        .foregroundColor(sub)
                    Text(viewModel.maskedTronAddress ?? "sendCrypto.loading".localized)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(ink)
                }

                Spacer()

                if viewModel.tronAddress != nil {
                    ZStack {
                        if viewModel.copied {
                            Text("copied".localized)
                                .font(.system(size: 11))
                                .foregroundColor(AppColors.green)
                                .transition(.opacity)
                        } else {
                            Button(action: viewModel.handleCopyAddress) {
                                Image(systemName: "doc.on.doc")
                                    .font(.system(size: 14))
                                    .foregroundColor(teal)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .animation(.easeInOut(duration: 0.2), value: viewModel.copied)
                }
            }
            .padding(14)
            .background(teal.opacity(colorScheme == .dark ? 0.12 : 0.07))
            .cornerRadius(16)

            // Balance
            if viewModel.isLoadingBalance {
                HStack(spacing: 6) {
                    ProgressView().scaleEffect(0.7)
                    Text("sendCrypto.loadingBalance".localized)
                        .font(.system(size: 13))
                        .foregroundColor(sub)
                }
            } else if let bal = viewModel.accountBalance {
                HStack {
                    Text("sendCrypto.balance".localized)
                        .font(.system(size: 13))
                        .foregroundColor(sub)
                    Spacer()
                    Text("\(bal.balanceString) \(bal.asset)")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(ink)
                }
                .padding(.horizontal, 4)
            }
        }
        .padding(20)
        .glassCard(.surface)
    }

    // MARK: - To Section

    private var toSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionLabel("sendCrypto.toAddress".localized)

            // Receiver type selector
            receiverTypeSelector

            // Conditional receiver fields
            if viewModel.receiverType == .tron {
                tronFields
            } else if viewModel.receiverType == .card {
                cardFields
            }
        }
        .padding(20)
        .glassCard(.surface)
    }

    private var receiverTypeSelector: some View {
        Button(action: { viewModel.openReceiverTypeSheet() }) {
            HStack {
                Text(viewModel.receiverType?.title ?? "sendCrypto.selectReceiverType".localized)
                    .font(.system(size: 15))
                    .foregroundColor(viewModel.receiverType == nil ? Color(hex: "#717680") : ink)
                Spacer()
                Image(systemName: "chevron.down")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(sub)
            }
            .padding(.horizontal, 16).padding(.vertical, 14)
            .background(inputBg)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(border, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var tronFields: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Address input
            VStack(alignment: .leading, spacing: 6) {
                fieldLabel("sendCrypto.recipientPlaceholder".localized)
                HStack(spacing: 10) {
                    TextField("sendCrypto.recipientPlaceholder".localized, text: $viewModel.recipientAddress)
                        .font(.system(size: 15))
                        .foregroundColor(ink)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                    Button(action: { showTronQRScan = true }) {
                        Image(systemName: "qrcode.viewfinder")
                            .font(.system(size: 18))
                            .foregroundColor(teal)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 14).padding(.vertical, 14)
                .background(inputBg)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(viewModel.errors.recipient.isEmpty ? Color.clear : Color.red, lineWidth: 1)
                )
                if !viewModel.errors.recipient.isEmpty {
                    errorText(viewModel.errors.recipient)
                }
            }

            // Purpose picker
            VStack(alignment: .leading, spacing: 6) {
                fieldLabel("sendCrypto.selectPurpose".localized)
                Button(action: { viewModel.openPurposeSheet() }) {
                    HStack {
                        Text(viewModel.purpose?.title ?? "sendCrypto.selectPurpose".localized)
                            .font(.system(size: 15))
                            .foregroundColor(viewModel.purpose == nil ? Color(hex: "#717680") : ink)
                        Spacer()
                        Image(systemName: "chevron.down")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(sub)
                    }
                    .padding(.horizontal, 14).padding(.vertical, 14)
                    .background(inputBg)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(viewModel.errors.purpose.isEmpty ? border : Color.red, lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
                if !viewModel.errors.purpose.isEmpty {
                    errorText(viewModel.errors.purpose)
                }
            }
        }
    }

    private var cardFields: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Card number
            VStack(alignment: .leading, spacing: 6) {
                fieldLabel("sendCrypto.cardNumber".localized)
                HStack(spacing: 10) {
                    TextField(CardFormatter.pattern, text: $viewModel.cardNumber)
                        .font(.system(size: 15))
                        .foregroundColor(ink)
                        .keyboardType(.numberPad)
                        .onChange(of: viewModel.cardNumber) { _, v in _ = viewModel.formatCardInput(v) }
                    Button(action: { showCardScanner = true }) {
                        Image(systemName: "camera.viewfinder")
                            .font(.system(size: 18))
                            .foregroundColor(teal)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 14).padding(.vertical, 14)
                .background(inputBg)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(viewModel.errors.cardNumber.isEmpty ? Color.clear : Color.red, lineWidth: 1)
                )
                if !viewModel.errors.cardNumber.isEmpty {
                    errorText(viewModel.errors.cardNumber)
                }
            }

            // Expiry date
            VStack(alignment: .leading, spacing: 6) {
                fieldLabel("sendCrypto.expiryDate".localized)
                Button(action: { showExpirySheet = true }) {
                    HStack {
                        Text(viewModel.expiryDisplayText)
                            .font(.system(size: 15))
                            .foregroundColor(ink)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(sub)
                    }
                    .padding(.horizontal, 14).padding(.vertical, 14)
                    .background(inputBg)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(viewModel.errors.expiry.isEmpty ? border : Color.red, lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
                if !viewModel.errors.expiry.isEmpty {
                    errorText(viewModel.errors.expiry)
                }
            }
        }
    }

    // MARK: - Amount Section

    private var amountSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionLabel("sendCrypto.amount".localized)

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    TextField("sendCrypto.amountPlaceholder".localized, text: $viewModel.amount)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(ink)
                        .keyboardType(.decimalPad)
                        .onChange(of: viewModel.amount) { _, _ in viewModel.validateAmountField() }
                    Text(viewModel.accountBalance?.asset ?? "USDT")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(sub)
                }
                .padding(.horizontal, 16).padding(.vertical, 16)
                .background(inputBg)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(viewModel.errors.amount.isEmpty ? Color.clear : Color.red, lineWidth: 1)
                )
                if !viewModel.errors.amount.isEmpty {
                    errorText(viewModel.errors.amount)
                }
            }
        }
        .padding(20)
        .glassCard(.surface)
    }

    // MARK: - Send Button

    private var sendButton: some View {
        Button(action: { Task { await viewModel.handleContinue() } }) {
            ZStack {
                if viewModel.isSubmitting {
                    ProgressView().progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text("sendCrypto.button".localized)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(viewModel.receiverType != nil ? teal : teal.opacity(0.4))
            .clipShape(Capsule())
        }
        .disabled(viewModel.receiverType == nil || viewModel.isSubmitting)
        .buttonStyle(.plain)
    }

    // MARK: - Helpers

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 16, weight: .medium))
            .foregroundColor(ink)
    }

    private func fieldLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 13))
            .foregroundColor(sub)
    }

    private func errorText(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12))
            .foregroundColor(.red)
            .padding(.leading, 4)
    }
}

// MARK: - Receiver Type Sheet

private struct ReceiverTypeSheet: View {
    let selected: SendCryptoViewModel.ReceiverType?
    let colorScheme: ColorScheme
    let onSelect: (SendCryptoViewModel.ReceiverType) -> Void
    let onClose: () -> Void

    private let teal = Color(hex: "#025D60")
    private var ink: Color { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }
    private var sub: Color { colorScheme == .dark ? Color.white.opacity(0.5) : Color(hex: "#0E0E0E").opacity(0.6) }
    private var rowBg: Color { colorScheme == .dark ? Color.white.opacity(0.08) : Color.white }
    private var border: Color { colorScheme == .dark ? Color.white.opacity(0.1) : Color(hex: "#D5D7DA") }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("sendCrypto.selectReceiverType".localized)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(ink)
                Spacer()
                Button(action: onClose) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(sub)
                }
            }
            .padding(.horizontal, 20).padding(.top, 20).padding(.bottom, 20)

            VStack(spacing: 10) {
                ForEach(SendCryptoViewModel.ReceiverType.allCases) { opt in
                    Button(action: { onSelect(opt) }) {
                        HStack {
                            Text(opt.title)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(selected == opt ? .white : ink)
                            Spacer()
                            if selected == opt {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                        .padding(.horizontal, 20)
                        .frame(height: 54)
                        .contentShape(Rectangle())
                        .background(selected == opt ? teal : rowBg)
                        .cornerRadius(14)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(selected == opt ? Color.clear : border, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20).padding(.bottom, 32)
        }
    }
}

// MARK: - Purpose Sheet

private struct PurposeSheet: View {
    let selected: SendCryptoViewModel.PaymentPurpose?
    let colorScheme: ColorScheme
    let onSelect: (SendCryptoViewModel.PaymentPurpose) -> Void
    let onClose: () -> Void

    private let teal = Color(hex: "#025D60")
    private var ink: Color { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }
    private var sub: Color { colorScheme == .dark ? Color.white.opacity(0.5) : Color(hex: "#0E0E0E").opacity(0.6) }
    private var rowBg: Color { colorScheme == .dark ? Color.white.opacity(0.08) : Color.white }
    private var border: Color { colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.08) }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("sendCrypto.selectPurpose".localized)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(ink)
                Spacer()
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(sub)
                }
            }
            .padding(.horizontal, 20).padding(.top, 20).padding(.bottom, 16)

            ScrollView {
                VStack(spacing: 10) {
                    ForEach(SendCryptoViewModel.PaymentPurpose.allCases) { opt in
                        Button(action: { onSelect(opt) }) {
                            HStack {
                                Text(opt.title)
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(selected == opt ? .white : ink)
                                Spacer()
                                if selected == opt {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(.white)
                                }
                            }
                            .padding(.horizontal, 16).padding(.vertical, 14)
                            .background(selected == opt ? teal : rowBg)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(selected == opt ? Color.clear : border, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20).padding(.bottom, 32)
            }
            .scrollIndicators(.hidden)
        }
    }
}
