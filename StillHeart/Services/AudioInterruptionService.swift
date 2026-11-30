import Foundation
import AVFoundation

enum AudioInterruptionEvent: Sendable {

    case began
    case ended(shouldResume: Bool)
    case headphonesDisconnected

}

@MainActor
final class AudioInterruptionService {

    private var observers: [NSObjectProtocol] = []

    func startObserving(
        onEvent: @escaping @MainActor @Sendable
        (AudioInterruptionEvent) -> Void
    ) {

        stopObserving()

        let center = NotificationCenter.default

        let interruptionObserver = center.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: nil,
            queue: .main
        ) { notification in

            guard let rawType = notification.userInfo?[
                AVAudioSessionInterruptionTypeKey
            ] as? UInt,

            let type = AVAudioSession.InterruptionType(
                rawValue: rawType
            ) else {
                return
            }

            switch type {

            case .began:

                Task { @MainActor in
                    onEvent(.began)
                }

            case .ended:

                let rawOptions = notification.userInfo?[
                    AVAudioSessionInterruptionOptionKey
                ] as? UInt ?? 0

                let options = AVAudioSession.InterruptionOptions(
                    rawValue: rawOptions
                )

                let shouldResume = options.contains(.shouldResume)

                Task { @MainActor in
                    onEvent(.ended(shouldResume: shouldResume))
                }

            @unknown default:
                break
            }
        }

        observers.append(interruptionObserver)

        let routeObserver = center.addObserver(
            forName: AVAudioSession.routeChangeNotification,
            object: nil,
            queue: .main
        ) { notification in

            guard let rawReason = notification.userInfo?[
                AVAudioSessionRouteChangeReasonKey
            ] as? UInt,

            let reason = AVAudioSession.RouteChangeReason(
                rawValue: rawReason
            ) else {
                return
            }

            if reason == .oldDeviceUnavailable {

                Task { @MainActor in
                    onEvent(.headphonesDisconnected)
                }
            }
        }

        observers.append(routeObserver)
    }

    func stopObserving() {

        for observer in observers {
            NotificationCenter.default.removeObserver(observer)
        }

        observers.removeAll()
    }
}
