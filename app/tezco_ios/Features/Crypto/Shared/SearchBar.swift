import SwiftUI

struct SearchBar: View {
    @Binding var text: String
    var placeholder: String = "search".localized
    /// When true, no solid background is applied (use with GlassCard wrapper for glass effect).
    var useGlassBackground: Bool = false

    init(text: Binding<String>, placeholder: String = "search".localized, useGlassBackground: Bool = false) {
        self._text = text
        self.placeholder = placeholder
        self.useGlassBackground = useGlassBackground
    }

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(AppColors.textSecondary)

            ZStack(alignment: .leading) {
                if text.isEmpty {
                    Text(placeholder)
                        .font(.urbanist(size: 14, weight: .regular))
                        .foregroundColor(AppColors.placeholderTextColor)
                }
                TextField("", text: $text)
                    .font(.urbanist(size: 14, weight: .regular))
                    .foregroundColor(AppColors.Transfer.searchInput)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
            }

            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(AppColors.textSecondary.opacity(0.7))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .modifier(SearchBarBackgroundModifier(useGlass: useGlassBackground))
    }
}

private struct SearchBarBackgroundModifier: ViewModifier {
    let useGlass: Bool
    private let shape = RoundedRectangle(cornerRadius: GlassTokens.Radius.card, style: .continuous)

    func body(content: Content) -> some View {
        if useGlass {
            content
                .glassSurface(.surfaceClear, in: shape)
        } else {
            content
                .background(shape.fill(AppColors.Transfer.searchBackground))
                .clipShape(shape)
        }
    }
}
