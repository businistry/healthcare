import SwiftUI

struct MedicationsView: View {
    @EnvironmentObject private var session: Session

    var body: some View {
        List {
            Section {
                ForEach(session.content.medications) { medication in
                    MedicationRow(medication: medication)
                }
            } footer: {
                Text("Always follow the instructions on your prescription label. Contact your care team with questions.")
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Medications")
    }
}

struct MedicationRow: View {
    @EnvironmentObject private var session: Session
    let medication: Medication

    private var refillRequested: Bool {
        session.refillRequestedMedicationIDs.contains(medication.id)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "pills.fill")
                    .foregroundStyle(Theme.primary)
                    .frame(width: 28)
                VStack(alignment: .leading, spacing: 3) {
                    Text(medication.name)
                        .font(.subheadline.weight(.semibold))
                    Text(medication.instructions)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Text("Prescribed by \(medication.prescriber)")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Last filled \(medication.lastFilled.shortStyle)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(medication.refillsRemaining > 0
                         ? "\(medication.refillsRemaining) refill\(medication.refillsRemaining == 1 ? "" : "s") remaining"
                         : "No refills remaining")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(medication.refillsRemaining > 0 ? .secondary : Theme.primary)
                }
                Spacer()
                Button {
                    session.refillRequestedMedicationIDs.insert(medication.id)
                } label: {
                    Text(refillRequested ? "Requested ✓" : "Request Refill")
                        .font(.caption.weight(.semibold))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .disabled(refillRequested)
            }
            .padding(.leading, 40)
        }
        .padding(.vertical, 6)
    }
}
