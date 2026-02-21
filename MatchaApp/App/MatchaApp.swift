import SwiftUI

@main
struct MatchaApp: App {
    @State private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            Group {
                if appState.isLoading {
                    SplashView()
                } else if !appState.isAuthenticated {
                    LoginView()
                } else if appState.needsOnboarding {
                    OnboardingView()
                } else {
                    MainTabView()
                }
            }
            .environment(appState)
            .task { await appState.listenToAuthChanges() }
        }
    }
}

struct SplashView: View {
    var body: some View {
        ZStack {
            Color.warmSand.ignoresSafeArea()
            Text("matcha")
                .font(.matchaHero)
                .foregroundStyle(Color.matchaOlive)
        }
    }
}
