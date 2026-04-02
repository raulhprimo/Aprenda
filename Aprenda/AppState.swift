import SwiftUI
import Combine

enum AuthStatus {
    case checking
    case unauthenticated
    case authenticated
}

@MainActor
class AppState: ObservableObject {
    @Published var authStatus: AuthStatus = .checking
    @Published var isOnboardingComplete: Bool = false
    @Published var currentUserId: String?
    @Published var currentTheme: AppTheme = .lima

    @AppStorage("hasCompletedOnboarding") private var storedOnboarding = false
    @AppStorage("authToken") private var authToken: String?
    @AppStorage("appThemeColor") private var storedTheme: String = "lima"

    var accent: Color { currentTheme.primaryColor }
    var accentDimmed: Color { currentTheme.primaryDimmed }

    init() {
        currentTheme = AppTheme(rawValue: storedTheme) ?? .lima
        checkAuthStatus()
    }

    func checkAuthStatus() {
        if let token = authToken, !token.isEmpty {
            currentUserId = token
            authStatus = .authenticated
            isOnboardingComplete = storedOnboarding
        } else {
            authStatus = .unauthenticated
        }
    }

    func signIn(userId: String, token: String) {
        authToken = token
        currentUserId = userId
        authStatus = .authenticated
    }

    func signOut() {
        authToken = nil
        currentUserId = nil
        authStatus = .unauthenticated
        storedOnboarding = false
        isOnboardingComplete = false
    }

    func completeOnboarding() {
        storedOnboarding = true
        isOnboardingComplete = true
    }

    func setTheme(_ theme: AppTheme) {
        currentTheme = theme
        storedTheme = theme.rawValue
    }
}
