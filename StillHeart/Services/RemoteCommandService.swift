import Foundation
import MediaPlayer

@MainActor
final class RemoteCommandService {

    private let center = MPRemoteCommandCenter.shared()

    private var targets: [(MPRemoteCommand, Any)] = []

    func configure(
        onPlay: @escaping @MainActor @Sendable () -> Void,
        onPause: @escaping @MainActor @Sendable () -> Void,
        onStop: @escaping @MainActor @Sendable () -> Void,
        onToggle: @escaping @MainActor @Sendable () -> Void
    ) {

        removeCommands()

        register(center.playCommand, action: onPlay)
        register(center.pauseCommand, action: onPause)
        register(center.stopCommand, action: onStop)
        register(center.togglePlayPauseCommand, action: onToggle)
    }

    private func register(
        _ command: MPRemoteCommand,
        action: @escaping @MainActor @Sendable () -> Void
    ) {

        command.isEnabled = true

        let target = command.addTarget { _ in
            Task { @MainActor in
                action()
            }

            return .success
        }

        targets.append((command, target))
    }

    func removeCommands() {

        for (command, target) in targets {
            command.removeTarget(target)
        }

        targets.removeAll()
    }
}
