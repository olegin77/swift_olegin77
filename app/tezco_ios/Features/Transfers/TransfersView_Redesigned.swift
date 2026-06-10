//
//  TransfersView.swift
//  tezco_ios
//
//  Clean MVVM: Redesigned Transfers screen with modern layout
//

import SwiftUI

struct TransfersView_Redesigned: View {
    @StateObject private var viewModel = TransfersViewModel()

    var body: some View {
        ZStack {
            AppColors.appBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                ModernHeader(
                    title: "Transfers",
                    showBackButton: false,
                    onBack: {}
                )
                .background(AppColors.appBackground)

                ScrollView {
                    VStack(spacing: 16) {
                        // Transfer Type Tabs
                        TransferTypeTabBar(
                            internalActive: viewModel.transferType == .`internal`,
                            onInternal: { viewModel.transferType = .`internal` },
                            onInternational: { viewModel.transferType = .international }
                        )

                        // Search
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
                                // Send Money
                                ModernActionCard(
                                    icon: "arrow.up.circle.fill",
                                    title: "transfers.sendMoney".localized,
                                    subtitle: "transfers.toBankAccount".localized,
                                    action: { /* Navigate to send */ }
                                )
                                
                                // Request Money
                                ModernActionCard(
                                    icon: "arrow.down.circle.fill",
                                    title: "transfers.request".localized,
                                    subtitle: "transfers.fromContact".localized,
                                    action: { /* Navigate to request */ }
                                )
                            }
                            .padding(.horizontal, 16)
                        }

                        // Recent Recipients
                        if !viewModel.recipients.isEmpty {
                            VStack(spacing: 12) {
                                Text("transfers.recent".localized)
                                    .font(.urbanist(size: 14, weight: .bold))
                                    .foregroundColor(AppColors.textPrimary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, 16)
                                
                                VStack(spacing: 8) {
                                    ForEach(viewModel.recipients, id: \.id) { recipient in
                                        RecipientRow(recipient: recipient)
                                    }
                                }
                                .padding(.horizontal, 16)
                            }
                        } else {
                            EmptyStateView(
                                icon: "person.2.circle",
                                title: "transfers.noRecipients".localized,
                                subtitle: "transfers.noRecipientsSubtitle".localized,
                                action: "transfers.sendMoney".localized,
                                onAction: { /* Navigate to send */ }
                            )
                            .padding(.horizontal, 16)
                        }
                    }
                    .padding(.vertical, 16)
                    .padding(.bottom, 32)
                }
                .scrollIndicators(.hidden)
            }
        }
        .onAppear {
            viewModel.onAppear()
        }
    }
}

// MARK: - Action Card

struct ModernActionCard: View {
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
            .padding(16)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(AppColors.border, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Recipient Row

struct RecipientRow: View {
    let recipient: RecipientDisplay
    var onTap: (() -> Void)?
    
    var body: some View {
        Button(action: { onTap?() }) {
            HStack(spacing: 12) {
                Circle()
                    .fill(AppColors.Home.darkTeal.opacity(0.1))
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
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(AppColors.textSecondary)
            }
            .padding(12)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(AppColors.border, lineWidth: 1)
            )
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
