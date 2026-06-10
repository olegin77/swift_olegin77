import SwiftUI

struct LanguageSelectionScreenView: View {
    let onComplete: () -> Void
    @EnvironmentObject var appState: AppState
    @ObservedObject private var localization = Localization.shared
    @State private var isLanguageSheetPresented = false
    
    var body: some View {
        ZStack {
            AppColors.appBackground
                .ignoresSafeArea()
            
            VStack(spacing: 40) {
                HStack {
                    Image("logoSmall")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 300, height: 80)
                        .accessibilityLabel("Tezco")
                    Spacer()
                    }
                .padding(.top, 8)
                .padding(.horizontal, 24)
 
                Spacer()
                
                WhiteButton(
                    buttonText: appState.currentLanguage.displayName,
                    onPress: {
                        isLanguageSheetPresented = true
                    },
                    rightIcon: "chevron.up",
                    rightIconRotation: isLanguageSheetPresented ? 180 : 0
                )
                .padding(.horizontal, 24)
                .sheet(isPresented: $isLanguageSheetPresented) {
                    LanguageBottomSheet(
                        selected: appState.currentLanguage,
                        onSelect: { selected in
                            appState.setLanguage(selected)
                            isLanguageSheetPresented = false
                        }
                    )
                    .presentationDetents([.height(280)])
                    .presentationDragIndicator(.visible)
                }
                
                Spacer()
                
                GradientButton(
                    buttonText: "continue".localized,
                    onPress: onComplete
                )
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
    }
}

struct LanguageButton: View {
    let language: SupportedLanguage
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text(language.displayName)
                    .font(.custom("Urbanist", size: 18))
                    .foregroundColor(.white)
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundColor(AppColors.primaryButton)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(AppColors.Home.beige)
            .cornerRadius(8)
        }
    }
}

private struct LanguageBottomSheet: View {
    let selected: SupportedLanguage
    let onSelect: (SupportedLanguage) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("select_language".localized)
                .font(.custom("Urbanist", size: 20))
                .fontWeight(.semibold)
                .padding(.top, 24)
                .padding(.horizontal, 20)
            
            VStack(spacing: 8) {
                ForEach(SupportedLanguage.allCases, id: \.self) { language in
                    WhiteButton(
                        buttonText: language.displayName,
                        onPress: {
                            onSelect(language)
                        },
                        rightIcon: language == selected ? "largecircle.fill.circle" : "circle",
                        rightIconColor: language == selected ? .blue : AppColors.textSecondary
                    )
                }
            }
            
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
        .background(.ultraThinMaterial)
    }
}
