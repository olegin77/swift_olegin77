//
//  ExchangeView.swift
//  tezco_ios
//
//  MVVM: Thin View for the Exchange (Crypto) tab. Binds to ExchangeViewModel.
//

import SwiftUI

struct ExchangeView: View {
    @ObservedObject var viewModel: ExchangeViewModel
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.tabIsActive) private var tabIsActive
    @State private var isScrolling = false
    @State private var scrollOffset: CGFloat = 0
    @State private var isBalanceVisible = true

    private var bgColor: Color { colorScheme == .dark ? Color(hex: "#0E0E0E") : Color(hex: "#EFF2F5") }
    private var primaryText: Color { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }
    private var secondaryText: Color { colorScheme == .dark ? .white.opacity(0.6) : Color(hex: "#0E0E0E").opacity(0.6) }

    // Hero: 10 (top pad) + 22+104 (balance) + 26+78 (quick actions) + 48 (spacer)
    private let heroSectionHeight: CGFloat = 288

    private var panelBackgroundTop: CGFloat {
        max(0, heroSectionHeight - scrollOffset * 0.9)
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                bgColor.ignoresSafeArea()
                AppThemeBackground()
                    .environment(\.tabIsActive, tabIsActive && !isScrolling)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    Color.clear.frame(height: panelBackgroundTop)
                    bgColor
                        .clipShape(RoundedCorner(radius: 24, corners: [.topLeft, .topRight]))
                }
                .ignoresSafeArea(edges: .bottom)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .allowsHitTesting(false)

                ScrollView {
                    VStack(spacing: 0) {
                        heroSection
                        optionsPanel
                    }
                    .padding(.bottom, max(geo.safeAreaInsets.bottom, 10) + 84)
                }
                .ignoresSafeArea(edges: .bottom)
                .scrollIndicators(.hidden)
                .scrollContentBackground(.hidden)
                .background(Color.clear)
                .onScrollPhaseChange { _, newPhase in isScrolling = newPhase.isScrolling }
                .onScrollGeometryChange(for: CGFloat.self) { geo in
                    geo.contentOffset.y + geo.contentInsets.top
                } action: { _, value in
                    scrollOffset = value
                }
                .dismissKeyboardOnTap()
                .refreshable { await viewModel.refreshData() }
            }
        }
        .navigationTitle("tabs.crypto".localized)
        .navigationBarTitleDisplayMode(.large)
        .onAppear { viewModel.onAppear() }
        .onChange(of: viewModel.showBuy)         { _, v in if !v { AppTheme.shared.resumeAnimation() } }
        .onChange(of: viewModel.showSwap)        { _, v in if !v { AppTheme.shared.resumeAnimation() } }
        .onChange(of: viewModel.showSend)        { _, v in if !v { AppTheme.shared.resumeAnimation() } }
        .onChange(of: viewModel.showInvest)      { _, v in if !v { AppTheme.shared.resumeAnimation() } }
        .onChange(of: viewModel.showFullHistory) { _, v in if !v { AppTheme.shared.resumeAnimation() } }
        .navigationDestination(isPresented: $viewModel.showBuy) { BuyCryptoView() }
        .navigationDestination(isPresented: $viewModel.showSwap) { SwapScreenView() }
        .navigationDestination(isPresented: $viewModel.showSend) { SendCryptoView() }
        .navigationDestination(isPresented: $viewModel.showInvest) { InvestView() }
        .navigationDestination(isPresented: $viewModel.showFullHistory) {
            CryptoHistoryScreenView(
                asset: viewModel.assetLabel,
                initialFilter: viewModel.historyFilter,
                items: viewModel.historyItems,
                onSelectItem: { viewModel.selectHistoryItem($0) }
            )
        }
        .sheet(item: $viewModel.selectedHistoryItem) { item in
            CryptoHistoryDetailSheet(item: item, asset: viewModel.assetLabel)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .fullScreenCover(isPresented: $viewModel.showQRScan) {
            QRScanCameraView(
                onCode: { _ in viewModel.showQRScan = false },
                onDismiss: { viewModel.showQRScan = false }
            )
        }
    }

    // MARK: - Hero

    private var heroSection: some View {
        VStack(spacing: 0) {
            balanceSection
                .padding(.top, 22)
            quickActionsGrid
                .padding(.top, 26)
            Color.clear.frame(height: 48)
        }
        .padding(.top, 10)
    }

    // MARK: - Balance section

    private var balanceSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 8) {
                Image("crypto")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 16, height: 16)
                    .foregroundColor(secondaryText)
                Text("home.totalBalance".localized)
                    .font(.urbanist(size: 16, weight: .medium))
                    .foregroundColor(secondaryText)
                    .tracking(-0.16)
            }
            .frame(height: 16)

            HStack(alignment: .center) {
                if viewModel.isLoadingBalance {
                    BalanceSkeleton()
                } else {
                    HStack(alignment: .lastTextBaseline, spacing: 6) {
                        Text(isBalanceVisible
                             ? (viewModel.accountBalance?.balanceString ?? "0.00")
                             : "••••••")
                            .font(.urbanist(size: 40, weight: .semibold))
                            .foregroundColor(primaryText)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .tracking(-0.8)
                        Text(viewModel.accountBalance?.asset ?? "USDT")
                            .font(.urbanist(size: 20, weight: .medium))
                            .foregroundColor(secondaryText)
                            .tracking(-0.4)
                    }
                }
                Spacer()
                Button(action: { isBalanceVisible.toggle() }) {
                    Image(isBalanceVisible ? "eye" : "eyeClosed")
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                        .foregroundColor(primaryText)
                }
                .buttonStyle(.plain)
            }
            .frame(height: 28)

            // Address badge
            HStack(spacing: 6) {
                if let masked = viewModel.maskedTronAddress {
                    HStack(spacing: 6) {
                        Text(masked)
                            .font(.urbanist(size: 12, weight: .medium))
                            .foregroundColor(primaryText)
                            .tracking(-0.24)
                        Button(action: { viewModel.copyTronAddress() }) {
                            Image("copy")
                                .renderingMode(.template)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 16, height: 16)
                                .foregroundColor(secondaryText)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.vertical, 4)
                    .padding(.horizontal, 10)
                    .background(Color.white.opacity(0.1))
                    .clipShape(Capsule())

                    if viewModel.copied {
                        Text("copied".localized)
                            .font(.urbanist(size: 11, weight: .regular))
                            .foregroundColor(primaryText)
                    }
                }
            }
            .frame(height: 24)
        }
        .padding(.horizontal, 16)
        .frame(height: 104)
    }

    // MARK: - Quick actions row

    private var quickActionsGrid: some View {
        HStack(spacing: 10) {
            CryptoQuickActionButton(icon: "plus",           title: "crypto.buy".localized,      action: { viewModel.showBuy = true })
            CryptoQuickActionButton(icon: "diamond-02",     title: "crypto.exchange".localized,  action: { viewModel.showSwap = true })
            CryptoQuickActionButton(icon: "arrow-left-right", title: "crypto.send".localized,   action: { viewModel.showSend = true })
        }
        .padding(.horizontal, 16)
    }

    // MARK: - Options panel (history)

    private var optionsPanel: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("crypto.history".localized)
                    .font(.urbanist(size: 20, weight: .medium))
                    .foregroundColor(primaryText)
                    .tracking(-0.4)
                Spacer()
                Button(action: { viewModel.showFullHistory = true }) {
                    Text("crypto.more".localized)
                        .font(.urbanist(size: 16, weight: .medium))
                        .foregroundColor(secondaryText)
                        .tracking(-0.16)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.top, 20)
            .padding(.bottom, 16)

            historyCard
                .padding(.horizontal, 16)
        }
        .frame(maxWidth: .infinity, alignment: .top)
    }

    private var historyCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            if viewModel.isLoadingHistory && viewModel.historyItems.isEmpty {
                ForEach(0..<3, id: \.self) { _ in
                    CryptoWatchlistSkeletonRow()
                }
                .padding(.vertical, 4)
            } else if viewModel.historyItems.isEmpty {
                Text("crypto.historyEmpty".localized)
                    .font(.urbanist(size: 14, weight: .regular))
                    .foregroundColor(secondaryText)
                    .tracking(-0.14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(24)
            } else {
                let displayed = Array(viewModel.historyItems.prefix(5).enumerated())
                ForEach(displayed, id: \.element.id) { index, item in
                    CryptoWatchlistRow(
                        item: item,
                        asset: viewModel.assetLabel,
                        onTap: { viewModel.selectHistoryItem(item) }
                    )
                    if index < displayed.count - 1 {
                        Rectangle()
                            .fill(Color.primary.opacity(0.06))
                            .frame(height: 1)
                            .padding(.horizontal, 18)
                    }
                }
            }
        }
        .glassSurface(.surface, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

// MARK: - Watchlist Row

struct CryptoWatchlistRow: View {
    let item: CryptoHistoryItem
    let asset: String
    let onTap: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    private var primaryText: Color { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }
    private var secondaryText: Color { colorScheme == .dark ? .white.opacity(0.6) : Color(hex: "#0E0E0E").opacity(0.6) }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Circle()
                    .fill(rowIconColor.opacity(0.12))
                    .frame(width: 44, height: 44)
                    .overlay(
                        Image(systemName: rowIconName)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(rowIconColor)
                    )

                VStack(alignment: .leading, spacing: 6) {
                    Text(item.operationTitle)
                        .font(.urbanist(size: 16, weight: .medium))
                        .foregroundColor(primaryText)
                        .tracking(-0.16)
                        .lineLimit(1)
                    HStack(spacing: 4) {
                        Text(formatAmount(item.amount) + " " + asset)
                            .font(.urbanist(size: 13, weight: .regular))
                            .foregroundColor(secondaryText)
                            .tracking(-0.13)
                        Image(systemName: directionArrow)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(directionColor)
                    }
                }

                Spacer()

                Text(amountDisplay)
                    .font(.urbanist(size: 16, weight: .medium))
                    .foregroundColor(amountColor)
                    .tracking(-0.16)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
    }

    private var rowIconName: String {
        switch item.type {
        case .deposit:    return "arrow.down"
        case .payment:    return "arrow.right"
        case .withdrawal: return "arrow.up"
        case .transfer:   return "arrow.left.arrow.right"
        }
    }

    private var rowIconColor: Color {
        switch item.type {
        case .deposit:    return Color(hex: "#2BA859")
        case .withdrawal: return Color(hex: "#AE212C")
        case .payment:    return Color(hex: "#AE212C")
        case .transfer:   return Color(hex: "#B8BABC")
        }
    }

    private var directionArrow: String {
        switch item.type {
        case .deposit:  return "arrow.up.right"
        default:        return "arrow.down.left"
        }
    }

    private var directionColor: Color {
        switch item.type {
        case .deposit: return Color(hex: "#2BA859")
        default:       return Color(hex: "#B8BABC")
        }
    }

    private var amountDisplay: String {
        let prefix = (item.type == .deposit) ? "+" : "-"
        return "\(prefix)$\(item.amount)"
    }

    private var amountColor: Color {
        switch item.type {
        case .deposit:    return Color(hex: "#2BA859")
        case .withdrawal: return Color(hex: "#AE212C")
        case .payment:    return Color(hex: "#AE212C")
        case .transfer:   return secondaryText
        }
    }

    private func formatAmount(_ raw: String) -> String {
        guard let v = Double(raw) else { return raw }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 6
        return formatter.string(from: NSNumber(value: v)) ?? raw
    }
}

// MARK: - Skeleton Row

struct CryptoWatchlistSkeletonRow: View {
    @State private var opacity: Double = 0.3
    @Environment(\.colorScheme) private var colorScheme
    private var skeletonColor: Color { colorScheme == .dark ? Color.white.opacity(0.15) : Color(hex: "#E0E0E0") }

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(skeletonColor)
                .frame(width: 44, height: 44)
                .opacity(opacity)
            VStack(alignment: .leading, spacing: 8) {
                Rectangle()
                    .fill(skeletonColor)
                    .frame(height: 11)
                    .cornerRadius(6)
                    .opacity(opacity)
                Rectangle()
                    .fill(skeletonColor)
                    .frame(width: 90, height: 10)
                    .cornerRadius(5)
                    .opacity(opacity)
            }
            Spacer()
            Rectangle()
                .fill(skeletonColor)
                .frame(width: 64, height: 11)
                .cornerRadius(6)
                .opacity(opacity)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                opacity = 0.7
            }
        }
    }
}

// MARK: - Crypto Quick Action Button (vertical, 3-column)

private struct CryptoQuickActionButton: View {
    let icon: String
    let title: String
    let action: () -> Void

    @Environment(\.colorScheme) private var colorScheme

    private var contentColor: Color { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(icon)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 22, height: 22)
                    .foregroundColor(contentColor)
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(contentColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background { glass }
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.35), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var glass: some View {
        if #available(iOS 26.0, *) {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .glassEffect(.clear, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        } else if colorScheme == .dark {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.black.opacity(0.2))
        } else {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.ultraThinMaterial)
        }
    }
}
