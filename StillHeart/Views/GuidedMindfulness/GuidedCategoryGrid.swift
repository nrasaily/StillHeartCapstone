import SwiftUI

struct GuidedCategoryGrid: View {

    let meditations: [GuidedMeditation]

    @Binding var selectedCategory: String

    private let columns = [
        GridItem(.adaptive(minimum: 145), spacing: 16)
    ]

    var body: some View {

        LazyVGrid(columns: columns, spacing: 16) {

            ForEach(GuidedMeditationCategory.allCases) { category in

                GuidedCategoryCard(
                    title: category.rawValue,
                    icon: category.icon,
                    count: meditationCount(for: category),
                    isSelected: selectedCategory == category.rawValue
                ) {
                    selectedCategory =
                        selectedCategory == category.rawValue
                        ? "All"
                        : category.rawValue
                }
            }
        }
    }

    private func meditationCount(
        for category: GuidedMeditationCategory
    ) -> Int {

        meditations.filter {
            $0.category == category.rawValue
        }.count
    }
}
