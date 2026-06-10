import SwiftUI

struct OnboardingScreenView: View {
    let onComplete: () -> Void
    @ObservedObject private var localization = Localization.shared
    @State private var pageIndex: Int = 0
    
    private var pages: [OnboardingPage] {
        [
            .init(
                title: "onboarding_title_1".localized,
                subtitle: "onboarding_subtitle_1".localized
            ),
            .init(
                title: "onboarding_title_2".localized,
                subtitle: "onboarding_subtitle_2".localized
            ),
            .init(
                title: "onboarding_title_3".localized,
                subtitle: "onboarding_subtitle_3".localized
            )
        ]
    }
    
    var body: some View {
        ZStack {
            AppColors.appBackground
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                Spacer()
                
                TabView(selection: $pageIndex) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { idx, page in
                        OnboardingPageView(page: page, currentPageIndex: pageIndex)
                            .tag(idx)
                    .padding(.horizontal, 24)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(maxWidth: .infinity)
                
                Spacer()
                
                GradientButton(
                    buttonText: pageIndex == pages.count - 1 ? "get_started".localized : "next".localized,
                    onPress: {
                        if pageIndex == pages.count - 1 {
                            onComplete()
                        } else {
                            withAnimation(.easeInOut) {
                                pageIndex += 1
                            }
                        }
                    }
                )
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
    }
}

private struct OnboardingPage: Equatable {
    let title: String
    let subtitle: String
}

private struct OnboardingPageView: View {
    let page: OnboardingPage
    let currentPageIndex: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Image("logoSmall")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 300, height: 80)
                    .accessibilityLabel("Tezco")
                Spacer()
            }
            .padding(.top, 8)
            
            Spacer()
            
            VStack(alignment: .leading, spacing: 12) {
                Text(page.title)
                    .font(.custom("Urbanist", size: 36))
                    .fontWeight(.bold)
                    .foregroundColor(AppColors.textPrimary)
                    .multilineTextAlignment(.leading)

                Text(page.subtitle)
                    .font(.custom("Urbanist", size: 16))
                    .fontWeight(.regular)
                    .foregroundColor(AppColors.textSecondary)
                    .multilineTextAlignment(.leading)
          
            }
            
            PageIndicator(count: 3, index: currentPageIndex)
                .padding(.top, 24)
            
            Spacer()
        }
    }
}

private struct PageIndicator: View {
    let count: Int
    let index: Int
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<count, id: \.self) { i in
                Capsule()
                    .fill(i == index ? AppColors.primaryButton : AppColors.border)
                    .frame(width: i == index ? 22 : 8, height: 8)
                    .animation(.easeInOut(duration: 0.2), value: index)
            }
        }
    }
}
