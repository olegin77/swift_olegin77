// MARK: - Preview

#if DEBUG
struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
    }
}
#endif
//
//  HomeView.swift
//  tezco_ios
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @Environment(\.colorScheme) private var colorScheme
    @State private var isScrolling = false
    @State private var scrollOffset: CGFloat = 0
    @Environment(\.tabIsActive) private var tabIsActive
    @State private var showCrypto = false
    @State private var showCards = false
    @State private var showExchange = false
    @State private var showTransfers = false
    @State private var showSearch = false
    @State private var showNotifications = false
    @State private var showProfile = false
    @State private var showBuyUsdt = false
    @State private var showTransactionHistory = false
    @State private var showLanguageSheet = false
    @State private var isBalanceVisible = true

    private var bgColor: Color { colorScheme == .dark ? Color(hex: "#0E0E0E") : Color(hex: "#EFF2F5") }
    private var primaryText: Color { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }
    private var secondaryText: Color { colorScheme == .dark ? .white.opacity(0.6) : Color(hex: "#0E0E0E").opacity(0.6) }
    private var bellBg: Color { colorScheme == .dark ? Color.black.opacity(0.2) : Color.white.opacity(0.4) }

    // Hero section total height: 10 (top pad) + 68 (header) + 22+104 (balance) + 26+138 (grid) + 48 (cashback) + 6 (panel top pad)
    private let heroSectionHeight: CGFloat = 422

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

                // Parallax panel — moves at 15% of scroll speed so the animation hero breathes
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
                .refreshable { await viewModel.refreshData() }
            }
        }
        .navigationDestination(isPresented: $showCrypto) {
            BalancesView(
                balance: viewModel.accountBalance,
                isLoading: viewModel.isLoadingBalance,
                cards: viewModel.cards,
                maskedTronAddress: viewModel.maskedTronAddress
            )
        }
        .navigationDestination(isPresented: $showCards) { MyCardsView() }
        .navigationDestination(isPresented: $showExchange) { SwapScreenView() }
        .navigationDestination(isPresented: $showTransfers) { SendCryptoView(showBackButton: true) }
        .navigationDestination(isPresented: $showSearch) { SearchScreenView() }
        .navigationDestination(isPresented: $showNotifications) { NotificationsScreenView() }
        .navigationDestination(isPresented: $showProfile) { ProfileView() }
        .navigationDestination(isPresented: $showBuyUsdt) { BuyCryptoView() }
        .navigationDestination(isPresented: $showTransactionHistory) {
            CryptoHistoryScreenView(
                asset: viewModel.accountBalance?.asset ?? "USDT",
                initialFilter: .all,
                items: [],
                onSelectItem: { _ in }
            )
        }
        .onChange(of: showCrypto) { _, v in if !v { AppTheme.shared.resumeAnimation() } }
        .onChange(of: showCards) { _, v in if !v { AppTheme.shared.resumeAnimation() } }
        .onChange(of: showExchange) { _, v in if !v { AppTheme.shared.resumeAnimation() } }
        .onChange(of: showProfile) { _, v in if !v { AppTheme.shared.resumeAnimation() } }
        .onChange(of: showBuyUsdt) { _, v in if !v { AppTheme.shared.resumeAnimation() } }
        .sheet(isPresented: $showLanguageSheet) {
            LanguageSelectionSheet(
                currentLanguage: AppState.shared.currentLanguage,
                onSelect: { language in
                    AppState.shared.setLanguage(language)
                    showLanguageSheet = false
                }
            )
        }
        .onAppear { viewModel.onAppear() }
    }

    // MARK: - Hero

    private var heroSection: some View {
        VStack(spacing: 0) {
            headerRow
            balanceSection
                .padding(.top, 22)
            quickActionsGrid
                .padding(.top, 26)
            (Text("home.cashbackPromoPrefix".localized)
                .foregroundColor(secondaryText)
            + Text("10%")
                .foregroundColor(Color(hex: "#22C55E")))
                .font(.system(size: 13, weight: .medium))
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
        }
        .padding(.top, 10)
    }

    // MARK: - Header row (68pt tall)

    private var headerRow: some View {
        HStack {
            // Greeting: avatar + text (taps to profile)
            Button(action: { showProfile = true }) {
                HStack(spacing: 8) {
                    Circle()
                        .fill(colorScheme == .dark ? Color(hex: "#1A1A1A") : Color(hex: "#EFF2F5"))
                        .frame(width: 40, height: 40)
                        .overlay(
                            Text("AB")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(primaryText)
                        )
                        .overlay(Circle().stroke(colorScheme == .dark ? Color(hex: "#1A1A1A") : Color(hex: "#EFF2F5"), lineWidth: 1))

                    VStack(alignment: .leading, spacing: 2) {
                        Text("home.greetingMorning".localized)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(secondaryText)
                        Text("home.greetingWelcome".localized)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(primaryText)
                    }
                }
            }
            .buttonStyle(.plain)

            Spacer()

            // Total assets change + bell
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("home.totalBalance".localized)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(secondaryText)
                    Text("+0.00%")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(primaryText)
                }

                Button(action: { showNotifications = true }) {
                    Image("bell")
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                        .foregroundColor(primaryText)
                }
                .frame(width: 40, height: 40)
                .background(bellBg)
                .clipShape(Circle())
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 68)
    }

    // MARK: - Balance section (104pt tall)

    private var balanceSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            // Wallet icon + label
            HStack(spacing: 8) {
                Image("totalBalance")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 16, height: 16)
                    .foregroundColor(secondaryText)
                Text("home.totalBalance".localized)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(secondaryText)
            }
            .frame(height: 16)

            // Balance amount + eye toggle
            HStack(alignment: .center) {
                if viewModel.isLoadingBalance {
                    BalanceSkeleton()
                } else {
                    HStack(alignment: .lastTextBaseline, spacing: 6) {
                        Text(isBalanceVisible ? String(format: "%.2f", viewModel.accountBalance?.balance ?? 0.0) : "••••••")
                            .font(.system(size: 40, weight: .semibold, design: .default))
                            .foregroundColor(primaryText)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        Text(viewModel.accountBalance?.asset ?? "USDT")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(secondaryText)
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

            // Change badges
            HStack(spacing: 6) {
                Text("+0.0% " + "home.forToday".localized)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(primaryText)
                    .padding(.vertical, 4)
                    .padding(.horizontal, 8)
                    .background(Color.white.opacity(0.1))
                    .clipShape(Capsule())

                Text("+0.00 UZS")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(secondaryText)
            }
            .frame(height: 24)
        }
        .padding(.horizontal, 16)
        .frame(height: 104)
    }

    // MARK: - Quick actions 2×2 grid (138pt tall)

    private var quickActionsGrid: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: 10),
                GridItem(.flexible(), spacing: 10)
            ],
            spacing: 10
        ) {
            HomeQuickActionButton(
                icon: "diamond-02",
                title: "home.usdtBalance".localized,
                action: { showCrypto = true }
            )
            HomeQuickActionButton(
                icon: "arrow-left-right",
                title: "transfers.title".localized,
                action: { showTransfers = true }
            )
            HomeQuickActionButton(
                icon: "credit-card",
                title: "home.myCards".localized,
                action: { showCards = true }
            )
            HomeQuickActionButton(
                icon: "plus",
                title: "home.buyUsdt".localized,
                action: { showBuyUsdt = true }
            )
        }
        .padding(.horizontal, 16)
        .frame(height: 138)
    }

    // MARK: - Options panel

    private var optionsPanel: some View {
        VStack(alignment: .leading, spacing: 0) {
            HomeOptionRow(assetIcon: "flash",                  title: "home.cashback".localized,           action: {})
            HomeOptionRow(assetIcon: "trading",                title: "tabs.trading".localized,             action: { AppState.shared.selectedTab = 4 })
            HomeOptionRow(assetIcon: "invoice-01",             title: "home.transactionHistory".localized, action: { showTransactionHistory = true })
            HomeOptionRow(assetIcon: "lang",                   title: "profileScreen.language".localized,   action: { showLanguageSheet = true })
            HomeOptionRow(assetIcon: "settings-01",            title: "profile.settings".localized,        action: { showProfile = true })
        }
        .padding(.top, 6)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Quick Action Button

struct HomeQuickActionButton: View {
    let icon: String
    let title: String
    let action: () -> Void

    @Environment(\.colorScheme) private var colorScheme

    private var contentColor: Color { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }

    @ViewBuilder
    private var quickActionGlass: some View {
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

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(icon)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .foregroundColor(contentColor)
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(contentColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .background { quickActionGlass }
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.35), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Option Row

struct HomeOptionRow: View {
    var systemIcon: String? = nil
    var assetIcon: String? = nil
    let title: String
    let action: () -> Void

    @Environment(\.colorScheme) private var colorScheme

    private var iconBg: Color { colorScheme == .dark ? Color(hex: "#1A1A1A") : Color(hex: "#E6E9EB") }
    private var contentColor: Color { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }

    var body: some View {
        Button(action: action) {
            HStack {
                HStack(spacing: 12) {
                    iconView
                        .frame(width: 44, height: 44)
                        .background(iconBg)
                        .cornerRadius(12)

                    Text(title)
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(contentColor)
                        .lineLimit(1)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Color(hex: "#B8BABC"))
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 16)
            .frame(height: 64)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var iconView: some View {
        if let sys = systemIcon {
            Image(systemName: sys)
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(contentColor)
                .frame(width: 20, height: 20)
        } else if let asset = assetIcon {
            Image(asset)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 20, height: 20)
                .foregroundColor(contentColor)
        }
    }
}

// MARK: - KYC Notification Card (retained for use when needed)

struct KYCNotificationCard: View {
    let onKYC: () -> Void

    var body: some View {
        GlassCard {
            VStack(spacing: 12) {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(AppColors.textPrimary)
                    Text("kyc.completeToAccess".localized)
                        .font(.urbanist(size: 14, weight: .medium))
                        .foregroundColor(AppColors.textPrimary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                GradientButton(buttonText: "kyc.complete".localized, onPress: onKYC)
            }
        }
        .shadow(color: .clear, radius: 0, x: 0, y: 0)
    }
}

// MARK: - Shapes

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}
