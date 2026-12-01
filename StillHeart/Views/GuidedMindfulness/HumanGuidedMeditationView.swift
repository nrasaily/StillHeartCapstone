import SwiftUI

struct HumanGuidedMeditationView: View {

    private let categories = [
        ("Breathing Meditation", "wind"),
        ("Body Scan", "figure.stand"),
        ("Sleep Meditation", "moon.stars"),
        ("Stress Relief", "leaf"),
        ("Loving-Kindness", "heart"),
        ("Emotional Healing", "heart.circle"),
        ("Self-Compassion", "hands.sparkles"),
        ("Present-Moment Awareness", "sun.max"),
        ("Deep Relaxation", "water.waves"),
        ("Spiritual Meditation", "sparkles")
    ]

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 20) {

                Text("Guided Meditation")
                    .font(.largeTitle.bold())

                Text("Human-led meditation sessions for stillness, awareness and inner peace.")
                    .foregroundStyle(.secondary)

                LazyVGrid(
                    columns: [
                        GridItem(.adaptive(minimum: 145))
                    ],
                    spacing: 16
                ) {

                    ForEach(categories.indices, id: \.self) { index in

                        NavigationLink {

                            ContentUnavailableView(
                                categories[index].0,
                                systemImage: "headphones",
                                description: Text(
                                    "Human-recorded sessions are coming soon."
                                )
                            )
                            .navigationTitle(categories[index].0)

                        } label: {

                            VStack(spacing: 14) {

                                Image(
                                    systemName: categories[index].1
                                )
                                .font(.system(size: 30))
                                .foregroundStyle(.teal)

                                Text(categories[index].0)
                                    .font(.headline)
                                    .multilineTextAlignment(.center)

                                Text("Coming soon")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 145)
                            .background(
                                .thinMaterial,
                                in: RoundedRectangle(
                                    cornerRadius: 20
                                )
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}
