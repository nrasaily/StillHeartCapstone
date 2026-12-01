import Foundation

enum AudioCategory: String, Codable, CaseIterable, Identifiable {

    case rain = "Rain"
    case nature = "Nature"
    case water = "Ocean and Rivers"
    case wind = "Wind and Storms"
    case piano = "Piano"
    case guitar = "Guitar"
    case flute = "Flute"
    case violin = "Violin"
    case singingBowl = "Singing Bowls"
    case ambient = "Ambient Music"
    case fireplace = "Fireplace"
    case meditation = "Guided Meditation"
    case bell = "Meditation Bells"
    case studyFocus = "Study & Focus"
    case focusNoise = "Focus Noise"
    case binauralBeats = "Binaural Beats"

    var id: String {
        rawValue
    }
}
