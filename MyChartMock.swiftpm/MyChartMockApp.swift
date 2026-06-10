import SwiftUI

/// Global app session state (login + lightweight mutable demo data).
final class Session: ObservableObject {
    @Published var isLoggedIn = false
    @Published var unreadMessageCount = 2
    @Published var checkedInAppointmentIDs: Set<UUID> = []
    @Published var refillRequestedMedicationIDs: Set<UUID> = []

    let patient = SampleData.patient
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
        }
    }
}
