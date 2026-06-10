import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var session: Session

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        default: return "Good evening"
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    greetingHeader
                    shortcutGrid
                    upcomingVisitCard
                    feedSection
                }
                .padding(.horizontal)
                .padding(.bottom, 24)
            }
            .refreshable { await session.refreshContent() }
            .background(Theme.background)
            .navigationTitle("MyChart")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    InitialsAvatar(name: session.patient.name, size: 32)
                }
            }
        }
    }

    private var greetingHeader: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(greeting), \(session.patient.preferredName)")
                .font(.title2.weight(.bold))
            Text(session.patient.organization)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if !session.isUsingLiveContent {
                Label("Offline demo data — pull to refresh", systemImage: "wifi.slash")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.top, 8)
    }

    private var shortcutGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 3), spacing: 12) {
            shortcut(icon: "calendar.badge.plus", label: "Schedule\nVisit")
            shortcut(icon: "flask", label: "Test\nResults", badge: session.content.testResults.filter(\.isNew).count)
            shortcut(icon: "envelope", label: "Messages", badge: session.unreadMessageCount)
            NavigationLink {
                MedicationsView()
            } label: {
                shortcut(icon: "pills", label: "Medications")
            }
            .buttonStyle(.plain)
            NavigationLink {
                BillingView()
            } label: {
                shortcut(icon: "dollarsign.circle", label: "Billing")
            }
            .buttonStyle(.plain)
            shortcut(icon: "doc.text", label: "Share\nRecord")
        }
    }

    private func shortcut(icon: String, label: String, badge: Int = 0) -> some View {
        VStack(spacing: 8) {
            ZStack(alignment: .topTrailing) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(Theme.primary)
                    .frame(width: 44, height: 44)
                if badge > 0 {
                    Text("\(badge)")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(width: 18, height: 18)
                        .background(Theme.primary, in: Circle())
                        .offset(x: 6, y: -4)
                }
            }
            Text(label)
                .font(.caption.weight(.medium))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity, minHeight: 96)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }

    private var upcomingVisitCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Coming Up")
                .font(.headline)

            if let next = session.content.upcomingAppointments.min(by: { $0.date < $1.date }) {
                NavigationLink {
                    AppointmentDetailView(appointment: next)
                } label: {
                    HStack(spacing: 14) {
                        InitialsAvatar(name: next.providerName)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(next.visitType)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.primary)
                            Text(next.providerName)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                            Text(next.date.appointmentStyle)
                                .font(.footnote.weight(.medium))
                                .foregroundStyle(Theme.primary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.footnote)
                            .foregroundStyle(.tertiary)
                    }
                    .cardStyle()
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var feedSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("For You")
                .font(.headline)

            let newResults = session.content.testResults.filter(\.isNew)
            if !newResults.isEmpty {
                feedItem(
                    icon: "flask.fill",
                    title: newResults.count == 1
                        ? "New test result available"
                        : "\(newResults.count) new test results available",
                    detail: newResults.map(\.name).joined(separator: ", ") + " ready to view.",
                    time: newResults[0].collectedDate.shortStyle
                )
            }

            if let latest = session.content.messageThreads.max(by: { $0.date < $1.date }) {
                feedItem(
                    icon: "envelope.fill",
                    title: "Message from \(latest.senderName)",
                    detail: "\u{201C}\(latest.messages.last?.text.prefix(80) ?? "")…\u{201D}",
                    time: latest.date.shortStyle
                )
            }

            if let next = session.content.upcomingAppointments.min(by: { $0.date < $1.date }) {
                feedItem(
                    icon: "checkmark.circle.fill",
                    title: "eCheck-In available",
                    detail: "Save time at your \(next.visitType) by checking in now.",
                    time: next.date.shortStyle
                )
            }
        }
    }

    private func feedItem(icon: String, title: String, detail: String, time: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(Theme.primary)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Text(time)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            Spacer(minLength: 0)
        }
        .cardStyle()
    }
}
