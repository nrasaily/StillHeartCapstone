import SwiftUI

struct FeatureCard: View {

    let feature: StillHeartFeature
    let isAvailable: Bool

    var body: some View {

        VStack(spacing: 12) {

            Image(systemName: feature.icon)
                .font(.system(size: 34, weight: .medium))
                .foregroundStyle(AppTheme.accent)
                .accessibilityHidden(true)

            Text(feature.title)
                .font(.headline)
                .foregroundStyle(AppTheme.primaryText)
                .multilineTextAlignment(.center)

            Text(isAvailable ? "Explore" : "Coming Soon")
                .font(.caption)
                .foregroundStyle(
                    isAvailable
                    ? AppTheme.accent
                    : AppTheme.secondaryText
                )
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .frame(minHeight: 140)
        .background(AppTheme.surface)
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    LazyVGrid(
        columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ],
        spacing: 16
    ) {
        ForEach(
            Array(StillHeartFeature.catalog.prefix(6))
        ) { feature in
            FeatureCard(
                feature: feature,
                isAvailable: false
            )
        }
    }
    .padding()
    .frame(maxHeight: .infinity)
    .background(AppTheme.background)
}
