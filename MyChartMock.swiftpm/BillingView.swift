import SwiftUI

struct BillingView: View {
    @EnvironmentObject private var session: Session

    private var totalDue: Double {
        session.content.billingAccounts.reduce(0) { $0 + $1.amountDue }
    }

    var body: some View {
        List {
            Section {
                VStack(spacing: 10) {
                    Text("Amount Due")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(totalDue, format: .currency(code: "USD"))
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                    Button {
                        // Payment flow is out of scope for the mock.
                    } label: {
                        Text("Pay Now")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(totalDue == 0)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            }

            Section("Recent Charges") {
                ForEach(session.content.billingAccounts) { account in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(account.description)
                                .font(.subheadline.weight(.semibold))
                            Spacer()
                            Text(account.amountDue, format: .currency(code: "USD"))
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(account.amountDue > 0 ? Theme.primary : .secondary)
                        }
                        Text("\(account.provider) · \(account.serviceDate.shortStyle)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        HStack(spacing: 12) {
                            Text("Billed \(account.totalCharged, format: .currency(code: "USD"))")
                            Text("Insurance paid \(account.insurancePaid, format: .currency(code: "USD"))")
                        }
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                    }
                    .padding(.vertical, 4)
                }
            }

            Section {
                Label("Set up a payment plan", systemImage: "calendar.badge.clock")
                Label("Financial assistance", systemImage: "hand.raised.fill")
                Label("View statements", systemImage: "doc.plaintext")
            }
            .foregroundStyle(Theme.primary)
            .font(.subheadline)
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Billing")
    }
}
