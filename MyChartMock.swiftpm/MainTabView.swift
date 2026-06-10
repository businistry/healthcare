import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var session: Session

    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Home", systemImage: "house.fill") }

            AppointmentsView()
                .tabItem { Label("Visits", systemImage: "calendar") }

            MessagesView()
                .tabItem { Label("Messages", systemImage: "envelope.fill") }
                .badge(session.unreadMessageCount)

            TestResultsView()
                .tabItem { Label("Results", systemImage: "flask.fill") }

            MenuView()
                .tabItem { Label("Menu", systemImage: "line.3.horizontal") }
        }
    }
}
