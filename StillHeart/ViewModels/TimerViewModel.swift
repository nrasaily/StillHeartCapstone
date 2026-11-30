import Foundation
import Observation

@MainActor
@Observable
final class TimerViewModel {

    var selectedMinutes: Int = 15

    private let timerService: MeditationTimerService

    init(service: MeditationTimerService? = nil) {
        self.timerService = service ?? MeditationTimerService()
    }

    var state: MeditationTimerState {
        timerService.state
    }

    var remainingSeconds: Int {
        timerService.remainingSeconds
    }

    var totalSeconds: Int {
        timerService.totalSeconds
    }

    var isRunning: Bool {
        state == .running
    }

    var isPaused: Bool {
        state == .paused
    }

    var isCompleted: Bool {
        state == .completed
    }

    var isContinuous: Bool {
        selectedMinutes == 0
    }

    func start() {
        timerService.start(minutes: selectedMinutes)
    }

    func pause() {
        timerService.pause()
    }

    func resume() {
        timerService.resume()
    }

    func cancel() {
        timerService.cancel()
    }

    func setRemainingTimeHandler(
        _ handler: @escaping (Int) -> Void
    ) {
        timerService.onRemainingTimeChanged = handler
    }

    func setCompletionHandler(
        _ handler: @escaping () -> Void
    ) {
        timerService.onCompletion = handler
    }
}
