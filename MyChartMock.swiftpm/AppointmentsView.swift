import SwiftUI

struct AppointmentsView: View {
    @EnvironmentObject private var session: Session
    @State private var selectedSegment = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Appointments", selection: $selectedSegment) {
                    Text("Upcoming").tag(0)
                    Text("Past").tag(1)
                }
                .pickerStyle(.segmented)
                .padding()

                List {
                    let items = selectedSegment == 0
                        ? session.content.upcomingAppointments.sorted { $0.date < $1.date }
                        : session.content.pastAppointments.sorted { $0.date > $1.date }

                    ForEach(items) { appointment in
                        NavigationLink {
                            AppointmentDetailView(appointment: appointment)
                        } label: {
                            AppointmentRow(appointment: appointment)
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
            .background(Theme.background)
            .navigationTitle("Visits")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        // Scheduling flow is out of scope for the mock.
                    } label: {
                        Label("Schedule", systemImage: "plus")
                    }
                }
            }
        }
    }
}

struct AppointmentRow: View {
    let appointment: Appointment

    var body: some View {
        HStack(spacing: 14) {
            VStack(spacing: 2) {
                Text(appointment.date.formatted(.dateTime.month(.abbreviated)))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.primary)
                Text(appointment.date.formatted(.dateTime.day()))
                    .font(.title3.weight(.bold))
            }
            .frame(width: 48)

            VStack(alignment: .leading, spacing: 3) {
                Text(appointment.visitType)
                    .font(.subheadline.weight(.semibold))
                Text(appointment.providerName)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Label(
                    appointment.isVideoVisit ? "Video Visit" : appointment.location,
                    systemImage: appointment.isVideoVisit ? "video.fill" : "mappin.and.ellipse"
                )
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            }
        }
        .padding(.vertical, 4)
    }
}

struct AppointmentDetailView: View {
    @EnvironmentObject private var session: Session
    let appointment: Appointment

    private var isCheckedIn: Bool {
        session.checkedInAppointmentIDs.contains(appointment.id)
    }
    private var isUpcoming: Bool {
        appointment.date > Date()
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                headerCard
                if isUpcoming { actionButtons }
                detailsCard
                if isUpcoming && !appointment.instructions.isEmpty {
                    instructionsCard
                }
            }
            .padding()
        }
        .background(Theme.background)
        .navigationTitle("Appointment")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var headerCard: some View {
        VStack(spacing: 12) {
            InitialsAvatar(name: appointment.providerName, size: 64)
            Text(appointment.visitType)
                .font(.title3.weight(.bold))
            Text(appointment.providerName)
                .font(.subheadline)
            Text(appointment.specialty)
                .font(.footnote)
                .foregroundStyle(.secondary)
            Divider()
            Label(appointment.date.appointmentStyle, systemImage: "clock")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Theme.primary)
        }
        .frame(maxWidth: .infinity)
        .cardStyle()
    }

    private var actionButtons: some View {
        VStack(spacing: 10) {
            Button {
                session.checkedInAppointmentIDs.insert(appointment.id)
            } label: {
                Label(
                    isCheckedIn ? "Checked In" : "eCheck-In",
                    systemImage: isCheckedIn ? "checkmark.circle.fill" : "checkmark.circle"
                )
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .disabled(isCheckedIn)

            if appointment.isVideoVisit {
                Button {
                    // Video launch is out of scope for the mock.
                } label: {
                    Label("Join Video Visit", systemImage: "video.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.bordered)
            }

            Button(role: .destructive) {
                // Cancellation flow is out of scope for the mock.
            } label: {
                Text("Cancel Appointment")
                    .font(.subheadline)
            }
            .padding(.top, 2)
        }
    }

    private var detailsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Location")
                .font(.headline)
            Label {
                VStack(alignment: .leading, spacing: 2) {
                    Text(appointment.location)
                        .font(.subheadline.weight(.medium))
                    Text(appointment.address)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            } icon: {
                Image(systemName: appointment.isVideoVisit ? "video.fill" : "mappin.and.ellipse")
                    .foregroundStyle(Theme.primary)
            }

            if !appointment.isVideoVisit && isUpcoming {
                Button {
                    // Maps handoff is out of scope for the mock.
                } label: {
                    Label("Get Directions", systemImage: "arrow.triangle.turn.up.right.circle")
                        .font(.subheadline.weight(.medium))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private var instructionsCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Visit Instructions")
                .font(.headline)
            Text(appointment.instructions)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}
