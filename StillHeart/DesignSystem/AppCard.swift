import SwiftUI

struct AppCard: View {

    let title: String
    let icon: String

    var body: some View {

        VStack(spacing: AppSpacing.medium) {

            Image(systemName: icon)
                .font(
                    .system(
                        size: AppSize.largeIcon,
                        weight: .medium
                    )
                )
                .foregroundStyle(AppTheme.accent)
                .accessibilityHidden(true)

            Text(title)
                .font(AppTypography.headline)
                .foregroundStyle(AppTheme.primaryText)
                .multilineTextAlignment(.center)
        }
        .padding(AppSpacing.large)
        .frame(maxWidth: .infinity)
        .frame(minHeight: 120)
        .background(AppTheme.surface)
        .clipShape(
            RoundedRectangle(
                cornerRadius: AppRadius.large
            )
        )
    }
}

#Preview {

    VStack(spacing: AppSpacing.medium) {

        AppCard(
            title: "Stillness",
            icon: "leaf"
        )

        AppCard(
            title: "Healing Audio",
            icon: "headphones"
        )
    }
    .padding()
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(AppTheme.background)
}
