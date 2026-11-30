import Foundation
import Observation

enum MeditationTimerState {
    case idle
    case running
    case paused
    case completed
}

@MainActor
@Observable
final class MeditationTimerService {

    private(set) var state: MeditationTimerState = .idle

    private(set) var totalSeconds: Int = 0
    private(set) var remainingSeconds: Int = 0

    private var deadline: ContinuousClock.Instant?
    private let clock = ContinuousClock()

    @ObservationIgnored
    private var timerTask: Task<Void, Never>?

    var onCompletion: (() -> Void)?

    var onRemainingTimeChanged: ((Int) -> Void)?

    var isRunning: Bool {
        state == .running
    }

    func start(minutes: Int) {

        cancel()

        guard minutes > 0 else {
            return
        }

        totalSeconds = minutes * 60
        remainingSeconds = totalSeconds

        deadline = clock.now.advanced(
            by: .seconds(totalSeconds)
        )

        state = .running

        beginCountdown()
    }

    private func beginCountdown() {

        timerTask?.cancel()

        timerTask = Task { [weak self] in

            while !Task.isCancelled {

                guard self?.state == .running else {
                    return
                }

                self?.updateRemainingTime()

                if self?.state != .running {
                    return
                }

                do {
                    try await Task.sleep(
                        for: .milliseconds(200)
                    )
                } catch {
                    return
                }
            }
        }
    }

    private func updateRemainingTime() {

        guard let deadline else {
            return
        }

        let duration = clock.now.duration(to: deadline)
        let parts = duration.components

        let seconds = Double(parts.seconds)
            + Double(parts.attoseconds) / 1e18

        remainingSeconds = max(
            0,
            Int(ceil(seconds))
        )

        onRemainingTimeChanged?(remainingSeconds)

        if remainingSeconds == 0 {
            complete()
        }
    }

    func pause() {

        guard state == .running else {
            return
        }

        updateRemainingTime()

        guard state == .running else {
            return
        }

        timerTask?.cancel()
        timerTask = nil

        deadline = nil
        state = .paused
    }

    func resume() {

        guard state == .paused else {
            return
        }

        deadline = clock.now.advanced(
            by: .seconds(remainingSeconds)
        )

        state = .running

        beginCountdown()
    }

    func cancel() {

        timerTask?.cancel()
        timerTask = nil

        deadline = nil
        totalSeconds = 0
        remainingSeconds = 0

        state = .idle
    }

    private func complete() {

        timerTask?.cancel()
        timerTask = nil

        deadline = nil
        remainingSeconds = 0

        state = .completed

        onCompletion?()
    }
}
