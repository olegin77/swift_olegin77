//
//  tezco_iosApp.swift
//  tezco_ios
//
//  Created by Мухаммад on 21/01/26.
//

import SwiftUI
import IQKeyboardManagerSwift

@main
struct tezco_iosApp: App {
    @StateObject private var appState = AppState.shared
    @StateObject private var appTheme = AppTheme.shared

    init() {
        IQKeyboardManager.shared.isEnabled = true
        setupAppearance()
        setupErrorTracking()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .environmentObject(Localization.shared)
                .preferredColorScheme(appTheme.colorSchemeMode.colorScheme)
        }
    }
    
    private func setupErrorTracking() {
        // TODO: Replace with your Telegram chat ID.
        // How to get it:
        //   1. Open Telegram and send any message to your bot.
        //   2. Visit: https://api.telegram.org/bot8725336079:AAHPMKWj_-yDfzxsD2C_kLskub_KlbLXVdo/getUpdates
        //   3. Look for "chat": {"id": XXXXXXX} and paste that number below.
        TelegramErrorTracker.shared.configure(chatId: "-5164257330")

        // Global uncaught exception handler (ObjC exceptions / crashes)
        NSSetUncaughtExceptionHandler { exception in
            let msg = """
            name    : \(exception.name.rawValue)
            reason  : \(exception.reason ?? "nil")
            symbols : \(exception.callStackSymbols.prefix(10).joined(separator: "\n"))
            """
            TelegramErrorTracker.shared.trackMessage(msg, level: .critical)
            // Give the network task a moment to fire before the process exits
            Thread.sleep(forTimeInterval: 1.5)
        }
    }

   private func setupAppearance() {

    // Navigation Bar (OK)
    let navAppearance = UINavigationBarAppearance()
    navAppearance.configureWithTransparentBackground()
    navAppearance.backgroundColor = .clear
    navAppearance.shadowColor = .clear

    UINavigationBar.appearance().standardAppearance = navAppearance
    UINavigationBar.appearance().scrollEdgeAppearance = navAppearance


    // Tab Bar (IMPORTANT FIX)
    let tabAppearance = UITabBarAppearance()

    tabAppearance.configureWithTransparentBackground()

    // Remove blur + background
    tabAppearance.backgroundColor = .clear
    tabAppearance.backgroundEffect = nil
    tabAppearance.shadowColor = .clear

    // Also clear background image
    UITabBar.appearance().backgroundImage = UIImage()
    UITabBar.appearance().shadowImage = UIImage()

    UITabBar.appearance().standardAppearance = tabAppearance
    UITabBar.appearance().scrollEdgeAppearance = tabAppearance
}
}
