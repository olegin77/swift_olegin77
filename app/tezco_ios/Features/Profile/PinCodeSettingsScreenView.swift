//
//  PinCodeSettingsScreenView.swift
//  tezco_ios
//
//  PIN code and biometric toggles. Matches Profile glass design.
//

import SwiftUI
import LocalAuthentication

struct PinCodeSettingsScreenView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var biometricEnabled: Bool = false
    @State private var showChangePinScreen: Bool = false

    private let storage = StorageService.shared

    var body: some View {
        ZStack {
            AppColors.appBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 16) {
                        ProfileSection(title: "pinCodeSettings.title".localized) {
                            ProfileMenuItem(
                                title: "pinCodeSettings.changePin".localized,
                                icon: "lock",
                                onPress: { showChangePinScreen = true }
                            )
                            ProfileMenuSwitch(
                                title: "pinCodeSettings.useBiometric".localized,
                                icon: nil,
                                systemImage: BiometricAuthService.shared.biometricType == .faceID ? "faceid" : "touchid",
                                value: $biometricEnabled
                            )
                            .disabled(!BiometricAuthService.shared.isAvailable)
                        }
                    }
                    .padding(.vertical, 16)
                    .padding(.bottom, 100)
                }
                .scrollIndicators(.hidden)
                .scrollContentBackground(.hidden)
                .background(Color.clear)
            }
        }
        .navigationTitle("pinCodeSettings.title".localized)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { biometricEnabled = storage.biometricEnabled }
        .onChange(of: biometricEnabled) { _, newValue in
            storage.biometricEnabled = newValue
        }
        .navigationDestination(isPresented: $showChangePinScreen) {
            ChangePinCodeScreenView(onComplete: {
                showChangePinScreen = false
            })
        }
    }
}
