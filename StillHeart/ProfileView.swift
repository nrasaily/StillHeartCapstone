
import SwiftUI

struct ProfileView: View {
    @Environment(AuthenticationSession.self) private var authentication
    @State private var showLogin = false

    var body: some View {

        ZStack {

            AppTheme.background
                .ignoresSafeArea()

            ScrollView {

                VStack(spacing: 24) {

                    Image(systemName: "person.circle")
                        .font(.system(size: 100))
                        .foregroundStyle(AppTheme.accent)

                    Text(
                        authentication.displayName
                        ?? "StillHeart User"
                    )
                    .font(.largeTitle.bold())
                    .foregroundStyle(AppTheme.primaryText)

                    Text("Your personal journey")
                        .foregroundStyle(AppTheme.secondaryText)

                    VStack(alignment: .leading, spacing: 12) {

                        Label(
                            "Email Address",
                            systemImage: "envelope"
                        )
                        .font(.headline)
                        .foregroundStyle(AppTheme.accent)

                        Text(
                            authentication.email
                            ?? "No email found"
                        )
                        .foregroundStyle(AppTheme.primaryText)
                        .textSelection(.enabled)
                    }
                    .padding(20)
                    .frame(
                        maxWidth: .infinity,
                        alignment: .leading
                    )
                    .background(AppTheme.surface)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 20)
                    )

                    if !authentication.isSignedIn {
                        Button("Log In or Sign Up") { showLogin = true }
                            .buttonStyle(.borderedProminent)
                    }

                    VStack(spacing: 16) {

                        Image(systemName: "heart")
                            .font(.largeTitle)
                            .foregroundStyle(AppTheme.accent)

                        Text(
                            "Take a breath. You are healing one moment at a time."
                        )
                        .font(.headline)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(AppTheme.secondaryText)
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity)
                    .background(AppTheme.surface)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 20)
                    )
                }
                .padding(20)
                .padding(.top, 30)
            }
        }
        .sheet(isPresented: $showLogin) { LoginView() }
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .preferredColorScheme(.dark)
        .tint(AppTheme.accent)
    }
}
