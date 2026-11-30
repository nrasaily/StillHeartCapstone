import SwiftUI

struct FeatureSectionView<Destination: View>: View {

    let title: String
    let features: [StillHeartFeature]
    let availableFeatures: Set<String>

    @ViewBuilder let destination: (StillHeartFeature) -> Destination

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {

        VStack(alignment: .leading, spacing: 16) {

            Text(title)
                .font(.title2.weight(.semibold))
                .foregroundStyle(AppTheme.accent)
                .accessibilityAddTraits(.isHeader)

            LazyVGrid(columns: columns, spacing: 12) {

                ForEach(features) { feature in

                    NavigationLink {
                        destination(feature)
                    } label: {
                        FeatureCard(
                            feature: feature,
                            isAvailable: availableFeatures.contains(feature.id)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
