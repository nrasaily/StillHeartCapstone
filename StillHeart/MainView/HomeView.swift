
import SwiftUI

struct HomeView: View {

    @Environment(AuthenticationSession.self) private var authentication

    @State private var selectedTab: HomeTab = .home
    @State private var searchText = ""

    enum HomeTab: Hashable {
        case home
        case audio
        case explore
        case journey
        case settings
    }

    var body: some View {

        TabView(selection: $selectedTab) {

            NavigationStack {
                homeContent
                    .toolbar {
                        homeToolbar
                    }
            }
            .tabItem {
                Label("Home", systemImage: "house")
            }
            .tag(HomeTab.home)

            NavigationStack {
                StillnessAudioView()
            }
            .tabItem {
                Label("Audio", systemImage: "headphones")
            }
            .tag(HomeTab.audio)

            NavigationStack {
                exploreContent
            }
            .tabItem {
                Label("Explore", systemImage: "book")
            }
            .tag(HomeTab.explore)

            NavigationStack {
                MoodTracker()
            }
            .tabItem {
                Label("Journey", systemImage: "chart.bar")
            }
            .tag(HomeTab.journey)

            NavigationStack {
                SettingsView()
            }
            .tabItem {
                Label("Settings", systemImage: "gearshape")
            }
            .tag(HomeTab.settings)
        }
        .tint(AppTheme.accent)
        .preferredColorScheme(.dark)
    }

    // MARK: - Home Screen

    private var homeContent: some View {

        ZStack {

            AppTheme.background
                .ignoresSafeArea()

            ScrollView {

                VStack(alignment: .leading, spacing: 28) {

                    header

                    searchBar

                    if filteredFeatures.isEmpty {

                        ContentUnavailableView(
                            "No Features Found",
                            systemImage: "magnifyingglass",
                            description: Text(
                                "Try another search."
                            )
                        )

                    } else {

                        featureSections(
                            features: filteredFeatures
                        )
                    }

                    Text("Peace begins within.")
                        .font(.body.italic())
                        .foregroundStyle(
                            AppTheme.secondaryText
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 24)
                }
                .padding(20)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(
            AppTheme.background,
            for: .navigationBar
        )
        .toolbarBackground(
            .visible,
            for: .navigationBar
        )
        .toolbarBackground(
            AppTheme.surface,
            for: .tabBar
        )
        .toolbarBackground(
            .visible,
            for: .tabBar
        )
    }

    // MARK: - Header

    private var header: some View {

        VStack(spacing: 10) {

            Image(systemName: "heart.circle")
                .font(.system(size: 52))
                .foregroundStyle(AppTheme.accent)
                .accessibilityHidden(true)

            Text("StillHeart")
                .font(
                    .system(
                        size: 36,
                        weight: .bold,
                        design: .rounded
                    )
                )
                .foregroundStyle(AppTheme.primaryText)

            Text("A journey within.")
                .font(.title3)
                .foregroundStyle(AppTheme.secondaryText)

            Text("Find peace within yourself.")
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
    }

    // MARK: - Search

    private var searchBar: some View {

        HStack(spacing: 12) {

            Image(systemName: "magnifyingglass")
                .foregroundStyle(AppTheme.accent)

            TextField(
                "Search 60 features",
                text: $searchText
            )
            .foregroundStyle(AppTheme.primaryText)
            .accessibilityLabel("Search features")

            if !searchText.isEmpty {

                Button {
                    searchText = ""
                } label: {

                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(
                            AppTheme.secondaryText
                        )
                }
                .accessibilityLabel("Clear search")
            }
        }
        .padding(16)
        .background(AppTheme.surface)
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
    }

    private var filteredFeatures: [StillHeartFeature] {

        let query = searchText
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .replacingOccurrences(
                of: "menifest",
                with: "manifest"
            )

        guard !query.isEmpty else {
            return StillHeartFeature.catalog
        }

        return StillHeartFeature.catalog.filter {

            $0.title.localizedCaseInsensitiveContains(query)
            ||
            $0.category.localizedCaseInsensitiveContains(query)
        }
    }

    // MARK: - Reusable Feature Sections

    private func featureSections(
        features: [StillHeartFeature]
    ) -> some View {

        VStack(alignment: .leading, spacing: 28) {

            ForEach(
                StillHeartFeature.categories,
                id: \.self
            ) { category in

                let items = features.filter {
                    $0.category == category
                }

                if !items.isEmpty {

                    FeatureSectionView(
                        title: category,
                        features: items,
                        availableFeatures:
                            FeatureRouter.availableFeatures
                    ) { feature in

                        FeatureRouter.destination(
                            for: feature
                        )
                    }
                }
            }
        }
    }

    // MARK: - Explore Screen

    private var exploreContent: some View {

        ZStack {

            AppTheme.background
                .ignoresSafeArea()

            ScrollView {

                VStack(alignment: .leading, spacing: 28) {

                    Text("Discover Yourself")
                        .font(.largeTitle.bold())
                        .foregroundStyle(
                            AppTheme.primaryText
                        )

                    Text(
                        "Explore wisdom, healing and personal growth."
                    )
                    .foregroundStyle(
                        AppTheme.secondaryText
                    )

                    featureSections(
                        features: StillHeartFeature.catalog
                    )
                }
                .padding(20)
            }
        }
        .navigationTitle("Explore")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var homeToolbar: some ToolbarContent {

        ToolbarItem(placement: .topBarLeading) {

            NavigationLink {
                ProfileView()
            } label: {

                Image(systemName: "person.circle")
                    .foregroundStyle(AppTheme.accent)
            }
            .accessibilityLabel("Profile")
        }

        ToolbarItemGroup(placement: .topBarTrailing) {

            NavigationLink {
                MoodTracker()
            } label: {

                Image(systemName: "face.smiling")
                    .foregroundStyle(AppTheme.accent)
            }
            .accessibilityLabel("Mood tracker")

            Button {
                selectedTab = .settings
            } label: {

                Image(systemName: "gearshape")
                    .foregroundStyle(AppTheme.accent)
            }
            .accessibilityLabel("Settings")

            if authentication.isSignedIn {
                Button {
                    authentication.signOut()
                } label: {

                    Image(
                        systemName:
                            "rectangle.portrait.and.arrow.right"
                    )
                    .foregroundStyle(AppTheme.accent)
                }
                .accessibilityLabel("Log out")
            }
        }
    }
}

struct HomeCardView: View {
    let title: String
    let subtitle: String
    let systemImage: String
    let cardColor: Color

    var body: some View {
        HStack(spacing: 16) {
            ZStack {


                Image(systemName: systemImage)
                    .font(.system(size: 32, weight: .medium))
                    .foregroundStyle(AppTheme.accent)
                    .frame(width: 54, height: 54)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.title3.bold())
                    .foregroundStyle(AppTheme.primaryText)

                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
                    .multilineTextAlignment(.leading)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundStyle(AppTheme.accent)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 24)
            .fill(cardColor))
        //.background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(radius: 4)
    }
}

// Temporary placeholders so this file compiles “just like before”.
// Replace these with your real implementations when ready.

struct MoodEntryView: View {
    var body: some View {
        Text("Mood Tracking")
            .font(.title.bold())
            .padding()
            .navigationTitle("Mood")
    }
}

#Preview {
    HomeView().environment(AuthenticationSession())
}
