import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            LearnView()
                .tabItem {
                    Label("Aprender", systemImage: "book.fill")
                }
                .tag(1)

            SessionStartView()
                .tabItem {
                    Label("Estudar", systemImage: "play.circle.fill")
                }
                .tag(2)

            ReviewListView()
                .tabItem {
                    Label("Revisar", systemImage: "rectangle.stack.fill")
                }
                .tag(3)

            MoreView()
                .tabItem {
                    Label("Mais", systemImage: "ellipsis.circle.fill")
                }
                .tag(4)
        }
        .tint(Color.accentColor)
    }
}
