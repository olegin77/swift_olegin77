//
//  ChangePinCodeScreenView.swift
//  tezco_ios
//
//  Change PIN flow: enter current PIN → enter new PIN → confirm new PIN → save.
//

import SwiftUI

enum ChangePinStep {
    case enterCurrent
    case enterNew
    case confirmNew
}

struct ChangePinCodeScreenView: View {
    let onComplete: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var step: ChangePinStep = .enterCurrent
    @State private var pinCode: String = ""
    @State private var firstNewPin: String = ""
    @State private var showError: Bool = false
    @State private var errorMessage: String = ""

    private let storage = StorageService.shared

    var body: some View {
        ZStack {
            AppColors.appBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                VStack(spacing: 0) {
                    Spacer()

                    VStack(alignment: .center, spacing: 28) {
                        Text(stepTitle)
                            .font(.urbanist(size: 24, weight: .bold))
                            .foregroundColor(AppColors.textPrimary)

                        Text(stepDescription)
                            .font(.urbanist(size: 16, weight: .regular))
                            .foregroundColor(AppColors.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)

                        PINInputBoxes(pinCode: $pinCode)
                            .padding(.top, 8)

                        Text(errorMessage)
                            .font(.urbanist(size: 14, weight: .medium))
                            .foregroundColor(AppColors.red)
                            .multilineTextAlignment(.center)
                            .padding(.top, 12)
                            .opacity(showError ? 1 : 0)
                    }
                    .padding(28)
                    .frame(maxWidth: .infinity)
                    .glassCard(.surface)
                    .padding(.horizontal, 16)
                    .animation(.none, value: step)

                    Spacer()

                    pinPad
                        .padding(.horizontal, 24)
                        .padding(.bottom, 100)
                }
            }
        }
        .navigationTitle("change_pin_title".localized)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var stepTitle: String {
        switch step {
        case .enterCurrent: return "change_pin_enter_current".localized
        case .enterNew: return "change_pin_enter_new".localized
        case .confirmNew: return "change_pin_confirm_new".localized
        }
    }

    private var stepDescription: String {
        switch step {
        case .enterCurrent: return "change_pin_enter_current_description".localized
        case .enterNew: return "change_pin_enter_new_description".localized
        case .confirmNew: return "change_pin_confirm_new_description".localized
        }
    }

    private var pinPad: some View {
        VStack(spacing: 16) {
            ForEach(0..<3) { row in
                HStack(spacing: 16) {
                    ForEach(1..<4) { col in
                        let number = row * 3 + col
                        NumberPadButton(number: "\(number)") {
                            handleNumberTap("\(number)")
                        }
                    }
                }
            }
            HStack(spacing: 16) {
                Spacer().frame(width: 76)
                NumberPadButton(number: "0") {
                    handleNumberTap("0")
                }
                DeleteButton { handleDelete() }
            }
        }
    }

    private func handleNumberTap(_ number: String) {
        guard pinCode.count < 4 else { return }
        pinCode += number
        guard pinCode.count == 4 else { return }

        switch step {
        case .enterCurrent:
            verifyCurrentPin()
        case .enterNew:
            firstNewPin = pinCode
            pinCode = ""
            showError = false
            step = .confirmNew
        case .confirmNew:
            if pinCode == firstNewPin {
                saveNewPinCode()
                onComplete()
            } else {
                errorMessage = "pins_dont_match".localized
                showError = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    pinCode = ""
                    firstNewPin = ""
                    step = .enterNew
                    showError = false
                }
            }
        }
    }

    private func handleDelete() {
        guard !pinCode.isEmpty else { return }
        pinCode = String(pinCode.dropLast())
    }

    private func verifyCurrentPin() {
        let storedPin = storage.get(StorageKeys.pinCodeSet + "_value") ?? ""
        if pinCode == storedPin {
            pinCode = ""
            showError = false
            step = .enterNew
        } else {
            errorMessage = "wrong_pin".localized
            showError = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                pinCode = ""
                showError = false
            }
        }
    }

    private func saveNewPinCode() {
        storage.set(firstNewPin, forKey: StorageKeys.pinCodeSet + "_value")
        storage.setBool(true, forKey: StorageKeys.pinCodeSet)
        storage.set("enabled", forKey: StorageKeys.pinCodeSet + "_status")
    }
}
