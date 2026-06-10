import SwiftUI

/// Centralized look-and-feel inspired by the MyChart patient portal.
enum Theme {
    /// Signature MyChart-style red.
    static let primary = Color(red: 0.78, green: 0.09, blue: 0.20)
    static let primaryDark = Color(red: 0.60, green: 0.04, blue: 0.13)

    static let background = Color(uiColor: .systemGroupedBackground)
    static let card = Color(uiColor: .secondarySystemGroupedBackground)

    static let headerGradient = LinearGradient(
        colors: [primary, primaryDark],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

/// Reusable card container used across the dashboard and detail screens.
struct CardBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }
}

extension View {
    func cardStyle() -> some View { modifier(CardBackground()) }
}

/// Small colored capsule label, e.g. "NEW" on an unread test result.
struct TagBadge: View {
    let text: String
    var color: Color = Theme.primary

    var body: some View {
        Text(text)
            .font(.caption2.weight(.bold))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color, in: Capsule())
            .foregroundStyle(.white)
    }
}

/// Circular monogram avatar used for providers and the patient.
struct InitialsAvatar: View {
    let name: String
    var size: CGFloat = 44
    var color: Color = Theme.primary

    private var initials: String {
        let parts = name
            .split(separator: " ")
            .filter { !$0.hasSuffix(".") }   // skip "Dr." / "M.D."
        let letters = parts.prefix(2).compactMap { $0.first }
        return String(letters)
    }

    var body: some View {
        Circle()
            .fill(color.opacity(0.15))
            .frame(width: size, height: size)
            .overlay {
                Text(initials)
                    .font(.system(size: size * 0.4, weight: .semibold))
                    .foregroundStyle(color)
            }
    }
}
