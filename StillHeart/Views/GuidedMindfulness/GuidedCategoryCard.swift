import SwiftUI

struct GuidedCategoryCard: View {

    let title: String
    let icon: String
    let count: Int
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {

                Image(systemName: icon)
                    .font(.system(size: 28))
                    .foregroundStyle(.teal)

                Text(title)
                    .font(.headline)
                    .foregroundStyle(.primary)

                Text("\(count) practices")
                    .font(.caption)
                    .foregroundStyle(.secondary)

            }
            .frame(maxWidth: .infinity,
                   minHeight: 120,
                   alignment: .leading)
            .padding()
            .background(
                .thinMaterial,
                in: RoundedRectangle(cornerRadius: 20)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(
                        isSelected ? Color.teal : Color.clear,
                        lineWidth: 2
                    )
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(
            isSelected ? .isSelected : []
        )
    }
}
