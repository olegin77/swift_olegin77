//
//  ExchangeView.swift
//  tezco_ios
//
//  Clean MVVM: Redesigned Crypto Exchange screen
//

import SwiftUI

struct ExchangeView_Redesigned: View {
    @StateObject private var viewModel = ExchangeViewModel()
    @ObservedObject private var appTheme = AppTheme.shared
    @Environment(\.dismiss) private var dismiss
    /// When false, header back button is hidden (e.g. when pushed from Home — use nav bar back instead).
    var showBackButton: Bool = true

    var body: some View {
        ZStack {
            AppColors.appBackground
                .ignoresSafeArea()

            ZStack {
                AppColors.appBackground
                AppThemeBackground()
            }
            .ignoresSafeArea(edges: .top)

            VStack(spacing: 0) {
                // Header
                ModernHeader(
                    title: "crypto.exchange".localized,
                    showBackButton: showBackButton,
                    onBack: { dismiss() }
                )
                
                ScrollView {
                    VStack(spacing: 16) {
                        // Balance Section
                        ExchangeBalanceCard(
                            balance: viewModel.accountBalance,
                            isLoading: viewModel.isLoadingBalance,
                            maskedAddress: viewModel.maskedTronAddress,
                            onCopy: { viewModel.copyTronAddress() }
                        )

                        // Quick Actions
                        CryptoQuickActionsGrid(
                            onBuy: { /* Navigate to buy */ },
                            onSend: { /* Navigate to send */ },
                            onSwap: { /* Navigate to swap */ },
                            onHistory: { /* Navigate to history */ }
                        )

                        // History Section
                        HistorySection(
                            selectedFilter: $viewModel.historyFilter,
                            items: viewModel.historyItems,
                            isLoading: viewModel.isLoadingHistory,
                            onItemTap: { item in
                                viewModel.selectedHistoryItem = item
                            }
                        )
                    }
                    .padding(.vertical, 16)
                }
                .scrollIndicators(.hidden)
                .dismissKeyboardOnTap()
            }
        }
        .onAppear {
            viewModel.loadInitialData()
        }
        .enableSwipeBack()
    }
}

// MARK: - Exchange Balance Card

struct ExchangeBalanceCard: View {
    let balance: AccountBalance?
    let isLoading: Bool
    let maskedAddress: String?
    let onCopy: () -> Void
    
    var body: some View {
        GlassCard {
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("home.availableBalance".localized)
                            .font(.urbanist(size: 12, weight: .medium))
                            .foregroundColor(AppColors.textSecondary)
                        
                        if isLoading {
                            BalanceSkeleton()
                        } else if let balance = balance {
                            HStack(alignment: .lastTextBaseline, spacing: 4) {
                                Text(balance.balanceString)
                                    .font(.urbanist(size: 28, weight: .bold))
                                    .foregroundColor(AppColors.textPrimary)
                                Text(balance.asset)
                                    .font(.urbanist(size: 14, weight: .regular))
                                    .foregroundColor(AppColors.textSecondary)
                            }
                        } else {
                            HStack(alignment: .lastTextBaseline, spacing: 4) {
                                Text("0.00")
                                    .font(.urbanist(size: 28, weight: .bold))
                                    .foregroundColor(AppColors.textPrimary)
                                Text("USDT")
                                    .font(.urbanist(size: 14, weight: .regular))
                                    .foregroundColor(AppColors.textSecondary)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 8) {
                        if let masked = maskedAddress {
                            HStack(spacing: 8) {
                                Text(masked)
                                    .font(.urbanist(size: 12, weight: .regular))
                                    .foregroundColor(AppColors.textSecondary)
                                
                                Button(action: onCopy) {
                                    Image(systemName: "doc.on.doc")
                                        .font(.system(size: 14))
                                        .foregroundColor(AppColors.textPrimary)
                                }
                            }
                        }
                        
                        Image(systemName: "arrow.up.right.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(AppColors.textSecondary.opacity(0.6))
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 16)
    }
}

// MARK: - Crypto Quick Actions Grid

struct CryptoQuickActionsGrid: View {
    let onBuy: () -> Void
    let onSend: () -> Void
    let onSwap: () -> Void
    let onHistory: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            Text("crypto.quickActions".localized)
                .font(.urbanist(size: 14, weight: .bold))
                .foregroundColor(AppColors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
            
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    CryptoActionButton(
                        icon: "plus.circle.fill",
                        title: "crypto.buy".localized,
                        color: AppColors.Home.darkTeal,
                        action: onBuy
                    )
                    
                    CryptoActionButton(
                        icon: "arrow.up.circle.fill",
                        title: "crypto.send".localized,
                        color: Color(hex: "#FF671D"),
                        action: onSend
                    )
                }
                
                HStack(spacing: 8) {
                    CryptoActionButton(
                        icon: "arrow.left.arrow.right.circle.fill",
                        title: "crypto.swap".localized,
                        color: Color(hex: "#00D084"),
                        action: onSwap
                    )
                    
                    CryptoActionButton(
                        icon: "clock.fill",
                        title: "crypto.history".localized,
                        color: Color(hex: "#9B59B6"),
                        action: onHistory
                    )
                }
            }
            .padding(.horizontal, 16)
        }
    }
}

// MARK: - Crypto Action Button

struct CryptoActionButton: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 28))
                    .foregroundColor(.white)
                
                Text(title)
                    .font(.urbanist(size: 12, weight: .semibold))
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(color)
            .cornerRadius(14)
        }
    }
}

// MARK: - History Section

struct HistorySection: View {
    @Binding var selectedFilter: CryptoHistoryFilter
    let items: [CryptoHistoryItem]
    let isLoading: Bool
    let onItemTap: (CryptoHistoryItem) -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("crypto.recentTransactions".localized)
                    .font(.urbanist(size: 14, weight: .bold))
                    .foregroundColor(AppColors.textPrimary)
                
                Spacer()
                
                Menu {
                    ForEach(CryptoHistoryFilter.allCases, id: \.self) { filter in
                        Button(action: { selectedFilter = filter }) {
                            HStack {
                                Text(filter.localized)
                                if filter == selectedFilter {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(selectedFilter.localized)
                            .font(.urbanist(size: 12, weight: .semibold))
                            .foregroundColor(AppColors.Home.darkTeal)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(AppColors.Home.darkTeal)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(AppColors.Home.darkTeal.opacity(0.1))
                    .cornerRadius(8)
                }
            }
            .padding(.horizontal, 16)
            
            if isLoading {
                ForEach(0..<3, id: \.self) { _ in
                    HistoryItemSkeleton()
                        .padding(.horizontal, 16)
                }
            } else if items.isEmpty {
                EmptyStateView(
                    icon: "clock.badge",
                    title: "crypto.noTransactions".localized,
                    subtitle: "crypto.noTransactionsSubtitle".localized,
                    action: nil,
                    onAction: nil
                )
                .padding(.horizontal, 16)
            } else {
                VStack(spacing: 8) {
                    ForEach(items, id: \.id) { item in
                        HistoryItemRow(item: item, onTap: { onItemTap(item) })
                            .padding(.horizontal, 16)
                    }
                }
            }
        }
    }
}

// MARK: - History Item Row

struct HistoryItemRow: View {
    let item: CryptoHistoryItem
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Image(systemName: iconForType(item.type))
                    .font(.system(size: 24))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(colorForType(item.type))
                    .cornerRadius(12)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.operationTitle)
                        .font(.urbanist(size: 14, weight: .semibold))
                        .foregroundColor(AppColors.textPrimary)
                    
                    Text(item.createdAt.formatted(date: .abbreviated, time: .shortened))
                        .font(.urbanist(size: 12, weight: .regular))
                        .foregroundColor(AppColors.textSecondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text(item.amount)
                        .font(.urbanist(size: 14, weight: .semibold))
                        .foregroundColor(amountColorForType(item.type))
                    
                    if let desc = item.statusDescription, !desc.isEmpty {
                        Text(desc)
                            .font(.urbanist(size: 12, weight: .regular))
                            .foregroundColor(AppColors.textSecondary)
                    } else {
                        Text(item.status)
                            .font(.urbanist(size: 12, weight: .regular))
                            .foregroundColor(AppColors.textSecondary)
                    }
                }
            }
            .padding(12)
            .background(Color.white)
            .cornerRadius(12)
        }
    }
    
    private func iconForType(_ type: CryptoHistoryType) -> String {
        switch type {
        case .deposit: return "arrow.down.circle.fill"
        case .payment: return "arrow.right.circle.fill"
        case .withdrawal: return "arrow.up.circle.fill"
        case .transfer: return "arrow.left.arrow.right.circle.fill"
        }
    }
    
    private func colorForType(_ type: CryptoHistoryType) -> Color {
        switch type {
        case .deposit: return Color(hex: "#00D084")
        case .withdrawal: return Color(hex: "#FF671D")
        case .transfer: return AppColors.Home.darkTeal
        case .payment: return Color(hex: "#9B59B6")
        }
    }
    
    private func amountColorForType(_ type: CryptoHistoryType) -> Color {
        switch type {
        case .deposit: return Color(hex: "#00D084")
        default: return AppColors.textPrimary
        }
    }
}

// MARK: - History Item Skeleton

struct HistoryItemSkeleton: View {
    @State private var opacity: Double = 0.3
    
    var body: some View {
        HStack(spacing: 12) {
            Rectangle()
                .fill(AppColors.lightSkeleton)
                .frame(width: 44, height: 44)
                .cornerRadius(12)
                .opacity(opacity)
            
            VStack(alignment: .leading, spacing: 6) {
                Rectangle()
                    .fill(AppColors.lightSkeleton)
                    .frame(height: 12)
                    .cornerRadius(6)
                    .opacity(opacity)
                
                Rectangle()
                    .fill(AppColors.lightSkeleton)
                    .frame(height: 10)
                    .frame(maxWidth: 100, alignment: .leading)
                    .cornerRadius(5)
                    .opacity(opacity)
            }
            
            Spacer()
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(12)
        .onAppear {
            withAnimation(
                Animation.easeInOut(duration: 1.0)
                    .repeatForever(autoreverses: true)
            ) {
                opacity = 0.7
            }
        }
    }
}

// MARK: - Helper Models

enum CryptoTransactionType {
    case deposit, withdrawal, transfer, exchange
    
    var icon: String {
        switch self {
        case .deposit: return "arrow.down.circle.fill"
        case .withdrawal: return "arrow.up.circle.fill"
        case .transfer: return "arrow.left.arrow.right.circle.fill"
        case .exchange: return "repeat.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .deposit: return Color(hex: "#00D084")
        case .withdrawal: return Color(hex: "#FF671D")
        case .transfer: return AppColors.Home.darkTeal
        case .exchange: return Color(hex: "#9B59B6")
        }
    }
    
    var displayName: String {
        switch self {
        case .deposit: return "Deposit"
        case .withdrawal: return "Withdrawal"
        case .transfer: return "Transfer"
        case .exchange: return "Exchange"
        }
    }
    
    var amountColor: Color {
        switch self {
        case .deposit: return Color(hex: "#00D084")
        default: return AppColors.textPrimary
        }
    }
}
