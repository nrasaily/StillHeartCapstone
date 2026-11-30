import SwiftUI

@MainActor
struct StillnessAudioView: View {

    @State private var viewModel = AudioViewModel(
        repository: LocalAudioRepository(),
        audioService: AudioService()
    )

    @State private var volume: Float = 0.7
    @State private var showTimerPicker = false

    #if DEBUG
    @State private var showDeveloperTesting = false
    #endif

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                header
                searchBar
                categoryBar
                timerSettings

                if viewModel.isLoading {
                    ProgressView()
                        .tint(AppTheme.accent)
                        .padding()
                } else {
                    audioList
                }
            }
            .padding(20)
        }
        .background {
            AppTheme.background.ignoresSafeArea()
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if viewModel.currentTrack != nil {
                playerControls
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(AppTheme.background)
            }
        }
        .navigationTitle("Healing Audio")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(
            AppTheme.background,
            for: .navigationBar
        )
        .toolbarBackground(
            .visible,
            for: .navigationBar
        )
        .preferredColorScheme(.dark)
        .tint(AppTheme.accent)

        #if DEBUG
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showDeveloperTesting = true
                } label: {
                    Image(systemName: "ladybug")
                }
                .accessibilityLabel("Developer Testing")
            }
        }
        .sheet(isPresented: $showDeveloperTesting) {
            developerTestingSheet
        }
        #endif

        .task {
            await viewModel.loadTracks()
        }
        .task {
            while !Task.isCancelled {
                viewModel.refreshPlaybackState()

                do {
                    try await Task.sleep(
                        for: .milliseconds(500)
                    )
                } catch {
                    break
                }
            }
        }
        .onDisappear {
            viewModel.stop()
        }
        .alert(
            "Audio Error",
            isPresented: Binding(
                get: {
                    viewModel.errorMessage != nil
                },
                set: { presented in
                    if !presented {
                        viewModel.errorMessage = nil
                    }
                }
            )
        ) {
            Button("OK", role: .cancel) {
                viewModel.errorMessage = nil
            }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 8) {
            Image(systemName: "headphones")
                .font(.system(size: 36))
                .foregroundStyle(AppTheme.accent)

            Text("Healing Audio")
                .font(.title.bold())

            Text("Find peace in every sound")
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)

            Text("\(viewModel.tracks.count) audio tracks")
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)
        }
        .foregroundStyle(AppTheme.primaryText)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }

    // MARK: - Search

    private var searchBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(AppTheme.accent)

            TextField(
                "Search audio...",
                text: $viewModel.searchText
            )

            if !viewModel.searchText.isEmpty {
                Button {
                    viewModel.searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                }
                .accessibilityLabel("Clear search")
            }
        }
        .foregroundStyle(AppTheme.primaryText)
        .padding(16)
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Categories

    private var categoryBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                categoryButton(title: "All", category: nil)

                ForEach(AudioCategory.allCases) { category in
                    categoryButton(
                        title: category.rawValue,
                        category: category
                    )
                }
            }
        }
    }

    private func categoryButton(
        title: String,
        category: AudioCategory?
    ) -> some View {

        let selected = viewModel.selectedCategory == category

        return Button {
            viewModel.selectedCategory = category
        } label: {
            Text(title)
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, 16)
                .frame(minHeight: 44)
                .foregroundStyle(
                    selected
                    ? AppTheme.background
                    : AppTheme.primaryText
                )
                .background(
                    selected
                    ? AppTheme.accent
                    : AppTheme.surface
                )
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(
            selected ? .isSelected : []
        )
    }

    // MARK: - Timer Settings

    private var timerSettings: some View {
        DisclosureGroup(isExpanded: $showTimerPicker) {

            TimerPicker(
                selectedMinutes: Binding(
                    get: {
                        viewModel.timerViewModel.selectedMinutes
                    },
                    set: {
                        viewModel.timerViewModel.selectedMinutes = $0
                    }
                )
            )
            .disabled(viewModel.currentTrack != nil)

            if viewModel.currentTrack != nil {
                Text("Stop playback to change the duration.")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }

        } label: {
            HStack {
                Image(systemName: "timer")
                    .foregroundStyle(AppTheme.accent)

                Text("Session Duration")

                Spacer()

                Text(
                    viewModel.timerViewModel.selectedMinutes == 0
                    ? "No Timer"
                    : "\(viewModel.timerViewModel.selectedMinutes) min"
                )
                .foregroundStyle(AppTheme.secondaryText)
            }
        }
        .foregroundStyle(AppTheme.primaryText)
        .padding(16)
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Audio Library

    private var audioList: some View {
        LazyVStack(spacing: 12) {

            if viewModel.filteredTracks.isEmpty {
                ContentUnavailableView(
                    "No Audio Found",
                    systemImage: "music.note",
                    description: Text(
                        "Try another search or category."
                    )
                )
                .foregroundStyle(AppTheme.secondaryText)
            }

            ForEach(viewModel.filteredTracks) { track in
                Button {
                    Task {
                        await viewModel.play(track)
                    }
                } label: {
                    audioRow(track)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func audioRow(_ track: AudioTrack) -> some View {

        let isCurrent = viewModel.currentTrack?.id == track.id

        return HStack(spacing: 14) {
            Image(systemName: "waveform")
                .font(.title2)
                .foregroundStyle(AppTheme.accent)
                .frame(width: 36)

            VStack(alignment: .leading, spacing: 5) {
                Text(track.title)
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)

                Text(track.category)
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }

            Spacer()

            Image(
                systemName: isCurrent && viewModel.isPlaying
                ? "speaker.wave.2.fill"
                : "play.circle.fill"
            )
            .font(.title2)
            .foregroundStyle(AppTheme.accent)
        }
        .padding(16)
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(
                    isCurrent
                    ? AppTheme.accent
                    : Color.clear,
                    lineWidth: 1
                )
        }
    }

    // MARK: - Playback Controls

    private var playerControls: some View {
        VStack(alignment: .leading, spacing: 12) {

            Text("NOW PLAYING")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(AppTheme.secondaryText)

            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(viewModel.currentTrack?.title ?? "")
                        .font(.headline)
                        .lineLimit(2)

                    if viewModel.timerViewModel.totalSeconds > 0 {
                        Text(formattedRemainingTime)
                            .font(
                                .system(
                                    .title2,
                                    design: .rounded
                                )
                                .monospacedDigit()
                            )
                            .foregroundStyle(AppTheme.accent)
                    } else {
                        Label(
                            "Continuous Playback",
                            systemImage: "infinity"
                        )
                        .font(.caption)
                        .foregroundStyle(AppTheme.accent)
                    }
                }

                Spacer()

                Button {
                    if viewModel.isPlaying {
                        viewModel.pause()
                    } else {
                        viewModel.resume()
                    }
                } label: {
                    Image(
                        systemName: viewModel.isPlaying
                        ? "pause.circle.fill"
                        : "play.circle.fill"
                    )
                    .font(.system(size: 44))
                    .foregroundStyle(AppTheme.accent)
                    .frame(minWidth: 44, minHeight: 44)
                }
                .accessibilityLabel(
                    viewModel.isPlaying ? "Pause" : "Play"
                )

                Button {
                    viewModel.stop()
                } label: {
                    Image(systemName: "stop.circle.fill")
                        .font(.system(size: 34))
                        .frame(minWidth: 44, minHeight: 44)
                }
                .accessibilityLabel("Stop")
            }

            if viewModel.timerViewModel.totalSeconds > 0 {
                ProgressView(
                    value: Double(
                        viewModel.timerViewModel.remainingSeconds
                    ),
                    total: Double(
                        viewModel.timerViewModel.totalSeconds
                    )
                )
                .tint(AppTheme.accent)
            }

            HStack {
                Button {
                    viewModel.toggleMute()
                } label: {
                    Image(systemName: viewModel.isMuted
                          ? "speaker.slash.fill"
                          : "speaker.fill")
                        .frame(width: 32, height: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(
                    viewModel.isMuted ? "Unmute" : "Mute"
                )

                Slider(
                    value: Binding(
                        get: { viewModel.volume },
                        set: { viewModel.setVolume($0) }
                    ),
                    in: 0...1
                )
                .tint(AppTheme.accent)
                .accessibilityLabel("Audio volume")

                Button {
                    viewModel.setVolume(1.0)
                } label: {
                    Image(systemName: "speaker.wave.3.fill")
                        .frame(width: 32, height: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Maximum volume")
            }
            .foregroundStyle(AppTheme.secondaryText)
        }
        .foregroundStyle(AppTheme.primaryText)
        .padding(16)
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var formattedRemainingTime: String {
        let seconds = max(
            0,
            viewModel.timerViewModel.remainingSeconds
        )

        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        let remainder = seconds % 60

        if hours > 0 {
            return String(
                format: "%02d:%02d:%02d",
                hours, minutes, remainder
            )
        }

        return String(
            format: "%02d:%02d",
            minutes, remainder
        )
    }

    // MARK: - Developer Testing

    #if DEBUG
    private var developerTestingSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {

                    VStack(alignment: .leading, spacing: 16) {
                        Button {
                            viewModel.simulateInterruption(.began)
                        } label: {
                            Label(
                                "Interruption Began",
                                systemImage: "phone.arrow.down.left"
                            )
                        }

                        Button {
                            viewModel.simulateInterruption(
                                .ended(shouldResume: true)
                            )
                        } label: {
                            Label(
                                "End - Allow Resume",
                                systemImage: "play.circle"
                            )
                        }

                        Button {
                            viewModel.simulateInterruption(
                                .ended(shouldResume: false)
                            )
                        } label: {
                            Label(
                                "End - Deny Resume",
                                systemImage: "pause.circle"
                            )
                        }

                        Button {
                            viewModel.simulateInterruption(
                                .headphonesDisconnected
                            )
                        } label: {
                            Label(
                                "Headphones Disconnected",
                                systemImage: "headphones"
                            )
                        }

                        Divider()

                        Button {
                            viewModel.stop()
                        } label: {
                            Label(
                                "Stop Playback",
                                systemImage: "stop.circle"
                            )
                        }
                    }
                    .buttonStyle(.borderless)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
                    .background(AppTheme.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 20))

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Playback Status")
                            .font(.headline)
                            .foregroundStyle(AppTheme.accent)

                        Text(
                            viewModel.isPlaying
                            ? "Audio: Playing"
                            : "Audio: Paused or Stopped"
                        )

                        Text(
                            viewModel.timerViewModel.isRunning
                            ? "Timer: Running"
                            : "Timer: Not Running"
                        )

                        Text(
                            "Remaining: \(viewModel.timerViewModel.remainingSeconds) seconds"
                        )
                        .monospacedDigit()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
                    .background(AppTheme.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                }
                .padding(20)
            }
            .background(AppTheme.background)
            .foregroundStyle(AppTheme.primaryText)
            .navigationTitle("Developer Testing")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        showDeveloperTesting = false
                    }
                }
            }
            .tint(AppTheme.accent)
        }
        .preferredColorScheme(.dark)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
    #endif
}

#Preview {
    NavigationStack {
        StillnessAudioView()
    }
}
