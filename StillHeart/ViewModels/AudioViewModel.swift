import Foundation
import Observation

@MainActor
@Observable
final class AudioViewModel {

    private let repository: any AudioRepositoryProtocol
    private let audioService: any AudioServiceProtocol
    private let nowPlayingService = NowPlayingService()
    private let remoteCommandService = RemoteCommandService()
    private let interruptionService = AudioInterruptionService()

    let timerViewModel = TimerViewModel()

    private let fadeOutSeconds = 10

    private var hasStartedFadeOut = false
    private var shouldResumeAfterInterruption = false
    private var isInterrupted = false

    private(set) var tracks: [AudioTrack] = []
    private(set) var isLoading = false
    private(set) var isPlaying = false
    private(set) var currentTrack: AudioTrack?

    var errorMessage: String?
    var searchText = ""
    var selectedCategory: AudioCategory?

    init(
        repository: any AudioRepositoryProtocol,
        audioService: any AudioServiceProtocol
    ) {
        self.repository = repository
        self.audioService = audioService

        timerViewModel.setRemainingTimeHandler {
            [weak self] seconds in

            self?.handleRemainingTime(seconds)
        }

        timerViewModel.setCompletionHandler { [weak self] in
            self?.finishTimedSession()
        }
    }

    var filteredTracks: [AudioTrack] {

        tracks.filter { track in

            let matchesCategory =
                selectedCategory == nil ||
                track.category == selectedCategory?.rawValue

            let matchesSearch =
                searchText.isEmpty ||
                track.title.localizedCaseInsensitiveContains(searchText) ||
                track.category.localizedCaseInsensitiveContains(searchText)

            return matchesCategory && matchesSearch
        }
    }

    func loadTracks() async {

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {
            tracks = try await repository.fetchTracks()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func observeAudioInterruptions() {
        interruptionService.startObserving { [weak self] event in
            self?.handleAudioInterruption(event)
        }
    }

    #if DEBUG

    func simulateInterruption(
        _ event: AudioInterruptionEvent
    ) {
        print("DEBUG: Simulating audio interruption.")
        handleAudioInterruption(event)
    }

    #endif

    private func handleAudioInterruption(
        _ event: AudioInterruptionEvent
    ) {
        guard audioService.currentTrack != nil else {
            return
        }

        switch event {

        case .began:
            guard !isInterrupted else { return }

            let wasPlaying = isPlaying || timerViewModel.isRunning

            isInterrupted = true

            pause()

            shouldResumeAfterInterruption =
                wasPlaying && audioService.currentTrack != nil

            print("Audio interruption began.")

        case .ended(let shouldResume):
            guard isInterrupted else { return }

            let canResume =
                shouldResume &&
                shouldResumeAfterInterruption

            isInterrupted = false
            shouldResumeAfterInterruption = false

            if canResume {
                resume()
            }

        case .headphonesDisconnected:
            shouldResumeAfterInterruption = false
            pause()
        }
    }

    func play(_ track: AudioTrack) async {
        guard !isInterrupted else { return }
        shouldResumeAfterInterruption = false
        interruptionService.stopObserving()

        errorMessage = nil

        do {
            audioService.stop()
            timerViewModel.cancel()
            hasStartedFadeOut = false

            try await audioService.play(track: track)

            if audioService.isPlaying {
                timerViewModel.start()
                observeAudioInterruptions()
            }
        } catch {
            errorMessage = error.localizedDescription
        }

        refreshPlaybackState()
    }

    func pause() {
        shouldResumeAfterInterruption = false
        audioService.pause()

        audioService.restoreVolume()

        hasStartedFadeOut = false
        timerViewModel.pause()
        refreshPlaybackState()
    }

    func resume() {
        guard !isInterrupted else { return }
        shouldResumeAfterInterruption = false

        errorMessage = nil

        do {
            try audioService.resume()

            if audioService.isPlaying {
                timerViewModel.resume()

                handleRemainingTime(
                    timerViewModel.remainingSeconds
                )
            }
        } catch {
            errorMessage = error.localizedDescription
        }

        refreshPlaybackState()
    }

    func stop() {
        shouldResumeAfterInterruption = false
        isInterrupted = false
        interruptionService.stopObserving()
        audioService.stop()
        timerViewModel.cancel()

        hasStartedFadeOut = false
        refreshPlaybackState()
    }

    private func handleRemainingTime(
        _ seconds: Int
    ) {

        guard timerViewModel.isRunning,
              audioService.isPlaying,
              seconds > 0,
              seconds <= fadeOutSeconds,
              !hasStartedFadeOut else {
            return
        }

        hasStartedFadeOut = true

        audioService.fadeOut(
            duration: TimeInterval(seconds)
        )
    }

    private func finishTimedSession() {
        shouldResumeAfterInterruption = false
        isInterrupted = false
        interruptionService.stopObserving()

        hasStartedFadeOut = false
        audioService.stop()
        refreshPlaybackState()
    }

    func seek(to time: TimeInterval) {
        audioService.seek(to: time)
    }

    private(set) var volume: Float = 0.7
    private(set) var previousVolume: Float = 0.7

    var isMuted: Bool {
        volume == 0
    }

    func toggleMute() {
        if isMuted {
            setVolume(previousVolume > 0 ? previousVolume : 0.7)
        } else {
            setVolume(0)
        }
    }

    func setVolume(_ volume: Float) {
        let newVolume = max(0, min(volume, 1))

        if self.volume > 0 {
            previousVolume = self.volume
        }

        self.volume = newVolume
        audioService.setVolume(newVolume)

        if hasStartedFadeOut {

            hasStartedFadeOut = false

            handleRemainingTime(
                timerViewModel.remainingSeconds
            )
        }
    }

    func refreshPlaybackState() {
        let playing = audioService.isPlaying
        let track = audioService.currentTrack

        let changed =
            isPlaying != playing ||
            currentTrack?.id != track?.id

        isPlaying = playing
        currentTrack = track

        guard changed else {
            return
        }

        if let track {
            remoteCommandService.configure(
                onPlay: { [weak self] in
                    guard let self, !self.isPlaying,
                          self.currentTrack != nil else { return }
                    self.resume()
                },
                onPause: { [weak self] in
                    guard let self, self.isPlaying else { return }
                    self.pause()
                },
                onStop: { [weak self] in
                    self?.stop()
                },
                onToggle: { [weak self] in
                    guard let self,
                          self.currentTrack != nil else { return }

                    if self.isPlaying {
                        self.pause()
                    } else {
                        self.resume()
                    }
                }
            )

            nowPlayingService.update(
                track: track,
                isPlaying: playing
            )
        } else {
            remoteCommandService.removeCommands()
            nowPlayingService.clear()
        }
    }

    var currentTime: TimeInterval {
        audioService.currentTime
    }

    var duration: TimeInterval {
        audioService.duration
    }
}
