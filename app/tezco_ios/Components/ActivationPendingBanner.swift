import SwiftUI

struct ActivationPendingBanner: View {
    @State private var dotIndex = 0
    @State private var dotTask: Task<Void, Never>?

    var body: some View {
        HStack(spacing: 12) {
            // Animated dots
            HStack(spacing: 5) {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(Color.orange)
                        .frame(width: 7, height: 7)
                        .scaleEffect(dotIndex == i ? 1.3 : 0.7)
                        .opacity(dotIndex == i ? 1.0 : 0.35)
                        .animation(.easeInOut(duration: 0.4), value: dotIndex)
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("activation.title".localized)
                    .font(.urbanist(size: 13, weight: .bold))
                    .foregroundColor(AppColors.textPrimary)
                Text("activation.waiting".localized)
                    .font(.urbanist(size: 12, weight: .regular))
                    .foregroundColor(AppColors.textSecondary)
            }

            Spacer()

            Image(systemName: "clock.fill")
                .font(.system(size: 15))
                .foregroundColor(.orange)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.orange.opacity(0.08))
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color.orange.opacity(0.25)),
            alignment: .bottom
        )
        .onAppear { startDots() }
        .onDisappear { dotTask?.cancel() }
    }

    private func startDots() {
        dotTask = Task {
            var i = 0
            while !Task.isCancelled {
                await MainActor.run { dotIndex = i % 3 }
                i += 1
                try? await Task.sleep(nanoseconds: 500_000_000)
            }
        }
    }
}
