import SwiftUI

/// Global app session state: login, lightweight per-session interactions,
/// and the client-facing content (fetched from the admin content server,
/// falling back to bundled sample data when the server is unreachable).
@MainActor
final class Session: ObservableObject {
    @Published var isLoggedIn = false
    @Published var content: PortalContent = SampleData.fallbackContent
    @Published var isUsingLiveContent = false
    @Published var unreadMessageCount = SampleData.fallbackContent.messageThreads.filter(\.isUnread).count
    @Published var checkedInAppointmentIDs: Set<UUID> = []
    @Published var refillRequestedMedicationIDs: Set<UUID> = []

    var patient: Patient { content.patient }

    func refreshContent() async {
        do {
            let fresh = try await ContentAPI.fetchContent()
            content = fresh
            isUsingLiveContent = true
            unreadMessageCount = fresh.messageThreads.filter(\.isUnread).count
        } catch {
            // Keep whatever we have (bundled sample data on first failure).
            isUsingLiveContent = false
        }
    }
}

@main
struct MyChartMockApp: App {
    @StateObject private var session = Session()

    var body: some Scene {
        WindowGroup {
            Group {
                if session.isLoggedIn {
                    MainTabView()
                        .transition(.opacity)
                } else {
                    LoginView()
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.25), value: session.isLoggedIn)
            .environmentObject(session)
            .tint(Theme.primary)
            .task { await session.refreshContent() }
        }
    }
}
