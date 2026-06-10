import SwiftUI

struct LoginScreenView: View {
    let onOTP: () -> Void

    @EnvironmentObject var appState: AppState
    @ObservedObject private var localization = Localization.shared

    // Raw digits (for API)
    @State private var phoneDigits: String = ""

    // Formatted text (for UI)
    @State private var phoneText: String = ""

    @State private var isRegistering: Bool = false
    @State private var isTermsAccepted: Bool = false
    @State private var isLoading: Bool = false
    @State private var showError: Bool = false
    @State private var errorMessage: String = ""

    // MARK: - Validation

    private var isPrimaryActionDisabled: Bool {
        if phoneDigits.count != PhoneFormatter.maxDigits { return true }
        if !isRegistering && !isTermsAccepted { return true }
        return false
    }

    // MARK: - UI

    var body: some View {
        ZStack {
            AppColors.appBackground
                .ignoresSafeArea()
                .onTapGesture {
                    hideKeyboard()
                }

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 20) {

                    // Header
                    VStack(alignment: .leading, spacing: 6) {
                        Text(isRegistering ? "create_account".localized : "welcome_back".localized)
                            .font(.custom("Urbanist", size: 32))
                            .fontWeight(.bold)
                            .foregroundColor(AppColors.textPrimary)

                        Text(isRegistering ? "register_with_phone".localized : "login_with_phone".localized)
                            .font(.custom("Urbanist", size: 16))
                            .foregroundColor(AppColors.textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    // Form
                    VStack(spacing: 14) {

                        VStack(alignment: .leading, spacing: 8) {

                            Text("phone_number".localized)
                                .font(.custom("Urbanist", size: 14))
                                .fontWeight(.semibold)
                                .foregroundColor(AppColors.textPrimary)

                            // ✅ FIXED INPUT
                            CustomInput(
                                text: $phoneText,
                                placeholder: PhoneFormatter.pattern,
                                prefix: "+998",
                                keyboardType: .phonePad,
                                textContentType: .telephoneNumber,
                                maxLength: PhoneFormatter.maxDigits + 3,
                                formatWhileTyping: { value in
                                    let digits = PhoneFormatter.parse(value)
                                    phoneDigits = digits
                                    return PhoneFormatter.format(digits: digits)
                                }
                            )
                        }

                        // Terms
                        if !isRegistering {
                            HStack(alignment: .top, spacing: 10) {

                                Button(action: {
                                    isTermsAccepted.toggle()
                                }) {
                                    Image(systemName: isTermsAccepted
                                          ? "checkmark.circle.fill"
                                          : "circle")
                                        .font(.system(size: 20))
                                        .foregroundColor(
                                            isTermsAccepted
                                            ? AppColors.primaryButton
                                            : AppColors.textSecondary
                                        )
                                }

                                Text("terms_agreement".localized)
                                    .font(.custom("Urbanist", size: 14))
                                    .foregroundColor(AppColors.textSecondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(16)
                    .background(AppColors.surface)
                    .cornerRadius(24)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(AppColors.border, lineWidth: 1)
                    )
                }
                .padding(.horizontal, 20)

                Spacer()

                // Bottom actions
                VStack(spacing: 14) {

                    GradientButton(
                        buttonText: isRegistering
                        ? "continue".localized
                        : "login".localized,

                        onPress: handleSubmit,
                        disabled: isPrimaryActionDisabled,
                        loading: isLoading
                    )

                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            isRegistering.toggle()
                        }
                    }) {
                        Text(
                            isRegistering
                            ? "already_have_account".localized
                            : "dont_have_account".localized
                        )
                        .font(.custom("Urbanist", size: 14))
                        .foregroundColor(AppColors.primaryButton)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 16)
                .background(AppColors.appBackground)
            }
        }

        // Error Alert
        .alert("error".localized, isPresented: $showError) {
            Button("ok".localized, role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }

    // MARK: - Logic

    private func handleSubmit() {
        guard !isPrimaryActionDisabled else { return }

        let phoneForApi = "998\(phoneDigits)"
        isLoading = true

        Task {
            do {
                let authService = AuthService.shared
                _ = try await authService.signup(phone: phoneForApi)

                await MainActor.run {
                    isLoading = false

                    StorageService.shared.set(
                        phoneForApi,
                        forKey: StorageKeys.userPhoneNumber
                    )

                    onOTP()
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
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
    }
}
