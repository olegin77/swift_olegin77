import SwiftUI

extension Font {
    /// Urbanist font with proper weight handling
    /// This prevents the "Unable to update Font Descriptor's weight" warning
    /// 
    /// Note: If your Urbanist font files have different names, update the fontName values below
    /// Common naming patterns:
    /// - "Urbanist-Regular", "Urbanist-Bold", "Urbanist-SemiBold"
    /// - "Urbanist-Regular", "Urbanist-Bold", "Urbanist-SemiBold"
    /// - Or just "Urbanist" with weight variants
    static func urbanist(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        let fontName: String
        switch weight {
        case .ultraLight, .thin:
            fontName = "Urbanist-Thin"
        case .light:
            fontName = "Urbanist-Light"
        case .regular:
            fontName = "Urbanist-Regular"
        case .medium:
            fontName = "Urbanist-Medium"
        case .semibold:
            fontName = "Urbanist-SemiBold"
        case .bold, .heavy, .black:
            fontName = "Urbanist-Bold"
        default:
            fontName = "Urbanist-Regular"
        }
        
        // Try the specific font name first, fallback to "Urbanist" if not found
        // This will prevent crashes if font variants don't exist
        if UIFont(name: fontName, size: size) != nil {
            return .custom(fontName, size: size)
        } else {
            // Fallback: Use base font name without weight modifier
            // This prevents the weight warning by not applying fontWeight separately
            return .custom("Urbanist", size: size)
        }
    }
}
