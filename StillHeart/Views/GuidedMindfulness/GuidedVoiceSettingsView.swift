import SwiftUI
import AVFoundation

struct GuidedVoiceSettingsView: View {

    @Environment(\.dismiss) private var dismiss

    @State private var store =
        GuidedVoicePreferencesStore.shared

    var body: some View {

        NavigationStack {

            Form {

                Section("Narrator") {

                    Picker(
                        "Voice",
                        selection: $store.preferences.gender
                    ) {
                        ForEach(GuidedVoiceGender.allCases) {
                            gender in

                            Text(gender.title)
                                .tag(gender)
                        }
                    }
                }

                Section("Voice Customization") {

                    VStack(alignment: .leading) {

                        Text("Speaking Speed")

                        Slider(
                            value: $store.preferences.speakingRate,
                            in: 0.2...0.6,
                            step: 0.01
                        )

                        Text(
                            store.preferences.speakingRate,
                            format: .number.precision(
                                .fractionLength(2)
                            )
                        )
                        .foregroundStyle(.secondary)
                    }

                    VStack(alignment: .leading) {

                        Text("Voice Pitch")

                        Slider(
                            value: $store.preferences.pitch,
                            in: 0.5...2.0,
                            step: 0.1
                        )
                    }

                    VStack(alignment: .leading) {

                        Text("Voice Volume")

                        Slider(
                            value: $store.preferences.volume,
                            in: 0...1
                        )

                        Text(
                            store.preferences.volume,
                            format: .percent
                        )
                        .foregroundStyle(.secondary)
                    }
                }

                Section("Language") {

                    Toggle(
                        "Automatic Language Detection",
                        isOn: $store.preferences
                            .automaticLanguageDetection
                    )

                    if !store.preferences
                        .automaticLanguageDetection {

                        Picker(
                            "Narration Language",
                            selection: $store.preferences
                                .preferredLanguage
                        ) {

                            ForEach(availableLanguages, id: \.self) {
                                language in

                                Text(
                                    Locale.current.localizedString(
                                        forIdentifier: language
                                    ) ?? language
                                )
                                .tag(language)
                            }
                        }
                    }

                    Text(
                        "Language selection changes the speech voice, not the written translation."
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }

                Section("Natural Pauses") {

                    Slider(
                        value: $store.preferences.sentencePause,
                        in: 0...5,
                        step: 0.5
                    )

                    Text(
                        "\(store.preferences.sentencePause, specifier: "%.1f") seconds"
                    )
                }

                Section("Background Audio") {

                    Toggle(
                        "Gentle Rain",
                        isOn: $store.preferences
                            .backgroundMusicEnabled
                    )

                    if store.preferences.backgroundMusicEnabled {

                        Slider(
                            value: $store.preferences
                                .backgroundMusicVolume,
                            in: 0...0.5
                        )

                        Text(
                            store.preferences.backgroundMusicVolume,
                            format: .percent
                        )
                    }
                }

                Section {

                    Button(
                        "Reset to Defaults",
                        role: .destructive
                    ) {
                        store.reset()
                    }
                }
            }
            .tint(.teal)
            .navigationTitle("Voice Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {

                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }

    private var availableLanguages: [String] {

        Array(
            Set(
                AVSpeechSynthesisVoice.speechVoices()
                    .map(\.language)
                + [store.preferences.preferredLanguage]
            )
        )
        .sorted()
    }
}
