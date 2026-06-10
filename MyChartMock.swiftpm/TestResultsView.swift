import SwiftUI
import Charts

struct TestResultsView: View {
    @EnvironmentObject private var session: Session

    var body: some View {
        NavigationStack {
            List(session.content.testResults) { result in
                NavigationLink {
                    TestResultDetailView(result: result)
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "flask.fill")
                            .foregroundStyle(Theme.primary)
                            .frame(width: 32)
                        VStack(alignment: .leading, spacing: 3) {
                            HStack(spacing: 8) {
                                Text(result.name)
                                    .font(.subheadline.weight(.semibold))
                                if result.isNew {
                                    TagBadge(text: "NEW")
                                }
                            }
                            Text("Collected \(result.collectedDate.shortStyle)")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                            Text("Ordered by \(result.orderedBy)")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .listStyle(.insetGrouped)
            .background(Theme.background)
            .navigationTitle("Test Results")
        }
    }
}

struct TestResultDetailView: View {
    let result: TestResult

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                summaryCard
                componentsCard
                if let comment = result.providerComment {
                    commentCard(comment)
                }
                if result.history.count > 1 {
                    trendCard
                }
            }
            .padding()
        }
        .background(Theme.background)
        .navigationTitle(result.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(result.name)
                    .font(.title3.weight(.bold))
                Spacer()
                if result.isNew { TagBadge(text: "NEW") }
            }
            Label("Collected \(result.collectedDate.shortStyle) at \(result.collectedDate.timeStyle)", systemImage: "calendar")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Label("Ordered by \(result.orderedBy)", systemImage: "stethoscope")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private var componentsCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Results")
                .font(.headline)
                .padding(.bottom, 12)

            ForEach(Array(result.components.enumerated()), id: \.element.id) { index, component in
                if index > 0 { Divider().padding(.vertical, 10) }
                componentRow(component)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func componentRow(_ component: ResultComponent) -> some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(component.name)
                    .font(.subheadline.weight(.medium))
                Text("Range: \(component.referenceRange) \(component.unit)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(component.value) \(component.unit)")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(component.isAbnormal ? Theme.primary : .primary)
                if component.isAbnormal {
                    TagBadge(text: "LOW", color: .orange)
                }
            }
        }
    }

    private func commentCard(_ comment: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Comments from \(result.orderedBy)", systemImage: "text.bubble.fill")
                .font(.headline)
            Text(comment)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private var trendCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Past Results")
                .font(.headline)

            Chart(result.history) { point in
                LineMark(
                    x: .value("Date", point.date),
                    y: .value("Value", point.value)
                )
                .foregroundStyle(Theme.primary)
                .interpolationMethod(.catmullRom)

                PointMark(
                    x: .value("Date", point.date),
                    y: .value("Value", point.value)
                )
                .foregroundStyle(Theme.primary)
            }
            .frame(height: 180)

            Text("Trend of \(result.components.first?.name ?? result.name) over time.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}
