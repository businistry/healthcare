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
    /// Address of your Mac on the local network, used when running on a
    /// physical iPhone. Find it in System Settings → Wi-Fi → Details…,
    /// then edit this string (keep the :8080 port). The iPhone and Mac
    /// must be on the same Wi-Fi network.
    static let macLANAddress = "http://192.168.1.20:8080"

    /// Base URL of the content server (`node server/server.js`).
    /// In the simulator, 127.0.0.1 reaches the Mac it runs on; on a real
    /// device it would reach the phone itself, so the LAN address is used.
    static let baseURL: URL = {
        #if targetEnvironment(simulator)
        return URL(string: "http://127.0.0.1:8080")!
        #else
        return URL(string: macLANAddress)!
        #endif
    }()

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
