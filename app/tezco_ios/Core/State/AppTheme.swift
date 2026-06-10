import SwiftUI
import Combine

enum AppColorSchemeMode: String, CaseIterable {
    case system = "system"
    case light  = "light"
    case dark   = "dark"

    var label: String {
        switch self {
        case .system: return "appearance.system".localized
        case .light:  return "appearance.light".localized
        case .dark:   return "appearance.dark".localized
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light:  return .light
        case .dark:   return .dark
        }
    }
}

enum ThemePosition: String, CaseIterable {
    case fullScreen = "fullScreen"
    case top        = "top"
    case center     = "center"
    case bottom     = "bottom"

    var label: String {
        switch self {
        case .fullScreen: return "themes.position.fullScreen".localized
        case .top:        return "themes.position.top".localized
        case .center:     return "themes.position.center".localized
        case .bottom:     return "themes.position.bottom".localized
        }
    }
}

final class AppTheme: ObservableObject {
    static let shared = AppTheme()

    @Published var animationName: String {
        didSet { UserDefaults.standard.set(animationName, forKey: StorageKeys.themeAnimation) }
    }

    @Published var position: ThemePosition {
        didSet { UserDefaults.standard.set(position.rawValue, forKey: StorageKeys.themePosition) }
    }

    @Published var speed: Double {
        didSet { UserDefaults.standard.set(speed, forKey: StorageKeys.themeSpeed) }
    }

    @Published var colorSchemeMode: AppColorSchemeMode {
        didSet { UserDefaults.standard.set(colorSchemeMode.rawValue, forKey: StorageKeys.appColorScheme) }
    }

    @Published private(set) var resumeTrigger: Int = 0

    func resumeAnimation() { resumeTrigger += 1 }

    static let noAnimation = "none"
    static let allAnimations: [String] = [noAnimation] + (1...11).map { "bg\($0)" } + ["bg12Dark", "bg12Light", "bg13", "bg15", "bg17"]

    private init() {
        animationName = UserDefaults.standard.string(forKey: StorageKeys.themeAnimation) ?? "bg15"
        let raw = UserDefaults.standard.string(forKey: StorageKeys.themePosition) ?? ""
        position = ThemePosition(rawValue: raw) ?? .fullScreen
        let savedSpeed = UserDefaults.standard.double(forKey: StorageKeys.themeSpeed)
        speed = savedSpeed > 0 ? savedSpeed : 0.5
        let schemeRaw = UserDefaults.standard.string(forKey: StorageKeys.appColorScheme) ?? ""
        colorSchemeMode = AppColorSchemeMode(rawValue: schemeRaw) ?? .system
    }
}
