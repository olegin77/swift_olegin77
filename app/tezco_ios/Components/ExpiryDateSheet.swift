import SwiftUI

struct ExpiryDateSheet: View {
    @Binding var month: Int
    @Binding var year: Int
    let onDismiss: () -> Void
    @ObservedObject private var appState = AppState.shared
    @Environment(\.colorScheme) private var colorScheme

    private var sheetBg:     Color { colorScheme == .dark ? Color(hex: "#1C1C1E") : AppColors.appBackground }
    private var primaryText: Color { colorScheme == .dark ? .white : Color(hex: "#111827") }
    private var iconColor:   Color { colorScheme == .dark ? Color.white.opacity(0.4) : AppColors.textSecondary.opacity(0.4) }

    private var monthNames: [String] {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: appState.currentLanguage.rawValue)
        return formatter.monthSymbols
    }
    private var years: [Int] {
        let current = Calendar.current.component(.year, from: Date())
        return Array(current...(current + 20))
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("expiryDateSheet.title".localized)
                    .font(.urbanist(size: 18, weight: .bold))
                    .foregroundColor(primaryText)
                Spacer()
                Button(action: onDismiss) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(iconColor)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 8)

            HStack(spacing: 0) {
                Picker("Month", selection: $month) {
                    ForEach(1...12, id: \.self) { m in
                        Text(monthNames[m - 1]).tag(m)
                    }
                }
                .pickerStyle(.wheel)
                .frame(maxWidth: .infinity)
                .clipped()

                Picker("Year", selection: $year) {
                    ForEach(years, id: \.self) { y in
                        Text(String(y)).tag(y)
                    }
                }
                .pickerStyle(.wheel)
                .frame(maxWidth: .infinity)
                .clipped()
            }
            .padding(.horizontal, 8)

            GradientButton(
                buttonText: "expiryDateSheet.done".localized,
                onPress: onDismiss
            )
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .presentationDetents([.height(360)])
        .presentationDragIndicator(.visible)
        .presentationBackground(sheetBg)
    }
}
