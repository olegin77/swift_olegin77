//
//  PinCodeScreenView.swift
//  tezco_ios
//
//  PIN entry: create (with confirm) or enter. Redesigned with ModernHeader and glass card.
//  Biometric button (Face ID / Touch ID) shown near 0 when entering PIN and biometric is enabled.
//

import SwiftUI
import LocalAuthentication

struct PinCodeScreenView: View {
    let onComplete: () -> Void
    var showBackButton: Bool = false
    var onBack: (() -> Void)? = nil
    var showForgotPin: Bool = false

    @State private var pinCode: String = ""
    @State private var firstPin: String = ""
    @State private var isCreatingPin: Bool = true
    @State private var isConfirming: Bool = false
    @State private var showError: Bool = false
    @State private var errorMessage: String = ""
    var body: some View {
        ZStack {
            AppColors.appBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                ModernHeader(
                    title: "pin_code".localized,
                    showBackButton: showBackButton,
                    onBack: { onBack?() }
                )
                .background(AppColors.appBackground)

                VStack(spacing: 0) {
                    Spacer()

                    VStack(alignment: .center, spacing: 28) {
                        Text(isCreatingPin ? "create_pin".localized : "enter_pin".localized)
                            .font(.urbanist(size: 24, weight: .bold))
                            .foregroundColor(AppColors.textPrimary)

                        Text(currentDescription)
                            .font(.urbanist(size: 16, weight: .regular))
                            .foregroundColor(AppColors.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                            .animation(.easeInOut(duration: 0.3), value: isConfirming)

                        PINInputBoxes(pinCode: $pinCode)
                            .padding(.top, 8)
                            .transition(.opacity.combined(with: .scale))

                        if showError {
                            Text(errorMessage)
                                .font(.urbanist(size: 14, weight: .medium))
                                .foregroundColor(AppColors.red)
                                .multilineTextAlignment(.center)
                                .padding(.top, 12)
                        }
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity)
                    .glassCard(.surface)
                    .padding(.horizontal, 16)

                    Spacer()

                    pinPad
                        .padding(.horizontal, 24)

                    if showForgotPin && !isCreatingPin {
                        Button {
                            AppState.shared.logout()
                        } label: {
                            Text("pin.forgot".localized)
                                .font(.urbanist(size: 15, weight: .medium))
                                .foregroundColor(AppColors.textSecondary)
                                .underline()
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 16)
                    }

                    Spacer().frame(height: 48)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .enableSwipeBack(enable: showBackButton)
        .onAppear {
            isCreatingPin = !StorageService.shared.pinCodeSet
            let canUseBiometric = !isCreatingPin && StorageService.shared.biometricEnabled && BiometricAuthService.shared.isAvailable
            if canUseBiometric {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    handleBiometricTap()
                }
            }
        }
    }

    private var currentDescription: String {
        if isConfirming {
            return "confirm_pin_description".localized
        }
        return isCreatingPin ? "create_pin_description".localized : "enter_pin_description".localized
    }

    private var pinPad: some View {
        VStack(spacing: 12) {
            ForEach(0..<3) { row in
                HStack(spacing: 12) {
                    ForEach(1..<4) { col in
                        let number = row * 3 + col
                        NumberPadButton(number: "\(number)") {
                            handleNumberTap("\(number)")
                        }
                    }
                }
            }
            HStack(spacing: 12) {
                if showBiometricButton {
                    BiometricPadButton(onTap: handleBiometricTap)
                } else {
                    Color.clear
                        .frame(width: 76, height: 76)
                }
                NumberPadButton(number: "0") {
                    handleNumberTap("0")
                }
                DeleteButton { handleDelete() }
            }
        }
    }

    private var showBiometricButton: Bool {
        !isCreatingPin && StorageService.shared.biometricEnabled && BiometricAuthService.shared.isAvailable
    }

    private func handleBiometricTap() {
        let reason = "biometric.reason".localized
        BiometricAuthService.shared.evaluate(reason: reason, onSuccess: {
            DispatchQueue.main.async { onComplete() }
        }, onFailure: { _ in
            // User cancelled or failed; stay on PIN screen
        })
    }

    private func handleNumberTap(_ number: String) {
        guard pinCode.count < 4 else { return }

        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            pinCode += number
        }

        guard pinCode.count == 4 else { return }

        if isCreatingPin && !isConfirming {
            firstPin = pinCode
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    isConfirming = true
                    pinCode = ""
                }
            }
        } else if isCreatingPin && isConfirming {
            if pinCode == firstPin {
                savePinCode()
            } else {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showError = true
                    errorMessage = "pins_dont_match".localized
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        pinCode = ""
                        firstPin = ""
                        isConfirming = false
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        withAnimation { showError = false }
                    }
                }
            }
        } else {
            verifyPinCode()
        }
    }

    private func handleDelete() {
        if !pinCode.isEmpty {
            withAnimation(.spring(response: 0.2, dampingFraction: 0.8)) {
                pinCode = String(pinCode.dropLast())
            }
        }
    }

    private func savePinCode() {
        let storage = StorageService.shared
        storage.set(pinCode, forKey: StorageKeys.pinCodeSet + "_value")
        storage.setBool(true, forKey: StorageKeys.pinCodeSet)
        storage.set("enabled", forKey: StorageKeys.pinCodeSet + "_status")
        storage.set("1", forKey: StorageKeys.pinJustCreated)
        storage.registrationCompleted = true
        storage.kycInProgress = false
        DispatchQueue.main.async { onComplete() }
    }

    private func verifyPinCode() {
        let storedPin = StorageService.shared.get(StorageKeys.pinCodeSet + "_value") ?? ""

        if pinCode == storedPin {
            // Defer to next run loop so the button gesture completes and avoids "System gesture gate timed out"
            DispatchQueue.main.async { onComplete() }
        } else {
            withAnimation(.easeInOut(duration: 0.2)) {
                showError = true
                errorMessage = "wrong_pin".localized
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    pinCode = ""
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    withAnimation { showError = false }
                }
            }
        }
    }
}

// MARK: - PIN Input Boxes

struct PINInputBoxes: View {
    @Binding var pinCode: String

    var body: some View {
        let chars = Array(pinCode)
        HStack(spacing: 14) {
            ForEach(0..<4, id: \.self) { index in
                let digitStr = index < chars.count ? String(chars[index]) : ""
                PINBox(
                    digit: digitStr,
                    isActive: index == chars.count && chars.count < 4
                )
            }
        }
    }
}

// MARK: - PIN Box

struct PINBox: View {
    let digit: String
    let isActive: Bool
    @State private var cursorOpacity: Double = 0.8

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(AppColors.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(isActive ? AppColors.primaryButton : AppColors.border, lineWidth: isActive ? 2 : 1)
                )
                .animation(.easeInOut(duration: 0.2), value: isActive)

            if !digit.isEmpty {
                Circle()
                    .fill(AppColors.textPrimary)
                    .frame(width: 14, height: 14)
                    .transition(.scale.combined(with: .opacity))
            } else if isActive {
                Rectangle()
                    .fill(AppColors.primaryButton)
                    .frame(width: 2, height: 22)
                    .opacity(cursorOpacity)
                    .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: cursorOpacity)
                    .onAppear { cursorOpacity = 0.2 }
            }
        }
        .frame(maxWidth: 72, maxHeight: 72)
        .aspectRatio(1, contentMode: .fit)
    }
}

// MARK: - Number Pad Button

struct NumberPadButton: View {
    let number: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(number)
                .font(.urbanist(size: 28, weight: .medium))
                .foregroundColor(AppColors.textPrimary)
                .frame(width: 76, height: 76)
                .background(AppColors.surface)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(AppColors.border, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Delete Button

struct DeleteButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "delete.backward")
                .font(.system(size: 22, weight: .medium))
                .foregroundColor(AppColors.textPrimary)
                .frame(width: 76, height: 76)
                .background(AppColors.surface)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(AppColors.border, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Biometric Button (Face ID / Touch ID) – same size as number pad button

struct BiometricPadButton: View {
    let onTap: () -> Void

    private var iconName: String {
        BiometricAuthService.shared.biometricType == .faceID ? "faceid" : "touchid"
    }

    var body: some View {
        Button(action: onTap) {
            Image(systemName: iconName)
                .font(.system(size: 28, weight: .medium))
                .foregroundColor(AppColors.textPrimary)
                .frame(width: 76, height: 76)
                .background(AppColors.surface)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(AppColors.border, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        PinCodeScreenView(onComplete: { })
    }
}
