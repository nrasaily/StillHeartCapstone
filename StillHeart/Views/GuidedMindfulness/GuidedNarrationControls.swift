import SwiftUI

struct GuidedNarrationControls: View {

    let viewModel: GuidedNarrationViewModel
    let text: String
    let language: String

    @State private var showVoiceSettings = false

    var body: some View {

        VStack(spacing: 16) {

            Button {
                viewModel.stop()
                showVoiceSettings = true
            } label: {
                Label(
                    "Voice Settings",
                    systemImage: "slider.horizontal.3"
                )
                .font(.subheadline)
            }
            .tint(.teal)

            Text("Guided Narration")
                .font(.headline)

            Text(statusText)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 24) {

                Button {
                    switch viewModel.state {

                    case .idle:
                        viewModel.play(
                            text: text,
                            language: language
                        )

                    case .playing:
                        viewModel.pause()

                    case .paused:
                        viewModel.resume()
                    }
                } label: {
                    Image(systemName: playbackIcon)
                        .font(.system(size: 28))
                        .frame(width: 64, height: 64)
                        .background(Color.teal)
                        .foregroundStyle(.white)
                        .clipShape(Circle())
                }
                .accessibilityLabel(playbackLabel)

                Button {
                    viewModel.stop()
                } label: {
                    Image(systemName: "stop.fill")
                        .font(.system(size: 22))
                        .frame(width: 52, height: 52)
                        .background(.thinMaterial)
                        .clipShape(Circle())
                }
                .disabled(viewModel.state == .idle)
                .accessibilityLabel("Stop narration")
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .sheet(isPresented: $showVoiceSettings) {
            GuidedVoiceSettingsView()
        }
        .background(
            .thinMaterial,
            in: RoundedRectangle(cornerRadius: 24)
        )
    }

    private var playbackIcon: String {
        viewModel.state == .playing
            ? "pause.fill"
            : "play.fill"
    }

    private var playbackLabel: String {
        switch viewModel.state {
        case .idle: return "Play narration"
        case .playing: return "Pause narration"
        case .paused: return "Resume narration"
        }
    }

    private var statusText: String {
        switch viewModel.state {
        case .idle: return "Ready to begin"
        case .playing: return "Narration playing"
        case .paused: return "Narration paused"
        }
    }
}
