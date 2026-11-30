import SwiftUI

struct FeatureComingSoonView: View {

    let feature: StillHeartFeature

    var body: some View {

        ZStack {

            AppTheme.background
                .ignoresSafeArea()

            ScrollView {

                VStack(spacing: 24) {

                    Image(systemName: feature.icon)
                        .font(.system(size: 64))
                        .foregroundStyle(AppTheme.accent)
                        .accessibilityHidden(true)

                    Text(feature.title)
                        .font(.largeTitle.bold())
                        .foregroundStyle(AppTheme.primaryText)

                    Text(feature.category)
                        .font(.headline)
                        .foregroundStyle(AppTheme.secondaryText)

                    VStack(spacing: 16) {

                        Image(systemName: "clock")
                            .font(.largeTitle)
                            .foregroundStyle(AppTheme.highlight)

                        Text("Coming Soon")
                            .font(.title2.bold())
                            .foregroundStyle(AppTheme.highlight)

                        Text("We are preparing a meaningful experience for your journey within.")
                            .foregroundStyle(AppTheme.secondaryText)
                            .multilineTextAlignment(.center)
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity)
                    .background(AppTheme.surface)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 20)
                    )

                    Text("Every journey begins with a single step.")
                        .font(.body.italic())
                        .foregroundStyle(AppTheme.secondaryText)
                        .multilineTextAlignment(.center)
                }
                .padding(24)
                .padding(.top, 40)
            }
        }
        .navigationTitle(feature.title)
        .navigationBarTitleDisplayMode(.inline)
        .preferredColorScheme(.dark)
        .tint(AppTheme.accent)
    }
}

#Preview {
    NavigationStack {
        FeatureComingSoonView(
            feature: StillHeartFeature.catalog[6]
        )
    }
}
