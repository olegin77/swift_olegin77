//
//  AddCardDetailsView.swift
//  tezco_ios
//

import SwiftUI

struct AddCardDetailsView: View {
    @State private var cardDigits: String = ""
    @State private var cardNumber: String = ""
    @State private var expiryMonth: Int = Calendar.current.component(.month, from: Date())
    @State private var expiryYear: Int = Calendar.current.component(.year, from: Date())
    @State private var cardholderName: String = ""
    @State private var showExpirySheet = false
    @State private var cardNumberError: String?
    @State private var holderNameError: String?
    @State private var selectedColorIndex: Int = 0
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    private var bg: Color { colorScheme == .dark ? Color(hex: "#0E0E0E") : Color(hex: "#EFF2F5") }
    private var primary: Color { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }
    private var secondary: Color { colorScheme == .dark ? Color.white.opacity(0.6) : Color(hex: "#0E0E0E").opacity(0.6) }

    private let cardThemeColors: [Color] = [
        Color(hex: "#025D60"),
        Color(hex: "#0E0E0E"),
        Color(hex: "#1E3A8A"),
        Color(hex: "#7C3AED"),
        Color(hex: "#B45309"),
        Color(hex: "#065F46"),
    ]

    private var expiryDisplayText: String {
        String(format: "%02d/%02d", expiryMonth, expiryYear % 100)
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {
                bg.ignoresSafeArea()

                // Top background (~71% of screen height)
                VStack(spacing: 0) {
                    AppThemeBackground()
                        .frame(maxWidth: .infinity)
                        .frame(height: UIScreen.main.bounds.height * 0.714)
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
                .ignoresSafeArea(edges: .top)

                VStack(spacing: 0) {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 0) {
                            // Card preview
                            cardPreviewCard
                                .padding(.horizontal, 16)

                            Spacer().frame(height: 16)

                            // Theme color selector
                            colorSelectorRow

                            Spacer().frame(height: 16)

                            // Input form
                            inputFormCard
                                .padding(.horizontal, 16)

                            Spacer().frame(height: 16)
                        }
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .dismissKeyboardOnTap()

                    // Add Card button
                    Button(action: addCard) {
                        Text("home.addCard".localized)
                            .font(.urbanist(size: 16, weight: .medium))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                    .glassPill(.chrome)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 34)
                    .tint(Color(hex: "#025D60"))
                }
            }
        }
        .navigationTitle("home.cardDetails".localized)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { AppState.shared.isTabBarHidden = true }
        .onDisappear { AppState.shared.isTabBarHidden = false }
        .sheet(isPresented: $showExpirySheet) {
            ExpiryDateSheet(month: $expiryMonth, year: $expiryYear, onDismiss: { showExpirySheet = false })
        }
    }

    // MARK: - Card Preview

    private var cardPreviewCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Top: label + balance
            Text("card.detail.balance".localized)
                .font(.urbanist(size: 13, weight: .medium))
                .foregroundColor(.white.opacity(0.7))

            HStack(alignment: .lastTextBaseline, spacing: 6) {
                Text("$0")
                    .font(.urbanist(size: 26, weight: .semibold))
                    .foregroundColor(.white)
                Text("USD")
                    .font(.urbanist(size: 14, weight: .regular))
                    .foregroundColor(.white.opacity(0.7))
            }
            .padding(.top, 6)

            Spacer()

            // Bottom: card number left, UzCard badge right
            HStack(alignment: .center) {
                Text("**** **** **** ****")
                    .font(.urbanist(size: 14, weight: .regular))
                    .foregroundColor(.white.opacity(0.9))
                Spacer()
                UzCardBadge()
            }
        }
        .padding(20)
        .frame(height: 148)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(cardThemeColors[selectedColorIndex])
        )
        .animation(.easeInOut(duration: 0.25), value: selectedColorIndex)
    }

    // MARK: - Color Selector

    private var colorSelectorRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(cardThemeColors.enumerated()), id: \.offset) { index, color in
                    Button(action: { selectedColorIndex = index }) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(color)
                                .frame(width: 70, height: 50)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(selectedColorIndex == index ? primary : Color.clear, lineWidth: 1.5)
                                )

                            if selectedColorIndex == index {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(Color(hex: "#025D60"))
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    // MARK: - Input Form

    private var inputFormCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Card number
            VStack(alignment: .leading, spacing: 10) {
                Text("home.cardNumber".localized)
                    .font(.urbanist(size: 14, weight: .regular))
                    .foregroundColor(secondary)

                HStack(spacing: 8) {
                    Image(systemName: "creditcard")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 21, height: 16)
                        .foregroundColor(primary)

                    TextField(CardFormatter.pattern, text: $cardNumber)
                        .font(.urbanist(size: 16, weight: .regular))
                        .foregroundColor(primary)
                        .keyboardType(.numberPad)
                        .onChange(of: cardNumber) { newValue in
                            let digits = CardFormatter.parse(newValue)
                            cardDigits = digits
                            let formatted = CardFormatter.format(digits: digits)
                            if formatted != newValue { cardNumber = formatted }
                            if digits.count >= 4 && !CardValidationHelper.isValidCardVendor(digits) {
                                cardNumberError = "home.cardVendorInvalid".localized
                            } else {
                                cardNumberError = nil
                            }
                        }

                    Image(systemName: "sparkles")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                        .foregroundColor(primary)
                }
                .glassSurface(.element, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                if let err = cardNumberError {
                    Text(err)
                        .font(.urbanist(size: 12, weight: .medium))
                        .foregroundColor(AppColors.red)
                }
            }

            // Expiry + Cardholder row
            HStack(alignment: .top, spacing: 16) {
                // Expiry
                VStack(alignment: .leading, spacing: 10) {
                    Text("exchange.expiryDate".localized)
                        .font(.urbanist(size: 14, weight: .regular))
                        .foregroundColor(secondary)
                        .lineLimit(1)

                    Button(action: { showExpirySheet = true }) {
                        HStack {
                            Text(expiryDisplayText)
                                .font(.urbanist(size: 16, weight: .regular))
                                .foregroundColor(primary)
                            Spacer()
                        }
                    }
                    .buttonStyle(.plain)
                    .glassSurface(.element, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .frame(width: 122)

                // Cardholder name
                VStack(alignment: .leading, spacing: 10) {
                    Text("home.cardholderName".localized)
                        .font(.urbanist(size: 14, weight: .regular))
                        .foregroundColor(secondary)

                    TextField("home.cardholderNamePlaceholder".localized, text: $cardholderName)
                        .font(.urbanist(size: 16, weight: .regular))
                        .foregroundColor(cardholderName.isEmpty ? Color(hex: "#B8BABC") : primary)
                        .glassSurface(.element, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .onChange(of: cardholderName) { _, newValue in
                            var filtered = newValue.filter { $0.isLetter || $0.isWhitespace || $0 == "-" || $0 == "'" }
                            if filtered.count > 26 { filtered = String(filtered.prefix(26)) }
                            if filtered != newValue { cardholderName = filtered }
                            let trimmed = filtered.trimmingCharacters(in: .whitespaces)
                            if !trimmed.isEmpty && trimmed.count < 2 {
                                holderNameError = "home.cardholderNameInvalid".localized
                            } else {
                                holderNameError = nil
                            }
                        }

                    if let err = holderNameError {
                        Text(err)
                            .font(.urbanist(size: 12, weight: .medium))
                            .foregroundColor(AppColors.red)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .glassSurface(.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    // MARK: - Actions

    private func addCard() {
        cardNumberError = nil
        holderNameError = nil

        if cardDigits.isEmpty {
            cardNumberError = "home.cardNumberEmpty".localized
            return
        }
        if cardDigits.count != 16 {
            cardNumberError = "home.cardNumberInvalid".localized
            return
        }
        if !CardValidationHelper.isValidCardVendor(cardDigits) {
            cardNumberError = "home.cardVendorInvalid".localized
            return
        }

        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: Date())
        let currentMonth = calendar.component(.month, from: Date())
        let twoDigitYear = expiryYear % 100
        let twoDigitCurrentYear = currentYear % 100
        if twoDigitYear < twoDigitCurrentYear || (twoDigitYear == twoDigitCurrentYear && expiryMonth < currentMonth) {
            cardNumberError = "home.cardExpired".localized
            return
        }

        if cardholderName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            holderNameError = "home.cardholderNameEmpty".localized
            return
        }

        dismiss()
    }
}

// MARK: - UzCard badge

private struct UzCardBadge: View {
    var body: some View {
        HStack(spacing: 0) {
            Rectangle()
                .fill(Color(red: 0.0, green: 0.45, blue: 0.84))
                .frame(width: 6)
            ZStack {
                Color(red: 0.07, green: 0.07, blue: 0.07)
                Text("uzcard")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .tracking(0.5)
            }
            .frame(width: 42)
        }
        .frame(height: 22)
        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
    }
}

// MARK: - Preview

struct AddCardDetailsView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            NavigationStack { AddCardDetailsView() }
                .preferredColorScheme(.light)
            NavigationStack { AddCardDetailsView() }
                .preferredColorScheme(.dark)
        }
    }
}
