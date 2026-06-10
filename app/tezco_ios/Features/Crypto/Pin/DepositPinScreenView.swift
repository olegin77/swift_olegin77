import SwiftUI

struct DepositPinScreenView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var localization = Localization.shared
    
    let context: DepositPinContext
    
    @State private var otpDigits: [String] = Array(repeating: "", count: 6)
    @FocusState private var focusedIndex: Int?
    @FocusState private var isTextFieldFocused: Bool
    @State private var isLoading: Bool = false
    @State private var showError: Bool = false
    @State private var errorMessage: String = ""
    @State private var showSuccess: Bool = false
    
    private let depositService = DepositService.shared
    
    private var otpCode: String { otpDigits.joined() }
    
    var body: some View {
        ZStack {
            AppColors.appBackground
                .ignoresSafeArea()
                .onTapGesture { hideKeyboard() }
            
            VStack(spacing: 0) {
                Spacer()
                
                VStack(spacing: 24) {
                    Text("buyCryptoCard.pin.description".localized)
                        .font(.urbanist(size: 16, weight: .regular))
                        .foregroundColor(Color(hex: "#A1A1AA"))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                    
                    GeometryReader { geometry in
                        let availableWidth = geometry.size.width
                        let spacing: CGFloat = 6
                        let boxSize = min((availableWidth - (spacing * 5)) / 6, 72)
                        
                        HStack(spacing: spacing) {
                            ForEach(0..<6, id: \.self) { index in
                                OTPDigitBox(
                                    digit: otpDigits[index],
                                    isFocused: focusedIndex == index,
                                    size: boxSize
                                )
                                .onTapGesture {
                                    focusedIndex = index
                                    isTextFieldFocused = true
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .frame(height: 72)
                    
                    TextField("", text: Binding(
                        get: { otpCode },
                        set: { newValue in
                            let filtered = newValue.filter { $0.isNumber }
                            let digits = Array(filtered.prefix(6))
                            
                            for i in 0..<6 {
                                otpDigits[i] = i < digits.count ? String(digits[i]) : ""
                            }
                            
                            if digits.count < 6 {
                                focusedIndex = digits.count
                                isTextFieldFocused = true
                            } else if digits.count == 6 {
                                focusedIndex = nil
                                isTextFieldFocused = false
                                hideKeyboard()
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                    Task { await confirmPin() }
                                }
                            }
                        }
                    ))
                    .keyboardType(.numberPad)
                    .textContentType(.oneTimeCode)
                    .frame(width: 0, height: 0)
                    .opacity(0)
                    .focused($isTextFieldFocused)
                    
                    GradientButton(
                        buttonText: "buyCryptoCard.pin.button".localized,
                        onPress: { Task { await confirmPin() } },
                        disabled: otpCode.count != 6,
                        loading: isLoading
                    )
                }
                .padding(24)
                .frame(maxWidth: .infinity)
                .background(AppColors.surface)
                .cornerRadius(24)
                .padding(.horizontal, 16)
                
                Spacer()
            }
        }
        .navigationTitle("buyCryptoCard.pin.header".localized)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            focusedIndex = 0
            isTextFieldFocused = true
        }
        .alert("error".localized, isPresented: $showError) {
            Button("ok".localized, role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
        .alert("buyCryptoCard.pin.successTitle".localized, isPresented: $showSuccess) {
            Button("ok".localized, role: .cancel) {
                dismiss()
            }
        } message: {
            Text("buyCryptoCard.pin.successDesc".localized)
        }
    }
    
    private func confirmPin() async {
        guard otpCode.count == 6 else { return }
        await MainActor.run { isLoading = true }
        
        do {
            let response = try await depositService.confirmDepositPin(
                id: context.depositId,
                code: otpCode,
                cardNumber: context.cardNumber,
                cardType: context.cardType,
                expirationDate: context.expirationDate
            )
            
            guard let data = response.data else {
                throw APIError.noData
            }
            
            let isSuccess = ["success", "pin_provided"].contains(data.status.lowercased())
            await MainActor.run {
                isLoading = false
                if isSuccess {
                    if let accountId = StorageService.shared.accountId {
                        AccountService.shared.invalidateBalanceCache(accountId: accountId)
                    }
                    showSuccess = true
                } else {
                    errorMessage = "buyCryptoCard.pin.error".localized
                    showError = true
                }
            }
        } catch {
            await MainActor.run {
                isLoading = false
                errorMessage = "buyCryptoCard.pin.error".localized
                showError = true
            }
        }
    }
    
    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

