import SwiftUI

struct MenuView: View {
    @EnvironmentObject private var session: Session

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 14) {
                        InitialsAvatar(name: session.patient.name, size: 56)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(session.patient.name)
                                .font(.headline)
                            Text("DOB: \(session.patient.dateOfBirth)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text("MRN: \(session.patient.mrn)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 6)
                }

                Section("My Record") {
                    NavigationLink {
                        MedicationsView()
                    } label: {
                        menuRow(icon: "pills.fill", label: "Medications")
                    }
                    NavigationLink {
                        TestResultsListEmbed()
                    } label: {
                        menuRow(icon: "flask.fill", label: "Test Results")
                    }
                    menuRow(icon: "syringe.fill", label: "Immunizations")
                    menuRow(icon: "heart.text.square.fill", label: "Health Summary")
                    menuRow(icon: "square.and.arrow.up.fill", label: "Share My Record")
                }

                Section("Billing & Insurance") {
                    NavigationLink {
                        BillingView()
                    } label: {
                        menuRow(icon: "dollarsign.circle.fill", label: "Billing Summary")
                    }
                    menuRow(icon: "creditcard.fill", label: "Insurance")
                    menuRow(icon: "doc.text.fill", label: "Estimates")
                }

                Section("Account Settings") {
                    menuRow(icon: "person.crop.circle.fill", label: "Personal Information")
                    menuRow(icon: "bell.fill", label: "Communication Preferences")
                    menuRow(icon: "lock.fill", label: "Security Settings")
                    menuRow(icon: "person.2.fill", label: "Family Access")
                }

                Section {
                    Button(role: .destructive) {
                        session.isLoggedIn = false
                    } label: {
                        HStack {
                            Spacer()
                            Text("Log Out")
                                .font(.headline)
                            Spacer()
                        }
                    }
                } footer: {
                    Text("MyChart Mock 1.0 · Demo app with fictional data — not affiliated with Epic Systems or MyChart.")
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                        .padding(.top, 8)
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Menu")
        }
    }

    private func menuRow(icon: String, label: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .foregroundStyle(Theme.primary)
                .frame(width: 28)
            Text(label)
                .font(.subheadline)
        }
        .padding(.vertical, 2)
    }
}

/// Test results list reusable inside the Menu navigation stack
/// (the Results tab owns its own NavigationStack).
struct TestResultsListEmbed: View {
    @EnvironmentObject private var session: Session

    var body: some View {
        List(session.content.testResults) { result in
            NavigationLink {
                TestResultDetailView(result: result)
            } label: {
                HStack(spacing: 8) {
                    Text(result.name)
                        .font(.subheadline.weight(.medium))
                    if result.isNew { TagBadge(text: "NEW") }
                }
            }
        }
        .navigationTitle("Test Results")
    }
}
