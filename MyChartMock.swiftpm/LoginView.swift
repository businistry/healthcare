import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var session: Session
    @State private var username = ""
    @State private var password = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                header
                loginForm
                footerLinks
            }
        }
        .background(Theme.background)
        .ignoresSafeArea(edges: .top)
        .scrollDismissesKeyboard(.interactively)
    }

    private var header: some View {
        VStack(spacing: 10) {
            Spacer().frame(height: 80)
            Image(systemName: "heart.text.square.fill")
                .font(.system(size: 52))
                .foregroundStyle(.white)
            Text("MyChart")
                .font(.system(size: 40, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text("Evergreen Health")
                .font(.headline)
                .foregroundStyle(.white.opacity(0.9))
            Spacer().frame(height: 36)
        }
        .frame(maxWidth: .infinity)
        .background(Theme.headerGradient)
    }

    private var loginForm: some View {
        VStack(spacing: 14) {
            TextField("Username", text: $username)
                .textContentType(.username)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(14)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 10))

            SecureField("Password", text: $password)
                .textContentType(.password)
                .padding(14)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 10))

            Button {
                logIn()
            } label: {
                Text("Log In")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)

            Button {
                logIn()
            } label: {
                Label("Log in with Face ID", systemImage: "faceid")
                    .font(.subheadline.weight(.medium))
            }
            .padding(.top, 4)
        }
        .padding(.horizontal, 24)
        .padding(.top, 28)
    }

    private var footerLinks: some View {
        VStack(spacing: 18) {
            HStack(spacing: 24) {
                Button("Forgot username?") {}
                Button("Forgot password?") {}
            }
            .font(.footnote)

            Divider().padding(.horizontal, 40)

            HStack(spacing: 24) {
                footerItem(icon: "person.badge.plus", label: "Sign Up")
                footerItem(icon: "creditcard", label: "Pay as Guest")
                footerItem(icon: "calendar.badge.clock", label: "Estimates")
            }

            Text("Demo app with fictional data — not affiliated with Epic Systems or MyChart.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.top, 8)
        }
        .padding(.top, 32)
        .padding(.bottom, 40)
    }

    private func footerItem(icon: String, label: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
            Text(label)
                .font(.caption)
        }
        .foregroundStyle(Theme.primary)
        .frame(width: 90)
    }

    private func logIn() {
        // Demo build: any credentials (or none) are accepted.
        session.isLoggedIn = true
    }
}
