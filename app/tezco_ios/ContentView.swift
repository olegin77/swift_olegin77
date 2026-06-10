//
//  ContentView.swift
//  tezco_ios
//
//  Clean MVVM: App root — auth vs main flow. Asks for PIN on launch when set.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @State private var hasPassedPinCheck: Bool = false
    @State private var showingSplashForLanguageChange = false

    private var storage: StorageService { StorageService.shared }
    private var pinCodeSet: Bool { storage.pinCodeSet }
    private var needsPinOnLaunch: Bool {
        appState.isAuthenticated && pinCodeSet && !hasPassedPinCheck
    }

    var body: some View {
        Group {
            if showingSplashForLanguageChange {
                SplashScreenView(onComplete: {
                    showingSplashForLanguageChange = false
                }, skipAuthCheck: true)
            } else if !appState.isAuthenticated {
                AuthFlowView()
            } else if needsPinOnLaunch {
                NavigationStack {
                    PinCodeScreenView(
                        onComplete: { hasPassedPinCheck = true },
                        showBackButton: false,
                        onBack: nil,
                        showForgotPin: true
                    )
                }
            } else {
                MainTabView()
            }
        }
        .animation(.none, value: hasPassedPinCheck)
        .onAppear {
            checkAuthentication()
            if appState.isAuthenticated && storage.pinCodeSet && storage.get(StorageKeys.pinJustCreated) != nil {
                hasPassedPinCheck = true
                storage.remove(StorageKeys.pinJustCreated)
            }
        }
        .onChange(of: appState.currentLanguage) { _, _ in
            guard appState.isAuthenticated && hasPassedPinCheck else { return }
            showingSplashForLanguageChange = true
        }
        .onChange(of: appState.isAuthenticated) { _, isAuth in
            if isAuth && storage.pinCodeSet && storage.get(StorageKeys.pinJustCreated) != nil {
                hasPassedPinCheck = true
                storage.remove(StorageKeys.pinJustCreated)
            }
            if !isAuth { hasPassedPinCheck = false }
        }
    }

    private func checkAuthentication() {
        let hasToken = storage.authToken != nil
        appState.accountId = storage.accountId
        appState.kycProvided = storage.kycProvided
        let status = storage.accountStatus?.lowercased() ?? ""
        appState.isAccountActivated = status == "enabled" || status == "disabled"
        // Authenticated = has token + completed registration + not mid-KYC flow
        appState.isAuthenticated = hasToken && (storage.pinCodeSet || storage.registrationCompleted) && !storage.kycInProgress
    }
}
