//
//  BiometricAuthService.swift
//  tezco_ios
//
//  Face ID / Touch ID via LocalAuthentication.
//

import Foundation
import LocalAuthentication

enum BiometricType {
    case none
    case faceID
    case touchID

    var unlockPromptTitle: String {
        switch self {
        case .none: return ""
        case .faceID: return "biometric.unlockFaceID".localized
        case .touchID: return "biometric.unlockTouchID".localized
        }
    }
}

@MainActor
final class BiometricAuthService {
    static let shared = BiometricAuthService()

    private init() {}

    /// Whether the device supports and can use biometrics (Face ID or Touch ID).
    var isAvailable: Bool {
        var error: NSError?
        return LAContext().canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }

    /// Current biometric type if available.
    var biometricType: BiometricType {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            return .none
        }
        switch context.biometryType {
        case .faceID: return .faceID
        case .touchID: return .touchID
        default: return .none
        }
    }

    /// Presents system biometric prompt. Calls `onSuccess` on success, `onFailure` on failure/cancel.
    /// A fresh LAContext is created for each evaluation as required by Apple.
    func evaluate(reason: String, onSuccess: @escaping () -> Void, onFailure: @escaping (Error?) -> Void) {
        let context = LAContext()
        context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, error in
            Task { @MainActor in
                if success {
                    onSuccess()
                } else {
                    onFailure(error)
                }
            }
        }
    }
}
