//
//  BuyCryptoView.swift
//  tezco_ios
//

import SwiftUI

struct BuyCryptoView: View {
    @StateObject private var viewModel: BuyCryptoViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @State private var isScrolling = false
    @State private var showExpirySheet = false
    @State private var showCardScanner = false
    @State private var amountText = ""

    // MARK: - Design tokens (dark/light adaptive)

    private let teal = Color(hex: "#025D60")

    private var bgColor: Color {
        colorScheme == .dark ? Color(hex: "#0E0E0E") : Color(hex: "#EFF2F5")
    }
    private var primary: Color {
        colorScheme == .dark ? .white : Color(hex: "#0E0E0E")
    }
    private var secondary: Color {
        colorScheme == .dark ? Color.white.opacity(0.6) : Color(hex: "#0E0E0E").opacity(0.6)
    }
    private var inputBg: Color {
        colorScheme == .dark ? Color(hex: "#1C1C1E") : Color.white
    }

    init(initialAmount: String? = nil) {
        _viewModel = StateObject(wrappedValue: BuyCryptoViewModel(initialAmount: initialAmount))
    }

    var body: some View {
        ZStack(alignment: .top) {
            bgColor.ignoresSafeArea()

            // Background animation clipped to top ~69 % of screen
            GeometryReader { geo in
                VStack(spacing: 0) {
                    AppThemeBackground()
                        .environment(\.tabIsActive, !isScrolling)
                        .frame(maxWidth: .infinity)
                        .frame(height: UIScreen.main.bounds.height * 0.69)
                        .clipped()
                        .clipShape(
                            UnevenRoundedRectangle(
                                topLeadingRadius: 0,
                                bottomLeadingRadius: 24,
                                bottomTrailingRadius: 24,
                                topTrailingRadius: 0
                            )
                        )
                    Spacer()
                }
            }
            .ignoresSafeArea(edges: .top)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        amountCard
                        cardFormCard

                        Text("crypto.disclaimer".localized)
                            .font(.urbanist(size: 14, weight: .regular))
                            .foregroundColor(secondary)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 6)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 16)
                }
                .scrollDismissesKeyboard(.interactively)
                .onScrollPhaseChange { _, newPhase in isScrolling = newPhase.isScrolling }
                .dismissKeyboardOnTap()
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    buyButton
                        .padding(.horizontal, 16)
                        .padding(.top, 12)
                        .padding(.bottom, 20)
                        .background(bgColor.opacity(0.95))
                }
            }
        }
        .navigationTitle("buyCryptoCard.header".localized)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.onAppear()
            AppState.shared.isTabBarHidden = true
        }
        .onDisappear {
            AppState.shared.isTabBarHidden = false
        }
        .navigationDestination(item: $viewModel.depositContext) { ctx in
            DepositPinScreenView(context: ctx)
        }
        .alert("error".localized, isPresented: Binding(
            get: { viewModel.hasError },
            set: { if !$0 { viewModel.clearError() } }
        )) {
            Button("ok".localized, role: .cancel) { viewModel.clearError() }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .sheet(isPresented: $showExpirySheet) {
            ExpiryDateSheet(
                month: Binding(get: { viewModel.expiryMonth }, set: { viewModel.expiryMonth = $0 }),
                year:  Binding(get: { viewModel.expiryYear },  set: { viewModel.expiryYear  = $0 }),
                onDismiss: { viewModel.validateExpiry(); showExpirySheet = false }
            )
        }
        .fullScreenCover(isPresented: $showCardScanner) {
            CardScannerView(
                onCardNumber: { raw in viewModel.handleScannedCard(raw); showCardScanner = false },
                onDismiss: { showCardScanner = false }
            )
        }
    }

    // MARK: - Amount Card

    private var amountCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text("buyCryptoCard.amount.title".localized)
                    .font(.urbanist(size: 20, weight: .medium))
                    .foregroundColor(primary)
                    .tracking(-0.2)

                Text(viewModel.oneUsdText)
                    .font(.urbanist(size: 12, weight: .medium))
                    .foregroundColor(secondary)
            }

            VStack(alignment: .leading, spacing: 12) {
                Text("buyCryptoCard.amount.placeholder".localized)
                    .font(.urbanist(size: 14, weight: .regular))
                    .foregroundColor(secondary)

                HStack(spacing: 8) {
                    TextField("0.00", text: $amountText)
                        .font(.urbanist(size: 16, weight: .regular))
                        .foregroundColor(primary)
                        .keyboardType(.decimalPad)
                        .onChange(of: amountText) { _, newValue in
                            let formatted = CustomInput.formatAmount(newValue)
                            if formatted != newValue {
                                amountText = formatted
                            } else {
                                viewModel.handleAmountChange(formatted)
                            }
                        }
                        .onChange(of: viewModel.amount) { _, v in
                            if amountText != v { amountText = v }
                        }
                        .onAppear { amountText = viewModel.amount }

                    Text("USD")
                        .font(.urbanist(size: 16, weight: .regular))
                        .foregroundColor(primary)
                }
                .padding(.horizontal, 16)
                .frame(height: 50)
                .background(inputBg)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                if !viewModel.errors.amount.isEmpty {
                    Text(viewModel.errors.amount)
                        .font(.urbanist(size: 12, weight: .regular))
                        .foregroundColor(.red)
                }

                HStack(spacing: 8) {
                    ForEach(["100", "500", "1000"], id: \.self) { q in
                        Button(action: { viewModel.handleQuickAmount(q) }) {
                            Text("$\(q)")
                                .font(.urbanist(size: 14, weight: .medium))
                                .foregroundColor(colorScheme == .dark ? Color(hex: "#2CC4C8") : teal)
                                .padding(.vertical, 6)
                                .padding(.horizontal, 12)
                                .background(teal.opacity(colorScheme == .dark ? 0.2 : 0.08))
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .glassSurface(.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    // MARK: - Card Form Card

    private var cardFormCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Card number
            VStack(alignment: .leading, spacing: 10) {
                Text("buyCryptoCard.cardPlaceholder".localized)
                    .font(.urbanist(size: 14, weight: .regular))
                    .foregroundColor(secondary)

                HStack(spacing: 12) {
                    Image(systemName: "creditcard")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 22, height: 16)
                        .foregroundColor(primary)

                    TextField(CardFormatter.pattern, text: $viewModel.cardNumber)
                        .font(.urbanist(size: 16, weight: .regular))
                        .foregroundColor(primary)
                        .keyboardType(.numberPad)
                        .textContentType(.creditCardNumber)
                        .onChange(of: viewModel.cardNumber) { _, v in
                            _ = viewModel.formatCardInput(v)
                        }

                    Button(action: { showCardScanner = true }) {
                        Image(systemName: "camera.viewfinder")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 22, height: 22)
                            .foregroundColor(primary)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
                .frame(height: 50)
                .background(inputBg)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                if !viewModel.errors.cardNumber.isEmpty {
                    Text(viewModel.errors.cardNumber)
                        .font(.urbanist(size: 12, weight: .regular))
                        .foregroundColor(.red)
                }
            }

            // Expiry + CVV side by side
            HStack(alignment: .top, spacing: 16) {
                // Expiry
                VStack(alignment: .leading, spacing: 10) {
                    Text("buyCryptoCard.expiryTitle".localized)
                        .font(.urbanist(size: 14, weight: .regular))
                        .foregroundColor(secondary)
                        .lineLimit(1)

                    Button(action: { showExpirySheet = true }) {
                        HStack {
                            Text(viewModel.expiryDisplayText)
                                .font(.urbanist(size: 16, weight: .regular))
                                .foregroundColor(primary)
                            Spacer()
                        }
                        .padding(.horizontal, 16)
                        .frame(height: 50)
                        .background(inputBg)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)

                    if !viewModel.errors.expiryDate.isEmpty {
                        Text(viewModel.errors.expiryDate)
                            .font(.urbanist(size: 12, weight: .regular))
                            .foregroundColor(.red)
                    }
                }
                .frame(maxWidth: .infinity)

                // CVV
                VStack(alignment: .leading, spacing: 10) {
                    Text("crypto.cvv".localized)
                        .font(.urbanist(size: 14, weight: .regular))
                        .foregroundColor(secondary)

                    SecureField("•••", text: $viewModel.cvv)
                        .font(.urbanist(size: 16, weight: .regular))
                        .foregroundColor(primary)
                        .keyboardType(.numberPad)
                        .padding(.horizontal, 16)
                        .frame(height: 50)
                        .background(inputBg)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .frame(maxWidth: .infinity)
            }
        }
        .glassSurface(.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    // MARK: - Buy Button

    private var buyButton: some View {
        Button(action: { Task { await viewModel.handleContinue() } }) {
            HStack(spacing: 8) {
                if viewModel.isSubmitting {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(.white)
                } else {
                    Text("buyCryptoCard.button".localized)
                        .font(.urbanist(size: 16, weight: .medium))
                        .foregroundColor(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background((viewModel.isFormFilled && !viewModel.isSubmitting) ? teal : teal.opacity(0.4))
            .clipShape(Capsule())
        }
        .disabled(!viewModel.isFormFilled || viewModel.isSubmitting)
    }
}
