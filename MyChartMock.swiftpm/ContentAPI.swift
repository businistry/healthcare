import Foundation

/// Everything the patient-facing app displays, as published by the admin
/// portal (server/server.js → GET /api/content).
struct PortalContent: Decodable {
    var patient: Patient
    var upcomingAppointments: [Appointment]
    var pastAppointments: [Appointment]
    var messageThreads: [MessageThread]
    var testResults: [TestResult]
    var medications: [Medication]
    var billingAccounts: [BillingAccount]
}

enum ContentAPI {
    /// Base URL of the content server.
    ///
    /// The default works in the iOS Simulator with `node server/server.js`
    /// running on the same Mac. To test on a physical device, replace this
    /// with your Mac's LAN address, e.g. `http://192.168.1.20:8080`.
    static let baseURL = URL(string: "http://127.0.0.1:8080")!

    static func fetchContent() async throws -> PortalContent {
        var request = URLRequest(url: baseURL.appending(path: "api/content"))
        request.timeoutInterval = 5
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        return try Self.decoder.decode(PortalContent.self, from: data)
    }

    /// Accepts ISO-8601 dates with or without fractional seconds
    /// (JavaScript's `toISOString()` includes them).
    private static let decoder: JSONDecoder = {
        let fractional = ISO8601DateFormatter()
        fractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let plain = ISO8601DateFormatter()

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let string = try container.decode(String.self)
            if let date = fractional.date(from: string) ?? plain.date(from: string) {
                return date
            }
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Unrecognized date format: \(string)"
            )
        }
        return decoder
    }()
}
