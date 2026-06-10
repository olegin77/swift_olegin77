//
//  MainTabView.swift
//  tezco_ios
//
//  Clean MVVM: App shell — tab container and tab content wrappers.
//

import SwiftUI

struct MainTabView: View {
    @State private var popToRootForTab: Int? = nil
    @State private var showScanCamera = false
    @State private var lastScannedCode: String? = nil
    @StateObject private var exchangeViewModel = ExchangeViewModel()
    @ObservedObject private var appState = AppState.shared

    var body: some View {
        VStack(spacing: 0) {
            if !appState.isAccountActivated {
                ActivationPendingBanner()
            }
            customTabBarView
        }
        .onAppear { appState.startActivationPollingIfNeeded() }
        .fullScreenCover(isPresented: $showScanCamera) {
            QRScanCameraView(
                onCode: { code in
                    lastScannedCode = code
                    showScanCamera = false
                    appState.selectedTab = 2
                },
                onDismiss: { showScanCamera = false }
            )
        }
    }

    /// Custom glass tab bar. All tab views are kept in the hierarchy so animations (e.g. Lottie) don't restart when switching tabs.
    private var customTabBarView: some View {
        GeometryReader { geo in
            let bottomPad = max(geo.safeAreaInsets.bottom, 10)
            ZStack {
                tabContent(0) { HomeTabView(popToRootTrigger: popToRootBinding(0)) }
                tabContent(1) { TransfersTabView(popToRootTrigger: popToRootBinding(1)) }
                tabContent(2) { ScanTabView(popToRootTrigger: popToRootBinding(2), lastScannedCode: $lastScannedCode, onOpenScanCamera: { showScanCamera = true }) }
                tabContent(3) { CryptoTabView(popToRootTrigger: popToRootBinding(3), viewModel: exchangeViewModel) }
                tabContent(4) { TradingTabView(popToRootTrigger: popToRootBinding(4)) }


                VStack {
                    Spacer()
                    CustomTabBar(
                        selectedTab: Binding(get: { appState.selectedTab }, set: { appState.selectedTab = $0 }),
                        onSelectedTabTappedAgain: { tab in popToRootForTab = tab },
                        onScanTabTapped: {
                            showScanCamera = true
                            appState.selectedTab = 2
                        }
                    )
                    .padding(.bottom, bottomPad)
                    .offset(y: appState.isTabBarHidden ? 120 : 0)
                    .animation(.easeInOut(duration: 0.25), value: appState.isTabBarHidden)
                }
                .ignoresSafeArea(.keyboard)
                .zIndex(10)
            }
            .onChange(of: appState.selectedTab) { _, new in
                if new == 3 {
                    exchangeViewModel.loadInitialIfNeeded()
                }
            }
            .ignoresSafeArea(edges: .bottom)
        }
    }

    /// Keeps tab view in hierarchy (visible only when selected) so animations don't restart on tab switch.
    /// Sets tabIsActive environment so Lottie backgrounds pause when the tab is hidden.
    @ViewBuilder
    private func tabContent<Content: View>(_ index: Int, @ViewBuilder content: () -> Content) -> some View {
        let active = appState.selectedTab == index
        content()
            .environment(\.tabIsActive, active)
            .opacity(active ? 1 : 0)
            .allowsHitTesting(active)
            .zIndex(active ? 1 : 0)
    }

    private func popToRootBinding(_ tab: Int) -> Binding<Bool> {
        Binding(
            get: { popToRootForTab == tab },
            set: { if !$0 { popToRootForTab = nil } }
        )
    }
}

struct HomeTabView: View {
    @Binding var popToRootTrigger: Bool

    var body: some View {
        NavigationStack {
            HomeView()
                .navigationBarHidden(true)
                .enableSwipeBack()
                .popToRootWhenTriggered($popToRootTrigger)
        }
    }
}

struct TransfersTabView: View {
    @Binding var popToRootTrigger: Bool

    var body: some View {
        NavigationStack {
            SwapScreenView()
                .enableSwipeBack()
                .popToRootWhenTriggered($popToRootTrigger)
        }
    }
}

struct ScanTabView: View {
    @Binding var popToRootTrigger: Bool
    @Binding var lastScannedCode: String?
    var onOpenScanCamera: (() -> Void)? = nil

    var body: some View {
        NavigationStack {
            ScanTabPlaceholderView(lastScannedCode: $lastScannedCode, onOpenScanCamera: onOpenScanCamera)
                .navigationBarHidden(true)
                .enableSwipeBack()
                .popToRootWhenTriggered($popToRootTrigger)
        }
    }
}

/// Minimal content when Scan tab is selected. Button opens the scan camera.
private struct ScanTabPlaceholderView: View {
    @Binding var lastScannedCode: String?
    var onOpenScanCamera: (() -> Void)? = nil

    var body: some View {
        ZStack {
            AppColors.appBackground
                .ignoresSafeArea()
            VStack(spacing: 24) {
                Spacer()
                Image(systemName: "qrcode.viewfinder")
                    .font(.system(size: 56))
                    .foregroundColor(AppColors.primaryButton)
                PrimaryButton(
                    buttonText: "scan_qr_code".localized,
                    onPress: { onOpenScanCamera?() },
                    disabled: onOpenScanCamera == nil
                )
                .padding(.horizontal, 32)
                if let code = lastScannedCode {
                    VStack(spacing: 8) {
                        Text("scanned_code".localized)
                            .font(.urbanist(size: 14, weight: .semibold))
                            .foregroundColor(AppColors.textPrimary)
                        Text(code)
                            .font(.urbanist(size: 13, weight: .regular))
                            .foregroundColor(AppColors.textSecondary)
                            .padding(12)
                            .frame(maxWidth: .infinity)
                            .background(AppColors.surface)
                            .cornerRadius(12)
                        Button(action: { lastScannedCode = nil }) {
                            Text("common.clear".localized)
                                .font(.urbanist(size: 14, weight: .medium))
                                .foregroundColor(AppColors.primaryButton)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                }
                Spacer()
            }
        }
    }
}

struct CryptoTabView: View {
    @Binding var popToRootTrigger: Bool
    @ObservedObject var viewModel: ExchangeViewModel

    var body: some View {
        NavigationStack {
            ExchangeView(viewModel: viewModel)
                .enableSwipeBack()
                .popToRootWhenTriggered($popToRootTrigger)
        }
    }
}

struct TradingTabView: View {
    @Binding var popToRootTrigger: Bool

    var body: some View {
        NavigationStack {
            TradingScreenView()
                .enableSwipeBack()
                .popToRootWhenTriggered($popToRootTrigger)
        }
    }
}
