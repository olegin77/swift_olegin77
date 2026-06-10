//
//  AuthFlowView.swift
//  tezco_ios
//
//  Clean MVVM: App shell — auth flow (splash → login → …).
//

import SwiftUI

struct AuthFlowView: View {
    @State private var currentScreen: AuthScreen = .splash
    private let storage = StorageService.shared

    enum AuthScreen {
        case splash
        case languageSelection
        case onboarding
        case login
        case otp
        case password
        case pinCode
        case biometricSetup
        case personalData
        case photoIdentity
    }

    var body: some View {
        NavigationStack {
            Group {
                switch currentScreen {
                case .splash:
                    SplashScreenView(onComplete: { currentScreen = .languageSelection })
                case .languageSelection:
                    LanguageSelectionScreenView(onComplete: { currentScreen = .onboarding })
                case .onboarding:
                    OnboardingScreenView(onComplete: { currentScreen = .login })
                case .login:
                    LoginScreenView(onOTP: { currentScreen = .otp })
                case .otp:
                    OTPScreenView(
                        onPassword: { currentScreen = .password },
                        onBack: { currentScreen = .login }
                    )
                case .password:
                    PasswordScreenView(
                        onPinCode: { currentScreen = .pinCode },
                        onKYC: {
                            storage.kycInProgress = true
                            currentScreen = .personalData
                        },
                        onBackToLogin: { currentScreen = .login }
                    )
                case .pinCode:
                    PinCodeScreenView(onComplete: {
                        if BiometricAuthService.shared.isAvailable {
                            currentScreen = .biometricSetup
                        } else {
                            AppState.shared.isAuthenticated = true
                        }
                    })
                case .biometricSetup:
                    BiometricSetupView(onComplete: {
                        AppState.shared.isAuthenticated = true
                    })
                case .personalData:
                    PersonalDataScreenView(
                        onComplete: { currentScreen = .photoIdentity },
                        onBackToLogin: { currentScreen = .login }
                    )
                case .photoIdentity:
                    PhotoIdentityScreenView(
                        onComplete: {
                            storage.kycPhotosSubmitted = true
                            currentScreen = .pinCode
                        },
                        onBackToLogin: { currentScreen = .login }
                    )
                }
            }
        }
        .onAppear {
            // AuthFlowView is only shown when account is not yet activated.
            // Resume at the right step based on how far registration progressed.
            guard currentScreen == .splash, storage.authToken != nil else { return }
            if storage.kycPhotosSubmitted {
                currentScreen = .pinCode
            } else if !storage.getPersonalData().isEmpty {
                // Personal data already submitted — resume at photo identity
                currentScreen = .photoIdentity
            } else {
                currentScreen = .personalData
            }
        }
    }
}
