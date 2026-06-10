import SwiftUI

struct SplashScreenView: View {
    let onComplete: () -> Void
    var skipAuthCheck: Bool = false
    @State private var logoOffset: CGFloat = -UIScreen.main.bounds.width
    @State private var hasAnimated = false
    
    var body: some View {
        ZStack {
            AppColors.appBackground
                .ignoresSafeArea()
            
            // Logo animation
            Image("logo-2")
                .resizable()
                .scaledToFit()
                .frame(width: 180, height: 180)
                .accessibilityLabel("Tezco")
                .offset(x: logoOffset)
                .onAppear {
                    if !hasAnimated {
                        animateLogo()
                    } else {
                        checkAuthAndNavigate()
                    }
                }
        }
    }
    
    private func animateLogo() {
        let screenWidth = UIScreen.main.bounds.width
        
        withAnimation(.easeInOut(duration: 0.4)) {
            logoOffset = screenWidth - 220
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            withAnimation(.easeInOut(duration: 0.2)) {
                logoOffset = 0
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
            withAnimation(.easeInOut(duration: 0.2)) {
                logoOffset = screenWidth + 100
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                hasAnimated = true
                checkAuthAndNavigate()
            }
        }
    }
    
    private func checkAuthAndNavigate() {
        if skipAuthCheck {
            onComplete()
            return
        }

        let storage = StorageService.shared

        // Check if user is authenticated
        if storage.authToken != nil {
            // Check if PIN is set
            if storage.pinCodeSet {
                // Navigate to PIN verification
                // This will be handled by navigation
            } else {
                // Navigate to main app or KYC
                if storage.kycProvided {
                    // Navigate to main tabs
                } else {
                    // Navigate to KYC
                }
            }
        } else {
            // Navigate to language selection
            onComplete()
        }
    }
}
