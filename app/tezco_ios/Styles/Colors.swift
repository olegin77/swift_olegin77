import SwiftUI
import UIKit

/// Color definitions matching React Native app
struct AppColors {
    // Base colors
    static let placeholderTextColor = Color(hex: "#999999")
    static let appBackground = Color(UIColor { t in
        t.userInterfaceStyle == .dark
            ? UIColor(red: 14/255, green: 14/255, blue: 14/255, alpha: 1)
            : UIColor(red: 246/255, green: 246/255, blue: 244/255, alpha: 1)
    })
    static let primaryButton = Color(hex: "#025D60")
    static let textPrimary = Color(UIColor { t in
        t.userInterfaceStyle == .dark
            ? .white
            : UIColor(red: 17/255, green: 24/255, blue: 39/255, alpha: 1)
    })
    static let textSecondary = Color(UIColor { t in
        t.userInterfaceStyle == .dark
            ? UIColor(white: 1, alpha: 0.6)
            : UIColor(red: 107/255, green: 114/255, blue: 128/255, alpha: 1)
    })
    static let surface = Color(UIColor { t in
        t.userInterfaceStyle == .dark
            ? UIColor(red: 28/255, green: 28/255, blue: 30/255, alpha: 1)
            : .white
    })
    static let border = Color(UIColor { t in
        t.userInterfaceStyle == .dark
            ? UIColor(white: 1, alpha: 0.10)
            : UIColor(white: 0, alpha: 0.08)
    })
    static let white = Color.white
    static let black = Color.black
    static let yellow = Color(hex: "#FEAA00")
    static let orange = Color(hex: "#E56A2E")
    static let grey = Color(hex: "#CCCCCC")
    static let green = Color(hex: "#00AD5F")
    static let red = Color.red
    static let lightSkeleton = Color(hex: "#E0E0E0")
    
    // Home colors
    struct Home {
        static let white = Color.white
        static let darkTeal = Color(hex: "#025D60")
        static let orangeOverlay = Color(hex: "#E56A2E").opacity(0.48)
        static let beige = Color(hex: "#D89372")
        static let lightBeige = Color(hex: "#EACDBF")
        static let inputPlaceholder = Color(hex: "#E9EEF4")
    }
    
    // Profile colors
    struct Profile {
        static let background = Color(hex: "#F2C8A6")
        static let accent = Color(hex: "#CE8B56")
        static let verificationBackground = Color(hex: "#075E54")
        static let verificationAccent = Color(hex: "#3DD598")
        static let verificationStatus = Color(hex: "#BBF9C7")
        static let logout = Color(hex: "#D9534F")
    }
    
    // Transfer colors
    struct Transfer {
        static let background = Color(hex: "#F2C8A6")
        static let recipientBorder = Color(hex: "#025D60")
        static let avatarBackground = Color(hex: "#DDDDDD")
        static let cardPhoneText = Color(hex: "#F4F4F4")
        static let cardDateText = Color(hex: "#004D40")
        static let searchBackground = Color.white.opacity(0.47) // #FFFFFF77
        static let searchInput = Color(hex: "#333333")
        static let searchPlaceholder = Color(hex: "#825")
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
