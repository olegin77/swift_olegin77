import SwiftUI

struct AccountActivationView: View {
    var onActivated: () -> Void
    var onBackToLogin: (() -> Void)? = nil

    @State private var pollingTask: Task<Void, Never>?
    @State private var dotIndex = 0

    private let storage = StorageService.shared
    private let accountService = AccountService.shared

    var body: some View {
        ZStack {
            AppColors.appBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Icon
                ZStack {
                    Circle()
                        .fill(AppColors.Home.darkTeal.opacity(0.1))
                        .frame(width: 110, height: 110)
                    Image(systemName: "person.badge.clock.fill")
                        .font(.system(size: 46, weight: .light))
                        .foregroundColor(AppColors.Home.darkTeal)
                }
                .padding(.bottom, 32)

                // Title + description
                Text("activation.title".localized)
                    .font(.urbanist(size: 26, weight: .bold))
                    .foregroundColor(AppColors.textPrimary)
                    .padding(.bottom, 12)

                Text("activation.desc".localized)
                    .font(.urbanist(size: 15, weight: .regular))
                    .foregroundColor(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .padding(.bottom, 40)

                // Animated dots
                HStack(spacing: 10) {
                    ForEach(0..<3, id: \.self) { i in
                        Circle()
                            .fill(AppColors.Home.darkTeal)
                            .frame(width: 10, height: 10)
                            .scaleEffect(dotIndex == i ? 1.3 : 0.8)
                            .opacity(dotIndex == i ? 1.0 : 0.3)
                            .animation(.easeInOut(duration: 0.4), value: dotIndex)
                    }
                }
                .padding(.bottom, 16)

                Text("activation.waiting".localized)
                    .font(.urbanist(size: 13, weight: .regular))
                    .foregroundColor(AppColors.textSecondary)

                Spacer()
                Spacer()

                // Back to login
                Button {
                    pollingTask?.cancel()
                    onBackToLogin?()
                } label: {
                    Text("back_to_login".localized)
                        .font(.urbanist(size: 15, weight: .bold))
                        .foregroundColor(AppColors.Home.darkTeal)
                }
                .padding(.bottom, 36)
            }
        }
        .navigationBarHidden(true)
        .onAppear { startPolling() }
        .onDisappear { pollingTask?.cancel() }
    }

    // MARK: - Polling

    private func startPolling() {
        pollingTask = Task {
            var tick = 0
            while !Task.isCancelled {
                // Animate dot
                await MainActor.run { dotIndex = tick % 3 }
                tick += 1

                await checkStatus()

                // 3-second interval split into 6 × 0.5s ticks so dots animate smoothly
                for _ in 0..<5 {
                    try? await Task.sleep(nanoseconds: 500_000_000)
                    if Task.isCancelled { return }
                    await MainActor.run { dotIndex = tick % 3 }
                    tick += 1
                }
            }
        }
    }

    private func checkStatus() async {
        guard let accountId = storage.accountId ?? AppState.shared.accountId else { return }
        do {
            let resp = try await accountService.getAccountStatus(accountId: accountId)
            guard let data = resp.data, data.isActivated else { return }

            // Store status
            storage.accountStatus = data.status
            AppState.shared.accountStatus = data.status
            if data.status.lowercased() == "enabled" {
                AppState.shared.kycProvided = true
                storage.kycProvided = true
            }

            storage.kycPhotosSubmitted = false
            pollingTask?.cancel()
            await MainActor.run { onActivated() }
        } catch {
            // Network error — keep polling
        }
    }
}
