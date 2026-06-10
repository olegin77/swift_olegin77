//
//  TransfersView.swift
//  tezco_ios
//
//  Clean MVVM: Redesigned Transfers tab. Uses TransfersViewModel.
//

import SwiftUI

struct TransfersView: View {
    @StateObject private var viewModel = TransfersViewModel()
    @ObservedObject private var localization = Localization.shared

    var body: some View {
        ZStack {
            AppColors.appBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                ModernHeader(
                    title: "transfers.title".localized,
                    showBackButton: false,
                    onBack: {}
                )
                .background(AppColors.appBackground)

                ScrollView {
                    VStack(spacing: 16) {
                        TransferTypeTabBar(
                            internalActive: viewModel.transferType == .`internal`,
                            onInternal: { viewModel.transferType = .`internal` },
                            onInternational: { viewModel.transferType = .international }
                        )
                        .padding(.horizontal, 16)

                        TransfersSearchBar(text: $viewModel.searchText)
                            .padding(.horizontal, 16)

                        // Quick Actions
                        VStack(spacing: 12) {
                            Text("transfers.quickTransfer".localized)
                                .font(.urbanist(size: 14, weight: .bold))
                                .foregroundColor(AppColors.textPrimary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 16)

                            HStack(spacing: 12) {
                                TransferQuickActionCard(
                                    icon: "arrow.up.circle.fill",
                                    title: "transfers.sendMoney".localized,
                                    subtitle: "transfers.toBankAccount".localized,
                                    action: {}
                                )
                                TransferQuickActionCard(
                                    icon: "arrow.down.circle.fill",
                                    title: "transfers.request".localized,
                                    subtitle: "transfers.fromContact".localized,
                                    action: {}
                                )
                            }
                            .padding(.horizontal, 16)
                        }

                        // Recent Recipients
                        VStack(spacing: 12) {
                            Text("transfers.recent".localized)
                                .font(.urbanist(size: 14, weight: .bold))
                                .foregroundColor(AppColors.textPrimary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 16)

                            if viewModel.recipients.isEmpty {
                                EmptyStateView(
                                    icon: "person.2.circle",
                                    title: "transfers.noRecipients".localized,
                                    subtitle: "",
                                    action: "transfers.sendMoney".localized,
                                    onAction: {}
                                )
                                .padding(.horizontal, 16)
                            } else {
                                VStack(spacing: 8) {
                                    ForEach(viewModel.recipients, id: \.id) { recipient in
                                        TransferRecipientRow(recipient: recipient)
                                            .padding(.horizontal, 16)
                                    }
                                }
                            }
                        }
                    }
                    .padding(.vertical, 16)
                    .padding(.bottom, 100)
                }
                .scrollIndicators(.hidden)
                .scrollContentBackground(.hidden)
                .background(Color.clear)
                .scrollDismissesKeyboard(.interactively)
                .dismissKeyboardOnTap()
            }
        }
        .onAppear {
            viewModel.onAppear()
        }
    }
}

// MARK: - Search Bar (Glass)

struct TransfersSearchBar: View {
    @Binding var text: String
    @ObservedObject private var localization = Localization.shared
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 12)
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 16))
                .foregroundColor(AppColors.textSecondary)
            TextField("search.placeholder".localized, text: $text)
                .font(.urbanist(size: 14, weight: .regular))
                .foregroundColor(AppColors.textPrimary)
                .tint(AppColors.textPrimary)
                .lineLimit(1)
        }
        .padding(.horizontal, 14)
        .frame(height: 44)
        .background {
            if reduceTransparency {
                shape.fill(Color(.secondarySystemBackground))
            } else if #available(iOS 26.0, *) {
                shape
                    .fill(Color.clear)
                    .glassEffect(in: shape)
            } else {
                shape.fill(.ultraThinMaterial)
            }
        }
        .overlay {
            shape
                .stroke(Color.white.opacity(GlassTokens.Stroke.subtleOpacity), lineWidth: GlassTokens.Stroke.width)
        }
    }
}

// MARK: - Transfer Type Tab Bar (Glass)

struct TransferTypeTabBar: View {
    let internalActive: Bool
    let onInternal: () -> Void
    let onInternational: () -> Void
    @ObservedObject private var localization = Localization.shared

    var body: some View {
        HStack(spacing: 0) {
            Button(action: onInternal) {
                VStack(spacing: 4) {
                    Text("transfers.internal".localized)
                        .font(.urbanist(size: 14, weight: .semibold))
                    if internalActive {
                        Capsule()
                            .fill(AppColors.Home.darkTeal)
                            .frame(height: 3)
                    }
                }
                .foregroundColor(internalActive ? AppColors.Home.darkTeal : AppColors.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            }
            .buttonStyle(.plain)

            Button(action: onInternational) {
                VStack(spacing: 4) {
                    Text("transfers.international".localized)
                        .font(.urbanist(size: 14, weight: .semibold))
                    if !internalActive {
                        Capsule()
                            .fill(AppColors.Home.darkTeal)
                            .frame(height: 3)
                    }
                }
                .foregroundColor(!internalActive ? AppColors.Home.darkTeal : AppColors.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            }
            .buttonStyle(.plain)
        }
        .glassCard(.surface)
        .padding(.horizontal, 0)
    }
}

// MARK: - Quick Action Card (Glass)

struct TransferQuickActionCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 32))
                    .foregroundColor(AppColors.Home.darkTeal)

                VStack(spacing: 2) {
                    Text(title)
                        .font(.urbanist(size: 14, weight: .semibold))
                        .foregroundColor(AppColors.textPrimary)
                    Text(subtitle)
                        .font(.urbanist(size: 12, weight: .regular))
                        .foregroundColor(AppColors.textSecondary)
                }
            }
            .frame(maxWidth: .infinity)
            .glassCard(.surface)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Recipient Row (Glass)

struct TransferRecipientRow: View {
    let recipient: RecipientDisplay
    var onTap: (() -> Void)?

    var body: some View {
        Button(action: { onTap?() }) {
            HStack(spacing: 12) {
                Circle()
                    .fill(AppColors.Home.darkTeal.opacity(0.12))
                    .frame(width: 44, height: 44)
                    .overlay(
                        Text(initials(for: recipient.name))
                            .font(.urbanist(size: 14, weight: .semibold))
                            .foregroundColor(AppColors.Home.darkTeal)
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text(recipient.name)
                        .font(.urbanist(size: 14, weight: .semibold))
                        .foregroundColor(AppColors.textPrimary)
                    Text(recipient.phone)
                        .font(.urbanist(size: 12, weight: .regular))
                        .foregroundColor(AppColors.textSecondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text(recipient.date)
                        .font(.urbanist(size: 12, weight: .medium))
                        .foregroundColor(AppColors.textSecondary)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(AppColors.textSecondary)
                }
            }
            .padding(12)
            .glassSurface(.surface, in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }

    private func initials(for name: String) -> String {
        name.split(separator: " ")
            .prefix(2)
            .compactMap { $0.first }
            .map(String.init)
            .joined()
    }
}
