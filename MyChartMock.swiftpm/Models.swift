import Foundation

// MARK: - Domain models (all data in this app is fictional demo content)
//
// Models are Decodable so they can be loaded from the admin content server
// (server/server.js). `id` is generated locally and excluded from decoding.

struct Patient: Decodable {
    let name: String
    let preferredName: String
    let dateOfBirth: String
    let mrn: String
    let primaryCareProvider: String
    let organization: String
}

struct Appointment: Identifiable, Decodable {
    let id = UUID()
    let providerName: String
    let specialty: String
    let visitType: String
    let date: Date
    let location: String
    let address: String
    let isVideoVisit: Bool
    let instructions: String

    private enum CodingKeys: String, CodingKey {
        case providerName, specialty, visitType, date, location, address, isVideoVisit, instructions
    }
}

struct MessageThread: Identifiable, Decodable {
    let id = UUID()
    let senderName: String
    let senderRole: String
    let subject: String
    let date: Date
    var isUnread: Bool
    let messages: [ChatMessage]

    private enum CodingKeys: String, CodingKey {
        case senderName, senderRole, subject, date, isUnread, messages
    }
}

struct ChatMessage: Identifiable, Decodable {
    let id = UUID()
    let fromPatient: Bool
    let text: String
    let date: Date

    private enum CodingKeys: String, CodingKey {
        case fromPatient, text, date
    }
}

struct TestResult: Identifiable, Decodable {
    let id = UUID()
    let name: String
    let collectedDate: Date
    let orderedBy: String
    let isNew: Bool
    let providerComment: String?
    let components: [ResultComponent]
    let history: [HistoryPoint]

    private enum CodingKeys: String, CodingKey {
        case name, collectedDate, orderedBy, isNew, providerComment, components, history
    }
}

struct ResultComponent: Identifiable, Decodable {
    let id = UUID()
    let name: String
    let value: String
    let unit: String
    let referenceRange: String
    let isAbnormal: Bool

    private enum CodingKeys: String, CodingKey {
        case name, value, unit, referenceRange, isAbnormal
    }
}

struct HistoryPoint: Identifiable, Decodable {
    let id = UUID()
    let date: Date
    let value: Double

    private enum CodingKeys: String, CodingKey {
        case date, value
    }
}

struct Medication: Identifiable, Decodable {
    let id = UUID()
    let name: String
    let dosage: String
    let instructions: String
    let prescriber: String
    let refillsRemaining: Int
    let lastFilled: Date
    let pharmacy: String

    private enum CodingKeys: String, CodingKey {
        case name, dosage, instructions, prescriber, refillsRemaining, lastFilled, pharmacy
    }
}

struct BillingAccount: Identifiable, Decodable {
    let id = UUID()
    let description: String
    let serviceDate: Date
    let provider: String
    let totalCharged: Double
    let insurancePaid: Double
    var amountDue: Double { max(totalCharged - insurancePaid, 0) }

    private enum CodingKeys: String, CodingKey {
        case description, serviceDate, provider, totalCharged, insurancePaid
    }
}

// MARK: - Sample data

enum SampleData {
    private static func daysFromNow(_ days: Int, hour: Int = 9, minute: Int = 0) -> Date {
        let base = Calendar.current.date(byAdding: .day, value: days, to: Date()) ?? Date()
        return Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: base) ?? base
    }

    static let patient = Patient(
        name: "Sarah Mitchell",
        preferredName: "Sarah",
        dateOfBirth: "March 14, 1986",
        mrn: "EH-4821937",
        primaryCareProvider: "Dr. Anita Rao, MD",
        organization: "Evergreen Health"
    )

    static let upcomingAppointments: [Appointment] = [
        Appointment(
            providerName: "Dr. Anita Rao, MD",
            specialty: "Family Medicine",
            visitType: "Annual Physical",
            date: daysFromNow(3, hour: 10, minute: 30),
            location: "Evergreen Health — Lakeview Clinic",
            address: "2200 Lakeview Ave, Suite 310",
            isVideoVisit: false,
            instructions: "Please arrive 15 minutes early and bring your insurance card. Fasting is not required for this visit."
        ),
        Appointment(
            providerName: "Dr. Marcus Webb, DO",
            specialty: "Dermatology",
            visitType: "Video Visit — Follow-Up",
            date: daysFromNow(12, hour: 14, minute: 0),
            location: "Video Visit",
            address: "Join from the appointment details page",
            isVideoVisit: true,
            instructions: "Test your camera and microphone before the visit. You can join up to 15 minutes early."
        ),
        Appointment(
            providerName: "Jamie Ortiz, RDN",
            specialty: "Nutrition Services",
            visitType: "Nutrition Consult",
            date: daysFromNow(27, hour: 9, minute: 0),
            location: "Evergreen Health — Downtown Campus",
            address: "415 5th Ave N, Floor 2",
            isVideoVisit: false,
            instructions: "Bring a 3-day food log if you have one."
        )
    ]

    static let pastAppointments: [Appointment] = [
        Appointment(
            providerName: "Dr. Anita Rao, MD",
            specialty: "Family Medicine",
            visitType: "Office Visit",
            date: daysFromNow(-45, hour: 11, minute: 15),
            location: "Evergreen Health — Lakeview Clinic",
            address: "2200 Lakeview Ave, Suite 310",
            isVideoVisit: false,
            instructions: ""
        ),
        Appointment(
            providerName: "Quest Lab Services",
            specialty: "Laboratory",
            visitType: "Lab Draw",
            date: daysFromNow(-9, hour: 8, minute: 0),
            location: "Evergreen Health — Lakeview Clinic",
            address: "2200 Lakeview Ave, Suite 100",
            isVideoVisit: false,
            instructions: ""
        )
    ]

    static let messageThreads: [MessageThread] = [
        MessageThread(
            senderName: "Dr. Anita Rao, MD",
            senderRole: "Family Medicine",
            subject: "Your recent lab results",
            date: daysFromNow(-1, hour: 16, minute: 42),
            isUnread: true,
            messages: [
                ChatMessage(
                    fromPatient: false,
                    text: "Hi Sarah, I reviewed your lab results from last week. Overall things look great. Your cholesterol has improved since last year — keep up whatever you're doing! Your vitamin D is slightly low, so I'd recommend a daily 2000 IU supplement. We can discuss more at your physical next week.",
                    date: daysFromNow(-1, hour: 16, minute: 42)
                )
            ]
        ),
        MessageThread(
            senderName: "Lakeview Clinic Nursing",
            senderRole: "Care Team",
            subject: "Appointment reminder & eCheck-In",
            date: daysFromNow(-2, hour: 9, minute: 5),
            isUnread: true,
            messages: [
                ChatMessage(
                    fromPatient: false,
                    text: "This is a reminder that you have an Annual Physical with Dr. Rao coming up. eCheck-In is now available — completing it ahead of time will save you about 10 minutes at the front desk.",
                    date: daysFromNow(-2, hour: 9, minute: 5)
                )
            ]
        ),
        MessageThread(
            senderName: "Dr. Marcus Webb, DO",
            senderRole: "Dermatology",
            subject: "Re: Question about prescription",
            date: daysFromNow(-6, hour: 13, minute: 20),
            isUnread: false,
            messages: [
                ChatMessage(
                    fromPatient: true,
                    text: "Hi Dr. Webb, should I keep using the tretinoin cream every night, or scale back if I get dryness?",
                    date: daysFromNow(-7, hour: 19, minute: 2)
                ),
                ChatMessage(
                    fromPatient: false,
                    text: "Good question — if you're seeing dryness or flaking, drop to every other night for two weeks, then try nightly again. A pea-sized amount is plenty. We'll check in at your video visit.",
                    date: daysFromNow(-6, hour: 13, minute: 20)
                )
            ]
        )
    ]

    static let testResults: [TestResult] = [
        TestResult(
            name: "Lipid Panel",
            collectedDate: daysFromNow(-9, hour: 8, minute: 12),
            orderedBy: "Dr. Anita Rao, MD",
            isNew: true,
            providerComment: "Nice improvement in your LDL from last year. Keep up the current diet and exercise routine.",
            components: [
                ResultComponent(name: "Total Cholesterol", value: "182", unit: "mg/dL", referenceRange: "< 200", isAbnormal: false),
                ResultComponent(name: "LDL Cholesterol", value: "104", unit: "mg/dL", referenceRange: "< 130", isAbnormal: false),
                ResultComponent(name: "HDL Cholesterol", value: "58", unit: "mg/dL", referenceRange: "> 40", isAbnormal: false),
                ResultComponent(name: "Triglycerides", value: "98", unit: "mg/dL", referenceRange: "< 150", isAbnormal: false)
            ],
            history: [
                HistoryPoint(date: daysFromNow(-740), value: 221),
                HistoryPoint(date: daysFromNow(-370), value: 204),
                HistoryPoint(date: daysFromNow(-9), value: 182)
            ]
        ),
        TestResult(
            name: "Vitamin D, 25-Hydroxy",
            collectedDate: daysFromNow(-9, hour: 8, minute: 12),
            orderedBy: "Dr. Anita Rao, MD",
            isNew: true,
            providerComment: "Slightly low — recommend a daily 2000 IU vitamin D3 supplement. We'll recheck in 3 months.",
            components: [
                ResultComponent(name: "Vitamin D, 25-OH", value: "24", unit: "ng/mL", referenceRange: "30 – 100", isAbnormal: true)
            ],
            history: [
                HistoryPoint(date: daysFromNow(-370), value: 28),
                HistoryPoint(date: daysFromNow(-9), value: 24)
            ]
        ),
        TestResult(
            name: "Complete Blood Count (CBC)",
            collectedDate: daysFromNow(-9, hour: 8, minute: 12),
            orderedBy: "Dr. Anita Rao, MD",
            isNew: false,
            providerComment: nil,
            components: [
                ResultComponent(name: "WBC", value: "6.2", unit: "K/uL", referenceRange: "4.0 – 11.0", isAbnormal: false),
                ResultComponent(name: "Hemoglobin", value: "13.8", unit: "g/dL", referenceRange: "12.0 – 16.0", isAbnormal: false),
                ResultComponent(name: "Hematocrit", value: "41.2", unit: "%", referenceRange: "36 – 48", isAbnormal: false),
                ResultComponent(name: "Platelets", value: "245", unit: "K/uL", referenceRange: "150 – 400", isAbnormal: false)
            ],
            history: []
        )
    ]

    static let medications: [Medication] = [
        Medication(
            name: "Tretinoin 0.025% Cream",
            dosage: "Apply nightly",
            instructions: "Apply a pea-sized amount to affected areas at bedtime.",
            prescriber: "Dr. Marcus Webb, DO",
            refillsRemaining: 2,
            lastFilled: daysFromNow(-21),
            pharmacy: "Evergreen Pharmacy — Lakeview"
        ),
        Medication(
            name: "Loratadine 10 mg Tablet",
            dosage: "1 tablet daily",
            instructions: "Take 1 tablet by mouth daily as needed for allergies.",
            prescriber: "Dr. Anita Rao, MD",
            refillsRemaining: 5,
            lastFilled: daysFromNow(-34),
            pharmacy: "Evergreen Pharmacy — Lakeview"
        ),
        Medication(
            name: "Vitamin D3 2000 IU Capsule",
            dosage: "1 capsule daily",
            instructions: "Take 1 capsule by mouth daily with food.",
            prescriber: "Dr. Anita Rao, MD",
            refillsRemaining: 0,
            lastFilled: daysFromNow(-95),
            pharmacy: "Evergreen Pharmacy — Lakeview"
        )
    ]

    static let billingAccounts: [BillingAccount] = [
        BillingAccount(
            description: "Office Visit — Family Medicine",
            serviceDate: daysFromNow(-45),
            provider: "Dr. Anita Rao, MD",
            totalCharged: 285.00,
            insurancePaid: 240.00
        ),
        BillingAccount(
            description: "Laboratory Services",
            serviceDate: daysFromNow(-9),
            provider: "Evergreen Health Lab",
            totalCharged: 162.50,
            insurancePaid: 162.50
        )
    ]
}

extension SampleData {
    /// Bundled fallback content, used until the content server responds
    /// (or when it is unreachable).
    static var fallbackContent: PortalContent {
        PortalContent(
            patient: patient,
            upcomingAppointments: upcomingAppointments,
            pastAppointments: pastAppointments,
            messageThreads: messageThreads,
            testResults: testResults,
            medications: medications,
            billingAccounts: billingAccounts
        )
    }
}

// MARK: - Formatting helpers

extension Date {
    var appointmentStyle: String {
        formatted(.dateTime.weekday(.wide).month(.wide).day().hour().minute())
    }
    var shortStyle: String {
        formatted(.dateTime.month(.abbreviated).day().year())
    }
    var timeStyle: String {
        formatted(.dateTime.hour().minute())
    }
}
