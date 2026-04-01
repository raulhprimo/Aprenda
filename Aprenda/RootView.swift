import SwiftUI

struct RootView: View {
    @EnvironmentObject var appState: AppState
    @State private var showSplash = true

    var body: some View {
        ZStack {
            if showSplash {
                SplashView()
                    .transition(.opacity)
            } else {
                switch appState.authStatus {
                case .checking:
                    ProgressView()
                case .unauthenticated:
                    AuthView()
                        .transition(.move(edge: .trailing))
                case .authenticated:
                    if appState.isOnboardingComplete {
                        MainTabView()
                            .transition(.move(edge: .trailing))
                    } else {
                        OnboardingView()
                            .transition(.move(edge: .trailing))
                    }
                }
            }
        }
        .animation(.easeInOut(duration: 0.5), value: showSplash)
        .animation(.easeInOut(duration: 0.3), value: appState.authStatus)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation {
                    showSplash = false
                }
            }
        }
    }
}
