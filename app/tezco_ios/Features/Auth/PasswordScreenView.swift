import SwiftUI

struct PasswordScreenView: View {
    let onPinCode: () -> Void
    let onKYC: () -> Void
    let onBackToLogin: () -> Void
    @ObservedObject private var localization = Localization.shared
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    @State private var isLoading: Bool = false
    @State private var showError: Bool = false
    @State private var errorMessage: String = ""
    @FocusState private var isPasswordFocused: Bool
    @FocusState private var isConfirmPasswordFocused: Bool
    
    private var storage = StorageService.shared
    
    private var isCreatingPassword: Bool {
        !storage.getBool(StorageKeys.cloudPasswordExists)
    }
    
    init(onPinCode: @escaping () -> Void, onKYC: @escaping () -> Void, onBackToLogin: @escaping () -> Void) {
        self.onPinCode = onPinCode
        self.onKYC = onKYC
        self.onBackToLogin = onBackToLogin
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
                VStack(alignment: .leading, spacing: 24) {
                    // Title
                    Text(isCreatingPassword ? "create_password".localized : "enter_password".localized)
                        .font(.custom("Urbanist", size: 24))
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.textPrimary)
                    
                    // Password Input
                    VStack(alignment: .leading, spacing: 8) {
                        Text("password".localized)
                            .font(.custom("Urbanist", size: 14))
                            .fontWeight(.medium)
                            .foregroundColor(AppColors.textPrimary)
                        
                        CustomInput(
                            text: $password,
                            placeholder: "enter_password_placeholder".localized,
                            textContentType: .password,
                            isSecure: true,
                            externalFocused: Binding(
                                get: { isPasswordFocused },
                                set: { isPasswordFocused = $0 }
                            )
                        )
                    }
                    
                    if isCreatingPassword {
                        // Confirm Password Input
                        VStack(alignment: .leading, spacing: 8) {
                            Text("confirm_password".localized)
                                .font(.custom("Urbanist", size: 14))
                                .fontWeight(.medium)
                                .foregroundColor(AppColors.textPrimary)
                            
                            CustomInput(
                                text: $confirmPassword,
                                placeholder: "confirm_password_placeholder".localized,
                                textContentType: .newPassword,
                                isSecure: true,
                                externalFocused: Binding(
                                    get: { isConfirmPasswordFocused },
                                    set: { isConfirmPasswordFocused = $0 }
                                )
                            )
                        }
                    }
                }
                .padding(24)
                .frame(maxWidth: .infinity)
                .background(AppColors.surface)
                .cornerRadius(24)
                .padding(.horizontal, 16)
                
                Spacer()
                
                // Bottom button
                GradientButton(
                    buttonText: "continue".localized,
                    onPress: verifyPassword,
                    disabled: password.isEmpty || (isCreatingPassword && (confirmPassword.isEmpty || password != confirmPassword)),
                    loading: isLoading
                )
                .padding(.horizontal, 24)
                .padding(.bottom, 12)

                Button(action: onBackToLogin) {
                    Text("back_to_login".localized)
                        .font(.urbanist(size: 15, weight: .medium))
                        .foregroundColor(AppColors.textSecondary)
                }
                .padding(.bottom, 40)
            }
        }
        .alert("error".localized, isPresented: $showError) {
            Button("ok".localized, role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }
    
    private func verifyPassword() {
        guard let phoneNumber = storage.get(StorageKeys.userPhoneNumber),
              let sessionToken = storage.get(StorageKeys.pendingSessionToken) else {
            errorMessage = "session_expired".localized
            showError = true
            return
        }
        
        if isCreatingPassword && password != confirmPassword {
            errorMessage = "passwords_dont_match".localized
            showError = true
            return
        }
        
        isLoading = true
        
        Task {
            do {
                let authService = AuthService.shared
                let response = try await authService.verifyPassword(
                    sessionToken: sessionToken,
                    phone: phoneNumber,
                    password: password
                )
                
                await MainActor.run {
                    isLoading = false
                    if let data = response.data {
                        // Store tokens
                        storage.authToken = data.accessToken
                        storage.refreshToken = data.refreshToken
                        
                        // Store KYC info
                        if let kyc = data.kyc {
                            storage.accountId = kyc.accountId
                            storage.kycProvided = kyc.kycProvided
                        } else if let kycProvided = data.kycProvided {
                            storage.kycProvided = kycProvided
                        }
                        
                        // Update app state (but don't set isAuthenticated yet - wait for PIN or KYC completion)
                        AppState.shared.accountId = storage.accountId
                        AppState.shared.kycProvided = storage.kycProvided
                        
                        // Navigate based on KYC status
                        if storage.kycProvided {
                            // KYC already provided, go to PIN code screen
                            onPinCode()
                        } else {
                            // KYC not provided, go to personal data screen
                            onKYC()
                        }
                    }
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
    
    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

#Preview("Create Password") {
    // Set up mock data for creating password
    let storage = StorageService.shared
    storage.setBool(false, forKey: StorageKeys.cloudPasswordExists)
    storage.set("998901234567", forKey: StorageKeys.userPhoneNumber)
    storage.set("mock_session_token", forKey: StorageKeys.pendingSessionToken)
    
    return PasswordScreenView(
        onPinCode: { print("Navigate to PIN code screen") },
        onKYC: { print("Navigate to KYC screen") },
        onBackToLogin: { print("Back to login") }
    )
    .environmentObject(AppState.shared)
}

#Preview("Enter Password") {
    // Set up mock data for entering password
    let storage = StorageService.shared
    storage.setBool(true, forKey: StorageKeys.cloudPasswordExists)
    storage.set("998901234567", forKey: StorageKeys.userPhoneNumber)
    storage.set("mock_session_token", forKey: StorageKeys.pendingSessionToken)
    
    return PasswordScreenView(
        onPinCode: { print("Navigate to PIN code screen") },
        onKYC: { print("Navigate to KYC screen") },
        onBackToLogin: { print("Back to login") }
    )
    .environmentObject(AppState.shared)
}
