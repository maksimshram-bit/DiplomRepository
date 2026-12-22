import SwiftUI
import FirebaseAuth

struct RootView: View {
    @AppStorage("hasSeenOnboarding") var hasSeenOnboarding = false
    @State private var appState: AppState = .splash
    
    enum AppState { case splash, onboarding, main }
    
    var body: some View {
        ZStack {
            switch appState {
            case .splash:
                SplashView()
            case .onboarding:
                OnboardingView {
                    withAnimation {
                        hasSeenOnboarding = true
                        appState = .main
                    }
                }
            case .main:
                MainTabView()
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                withAnimation {
                    if !hasSeenOnboarding {
                        appState = .onboarding
                    } else {
                        appState = .main
                    }
                }
            }
        }
    }
}
