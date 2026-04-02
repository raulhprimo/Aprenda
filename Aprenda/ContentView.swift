import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("Home", systemImage: selectedTab == 0 ? "house.fill" : "house")
                }
                .tag(0)

            MentorView()
                .tabItem {
                    Label("Mentor", systemImage: selectedTab == 1 ? "brain.head.profile.fill" : "brain.head.profile")
                }
                .tag(1)

            LearnView()
                .tabItem {
                    Label("Aprender", systemImage: selectedTab == 2 ? "plus.circle.fill" : "plus.circle")
                }
                .tag(2)

            SessionStartView()
                .tabItem {
                    Label("Sessão", systemImage: selectedTab == 3 ? "timer" : "timer")
                }
                .tag(3)

            ReviewListView()
                .tabItem {
                    Label("Review", systemImage: selectedTab == 4 ? "arrow.clockwise.circle.fill" : "arrow.clockwise.circle")
                }
                .tag(4)
        }
        .tint(appState.accent)
    }
}
