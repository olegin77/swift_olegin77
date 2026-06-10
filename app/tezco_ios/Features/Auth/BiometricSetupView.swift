import SwiftUI

struct BiometricSetupView: View {
    let onComplete: () -> Void

    private let biometricService = BiometricAuthService.shared
    private let storage = StorageService.shared

    private var isFaceID: Bool { biometricService.biometricType == .faceID }

    var body: some View {
        ZStack {
            AppColors.appBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 32) {
                    Image(systemName: isFaceID ? "faceid" : "touchid")
                        .font(.system(size: 80, weight: .light))
                        .foregroundColor(AppColors.primaryButton)

                    VStack(spacing: 12) {
                        Text(isFaceID
                             ? "biometric.setup.title.faceID".localized
                             : "biometric.setup.title.touchID".localized)
                            .font(.urbanist(size: 28, weight: .bold))
                            .foregroundColor(AppColors.textPrimary)
                            .multilineTextAlignment(.center)

                        Text("biometric.setup.subtitle".localized)
                            .font(.urbanist(size: 16, weight: .regular))
                            .foregroundColor(AppColors.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 16)
                    }
                }
                .padding(.horizontal, 16)

                Spacer()

                VStack(spacing: 12) {
                    Button(action: handleEnable) {
                        Text("biometric.enable".localized)
                            .font(.urbanist(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(AppColors.primaryButton)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)

                    Button(action: onComplete) {
                        Text("biometric.notNow".localized)
                            .font(.urbanist(size: 16, weight: .medium))
                            .foregroundColor(AppColors.textSecondary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 48)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private func handleEnable() {
        biometricService.evaluate(
            reason: "biometric.reason".localized,
            onSuccess: {
                storage.biometricEnabled = true
                onComplete()
            },
            onFailure: { _ in
                onComplete()
            }
        )
    }
}
