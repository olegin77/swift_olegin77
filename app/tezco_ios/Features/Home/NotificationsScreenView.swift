//
//  NotificationsScreenView.swift
//  tezco_ios
//

import SwiftUI

struct NotificationsScreenView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            AppColors.appBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                Text("notifications.empty".localized)
                    .font(.urbanist(size: 16, weight: .regular))
                    .foregroundColor(AppColors.textSecondary)

                Spacer()
            }
        }
        .navigationTitle("notifications".localized)
        .navigationBarTitleDisplayMode(.inline)
    }
}
