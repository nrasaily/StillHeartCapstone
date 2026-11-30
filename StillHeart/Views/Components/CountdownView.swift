import SwiftUI

struct CountdownView: View {

    let remainingSeconds: Int
    let totalSeconds: Int

    private var progress: Double {

        guard totalSeconds > 0 else {
            return 1
        }

        return min(
            1,
            max(
                0,
                Double(remainingSeconds) / Double(totalSeconds)
            )
        )
    }

    private var formattedTime: String {

        let seconds = max(0, remainingSeconds)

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

    var body: some View {

        ZStack {

            Circle()
                .stroke(
                    Color.secondary.opacity(0.2),
                    lineWidth: 8
                )

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    Color.accentColor,
                    style: StrokeStyle(
                        lineWidth: 8,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.3), value: progress)

            VStack(spacing: 8) {

                Text(formattedTime)
                    .font(.system(size: 42, weight: .light))
                    .monospacedDigit()

                Text("Time remaining")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 220, height: 220)
        .padding()
    }
}

#Preview {
    CountdownView(
        remainingSeconds: 900,
        totalSeconds: 1200
    )
}
