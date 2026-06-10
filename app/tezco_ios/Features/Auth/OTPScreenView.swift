import SwiftUI

struct OTPScreenView: View {
    let onPassword: () -> Void
    let onBack: (() -> Void)?
    @ObservedObject private var localization = Localization.shared
    @State private var otpDigits: [String] = Array(repeating: "", count: 6)
    @FocusState private var focusedIndex: Int?
    @FocusState private var isTextFieldFocused: Bool
    @State private var isLoading: Bool = false
    @State private var showError: Bool = false
    @State private var errorMessage: String = ""
    @State private var sessionToken: String = ""
    @State private var canResend: Bool = false
    @State private var resendTimer: Int = 60
    @State private var timer: Timer?
    
    private var storage = StorageService.shared

    private var otpCode: String {
        otpDigits.joined()
    }
    
    private var formattedPhoneNumber: String {
        guard let phone = storage.get(StorageKeys.userPhoneNumber) else {
            return ""
        }
        // Format phone number: +998 XX XXX XX XX
        if phone.hasPrefix("998") {
            let digits = String(phone.dropFirst(3))
            if digits.count >= 9 {
                let parts = [
                    String(digits.prefix(2)),
                    String(digits.dropFirst(2).prefix(3)),
                    String(digits.dropFirst(5).prefix(2)),
                    String(digits.dropFirst(7).prefix(2))
                ]
                return "+998 \(parts[0]) \(parts[1]) \(parts[2]) \(parts[3])"
            }
        }
        return phone
    }
    
    private var attributedDescription: AttributedString {
        let template = "otp_description_with_phone".localized
        let phoneNumber = formattedPhoneNumber
        let fullText = String(format: template, phoneNumber)
        
        var attributedString = AttributedString(fullText)
        attributedString.foregroundColor = Color(hex: "#A1A1AA")
        
        // Find and highlight the phone number
        if let range = attributedString.range(of: phoneNumber) {
            attributedString[range].foregroundColor = Color(hex: "#025D60")
        }
        
        return attributedString
    }

    init(onPassword: @escaping () -> Void, onBack: (() -> Void)? = nil) {
        self.onPassword = onPassword
        self.onBack = onBack
    }
    
    var body: some View {
        ZStack {
            AppColors.appBackground
                .ignoresSafeArea()
                .onTapGesture {
                    hideKeyboard()
                }
            
            VStack(spacing: 0) {
                Spacer()
                
                // White card container
                VStack(alignment: .center, spacing: 32) {
                    // Supporting text with highlighted phone number
                    Text(attributedDescription)
                    .font(.custom("Urbanist", size: 16))
                        .fontWeight(.regular)
                        .lineSpacing(8) // 150% line-height (16 * 1.5 = 24, spacing = 24 - 16 = 8)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                    
                    // Input with label
                    VStack(alignment: .center, spacing: 12) {
                        // Label
                        Text("enter_otp".localized)
                            .font(.custom("Urbanist", size: 14))
                            .fontWeight(.medium)
                            .foregroundColor(AppColors.textPrimary)
                            .lineSpacing(6) // 143% line-height (14 * 1.43 = 20, spacing = 20 - 14 = 6)
                        
                        // OTP Boxes
                        GeometryReader { geometry in
                            let availableWidth = geometry.size.width
                            let spacing: CGFloat = 4
                            let boxSize = min((availableWidth - (spacing * 5)) / 6, 80)
                            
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
                        .frame(height: 80)
                
                        // Hidden TextField for input
                        TextField("", text: Binding(
                            get: { otpCode },
                            set: { newValue in
                                let filtered = newValue.filter { $0.isNumber }
                                let digits = Array(filtered.prefix(6))
                                
                                for i in 0..<6 {
                                    otpDigits[i] = i < digits.count ? String(digits[i]) : ""
                                }
                                
                                // Auto-focus next box
                                if digits.count < 6 {
                                    focusedIndex = digits.count
                                    isTextFieldFocused = true
                                } else if digits.count == 6 {
                                    focusedIndex = nil
                                    isTextFieldFocused = false
                                    hideKeyboard()
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                        verifyOTP()
                                    }
                                }
                            }
                        ))
                    .keyboardType(.numberPad)
                        .textContentType(.oneTimeCode)
                        .frame(width: 0, height: 0)
                        .opacity(0)
                        .focused($isTextFieldFocused)
                        .onChange(of: focusedIndex) { newValue in
                            if newValue == nil && otpCode.count < 6 {
                                focusedIndex = otpCode.count
                                isTextFieldFocused = true
                            }
                        }
                    }
                    
                    // Resend row
                    HStack(spacing: 4) {
                        Text("otp_resend_text".localized)
                            .font(.custom("Urbanist", size: 14))
                            .fontWeight(.regular)
                            .foregroundColor(Color(hex: "#A1A1AA"))
                            .lineSpacing(6) // 143% line-height
                        
                        if canResend {
                            Button(action: resendCode) {
                                Text("resend_code".localized)
                                    .font(.custom("Urbanist", size: 14))
                                    .fontWeight(.semibold)
                                    .foregroundColor(Color(hex: "#025D60"))
                                    .lineSpacing(6)
                            }
                        } else {
                            Text(formatTimer(resendTimer))
                                .font(.custom("Urbanist", size: 14))
                                .fontWeight(.semibold)
                                .foregroundColor(Color(hex: "#A1A1AA"))
                                .lineSpacing(6)
                        }
                    }
                }
                .padding(24)
                .frame(maxWidth: .infinity)
                .background(AppColors.surface)
                .cornerRadius(24)
                .padding(.horizontal, 16)
                
                Spacer()
                
                // Bottom section
                VStack(spacing: 16) {
                GradientButton(
                        buttonText: "verify".localized,
                    onPress: verifyOTP,
                    disabled: otpCode.count != 6,
                    loading: isLoading
                )
                    
                    // Wrong number section
                    HStack(spacing: 4) {
                        Text("wrong_number".localized)
                            .font(.custom("Urbanist", size: 14))
                            .fontWeight(.regular)
                            .foregroundColor(Color(hex: "#A1A1AA"))
                            .lineSpacing(6)
                        
                        if let onBack = onBack {
                            Button(action: onBack) {
                                Text("change_number".localized)
                                    .font(.custom("Urbanist", size: 14))
                                    .fontWeight(.semibold)
                                    .foregroundColor(Color(hex: "#025D60"))
                                    .lineSpacing(6)
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            focusedIndex = 0
            isTextFieldFocused = true
            startTimer()
        }
        .onDisappear {
            stopTimer()
        }
        .alert("error".localized, isPresented: $showError) {
            Button("ok".localized, role: .cancel) {
                refocusOTPAfterError()
            }
        } message: {
            Text(errorMessage)
        }
    }
    
    private func verifyOTP() {
        guard otpCode.count == 6, !isLoading else { return }
        
        guard let phoneNumber = storage.get(StorageKeys.userPhoneNumber) else {
            errorMessage = "Phone number not found"
            showError = true
            return
        }
        
        isLoading = true
        
        Task {
            do {
                let authService = AuthService.shared
                let response = try await authService.verifyOTP(phone: phoneNumber, code: otpCode)
                
                await MainActor.run {
                    isLoading = false
                    if let data = response.data {
                        sessionToken = data.sessionToken
                        storage.set(data.sessionToken, forKey: StorageKeys.pendingSessionToken)
                        storage.setBool(data.cloudPasswordExists, forKey: StorageKeys.cloudPasswordExists)
                            onPassword()
                    }
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    otpDigits = Array(repeating: "", count: 6)
                    errorMessage = error.localizedDescription
                    showError = true
                }
            }
        }
    }
    
    private func refocusOTPAfterError() {
        focusedIndex = 0
        isTextFieldFocused = true
    }
    
    private func resendCode() {
        // Implement resend logic
        guard let phoneNumber = storage.get(StorageKeys.userPhoneNumber) else {
            return
        }
        
        isLoading = true
        
        Task {
            do {
                let authService = AuthService.shared
                _ = try await authService.signup(phone: phoneNumber)
                
                await MainActor.run {
                    isLoading = false
                    resetTimer()
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    errorMessage = error.localizedDescription
                    showError = true
                }
            }
        }
    }
    
    private func startTimer() {
        stopTimer()
        resendTimer = 60
        canResend = false
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if resendTimer > 0 {
                resendTimer -= 1
            } else {
                canResend = true
                stopTimer()
            }
        }
    }
    
    private func resetTimer() {
        startTimer()
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func formatTimer(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%02d:%02d", minutes, remainingSeconds)
    }
    
    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

struct OTPDigitBox: View {
    let digit: String
    let isFocused: Bool
    let size: CGFloat
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14)
                .stroke(isFocused ? Color(hex: "#22C55E") : AppColors.border, lineWidth: isFocused ? 1.5 : 1)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(AppColors.surface)
                )

            Text(digit)
                .font(.custom("Urbanist", size: size * 0.5))
                .fontWeight(.medium)
                .foregroundColor(AppColors.textPrimary)
        }
        .frame(width: size, height: size)
    }
}

#Preview {
    // Set up mock phone number for preview
    let storage = StorageService.shared
    storage.set("998901234567", forKey: StorageKeys.userPhoneNumber)
    
    return OTPScreenView(
        onPassword: {
            print("Navigate to password screen")
        },
        onBack: {
            print("Navigate back to login")
        }
    )
    .environmentObject(AppState.shared)
}
