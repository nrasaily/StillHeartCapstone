import SwiftUI

struct SettingsView: View {
    @Environment(AuthenticationSession.self) private var authentication

    @AppStorage("stillheart.dailyReminder") private var dailyReminder = true
    @AppStorage("stillheart.affirmationReminder") private var affirmationReminder = true
    @AppStorage("stillheart.calmSounds") private var calmSounds = false
    @AppStorage("stillheart.darkMode") private var darkMode = false

    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            VStack(spacing: 20) {
                Text("Settings")
                    .font(.largeTitle.bold())
                    .foregroundStyle(AppTheme.primaryText)

                LazyVGrid(columns: columns, spacing: 20) {

                    SettingCard(title: "Reminder", icon: "bell", color: .orange, isOn: $dailyReminder)

                    SettingCard(title: "Affirmation", icon: "sparkles", color: .purple, isOn: $affirmationReminder)

                    SettingCard(title: "Calm Sounds", icon: "music.note", color: .blue, isOn: $calmSounds)

                    SettingCard(title: "Dark Mode", icon: "moon", color: .indigo, isOn: $darkMode)

                    NavigationLink {
                        ProfileView()
                    } label: {
                        StaticSettingCard(title: "Profile", icon: "person.crop.circle", color: .green)
                    }

                    if authentication.isSignedIn {
                        Button {
                            authentication.signOut()
                        } label: {
                            StaticSettingCard(title: "Logout", icon: "rectangle.portrait.and.arrow.right", color: .red)
                        }
                    }
                }
                .padding()

                Spacer()
            }
        }
    }
}
struct SettingCard: View {
    let title: String
    let icon: String
    let color: Color
    @Binding var isOn: Bool

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.largeTitle)
                .foregroundStyle(AppTheme.accent)

            Text(title)
                .foregroundStyle(AppTheme.primaryText)

            Toggle(title, isOn: $isOn)
                .labelsHidden()
                .tint(AppTheme.accent)
        }
        .frame(maxWidth: .infinity, minHeight: 150)
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }
}

struct StaticSettingCard: View {
    let title: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.largeTitle)
                .foregroundStyle(AppTheme.accent)

            Text(title)
                .foregroundStyle(AppTheme.primaryText)
        }
        .frame(maxWidth: .infinity, minHeight: 150)
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }
}
