import Foundation

struct StillHeartFeature: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let icon: String
    let category: String
}

extension StillHeartFeature {

    static let catalog: [StillHeartFeature] = {

        let groups: [(String, [(String, String)])] = [

            ("Daily Practices", [
                ("Stillness", "leaf"),
                ("Healing Audio", "headphones"),
                ("Breathwork", "wind"),
                ("Deep Sleep", "moon"),
                ("Mindfulness", "brain.head.profile"),
                ("Mindfulness Exercises", "figure.mind.and.body"),
            ("Guided Meditation", "headphones"),
                ("Reflection", "book")
            ]),

            ("Wisdom & Self-Discovery", [
                ("Wisdom", "book"),
                ("Awareness", "eye"),
                ("Consciousness", "brain.head.profile"),
                ("Self-Inquiry", "magnifyingglass"),
                ("Enlightenment", "sun.max"),
                ("Acceptance", "hand.raised"),
                ("Detachment", "bird"),
                ("Inner Peace", "leaf"),
                ("Life Lessons", "book.closed"),
                ("Present Moment", "clock"),
                ("Philosophy", "books.vertical"),
                ("Self-Realization", "sparkles"),
                ("Impermanence", "hourglass")
            ]),

            ("Emotional Healing", [
                ("Forgiveness", "hands.sparkles"),
                ("Metta", "heart"),
                ("Self-Love", "heart.circle"),
                ("Letting Go", "bird"),
                ("Inner Strength", "shield"),
                ("Compassion", "hands.sparkles"),
                ("Hope", "sunrise"),
                ("Healing", "cross.case"),
                ("Grounding", "tree"),
                ("Balance", "scale.3d"),
                ("Kindness", "hand.raised"),
                ("Happiness", "face.smiling"),
                ("Emotional Release", "water.waves"),
                ("Resilience", "shield")
            ]),

            ("Manifestation & Growth", [
                ("Manifestation", "sunrise"),
                ("Affirmation", "sparkles"),
                ("Gratitude", "heart"),
                ("Intention", "target"),
                ("Visualization", "eye"),
                ("Abundance", "sparkles"),
                ("Purpose", "location.north.line"),
                ("Confidence", "shield"),
                ("Transformation", "arrow.triangle.2.circlepath"),
                ("Motivation", "flame"),
                ("Discipline", "calendar"),
                ("Patience", "clock"),
                ("Courage", "mountain.2"),
                ("Focus", "scope"),
                ("Growth", "leaf")
            ]),

            ("Spirituality & Connection", [
                ("Silence", "speaker.slash"),
                ("Harmony", "music.note"),
                ("Oneness", "infinity"),
                ("Humanity", "person.2"),
                ("Universal Love", "heart"),
                ("Equanimity", "scale.3d"),
                ("Tranquility", "water.waves"),
                ("Serenity", "moon.stars"),
                ("Awakening", "sunrise"),
                ("Freedom", "bird"),
                ("Simplicity", "leaf"),
                ("Nature", "tree")
            ])
        ]

        return groups.flatMap { group in
            group.1.map { item in
                StillHeartFeature(
                    id: item.0.lowercased()
                        .replacingOccurrences(of: " ", with: "-"),
                    title: item.0,
                    icon: item.1,
                    category: group.0
                )
            }
        }
    }()

    static var categories: [String] {
        var result: [String] = []

        for feature in catalog {
            if !result.contains(feature.category) {
                result.append(feature.category)
            }
        }

        return result
    }

    static func features(
        in category: String
    ) -> [StillHeartFeature] {
        catalog.filter {
            $0.category == category
        }
    }
}
