//
//  ForgivenessView.swift
//  StillHeart
//

import SwiftUI
import Combine

struct ForgivenessView: View {
    @State private var selectedSeconds: Double = 120
    @State private var secondsRemaining: Int = 120
    @State private var isRunning = false
    @State private var reflectionIndex = 0
    @State private var sessionCompleted = false

    private let maxSeconds: Double = 300

    private let forgivenessPrompts = [
        "Take a moment to release what weighs on your heart. Silently say: I forgive myself. I forgive others. I choose peace over pain.",
        "I release resentment and make room for healing.",
        "I honor my feelings, and I allow myself to move forward with compassion.",
        "Forgiveness does not erase the past, but it frees my heart from carrying it.",
        "I choose peace, grace, and emotional freedom."
    ]

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var progress: Double {
        guard selectedSeconds > 0 else { return 0 }
        return Double(secondsRemaining) / selectedSeconds
    }

    var currentPrompt: String {
        forgivenessPrompts[reflectionIndex]
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.green.opacity(0.15), Color.blue.opacity(0.15)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                Text("Forgiveness")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.green)

                Text("Forgiveness Practice")
                    .font(.title2.bold())
                    .foregroundStyle(.primary)

                VStack(spacing: 16) {
                    Text(currentPrompt)
                        .font(.body)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                        .padding()

                    Button("New Reflection") {
                        reflectionIndex = (reflectionIndex + 1) % forgivenessPrompts.count
                    }
                    .font(.headline)
                    .foregroundStyle(.green)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color.white.opacity(0.9))
                    .clipShape(Capsule())
                    .shadow(radius: 2)
                }
                .padding()
                .background(Color.white.opacity(0.6))
                .clipShape(RoundedRectangle(cornerRadius: 24))

                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.2), lineWidth: 12)

                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(Color.green, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut, value: progress)

                    VStack {
                        Text(timeString(secondsRemaining))
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundStyle(.green)

                        Text(isRunning ? "Let go gently" : "Ready")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(width: 190, height: 190)

                VStack(spacing: 8) {
                    Text("Set Duration: \(Int(selectedSeconds)) sec")
                        .font(.headline)

                    Slider(value: $selectedSeconds, in: 10...maxSeconds, step: 10)
                        .disabled(isRunning)
                        .onChange(of: selectedSeconds) { _, newValue in
                            if !isRunning {
                                secondsRemaining = Int(newValue)
                                sessionCompleted = false
                            }
                        }

                    Text("Tip: Breathe slowly and repeat the words with kindness toward yourself.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.top, 4)
                }
                .padding(.horizontal)

                HStack(spacing: 16) {
                    Button(isRunning ? "Pause" : "Start") {
                        if secondsRemaining == 0 {
                            secondsRemaining = Int(selectedSeconds)
                        }
                        sessionCompleted = false
                        isRunning.toggle()
                    }
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 28)
                    .background(isRunning ? Color.orange : Color.green)
                    .clipShape(Capsule())

                    Button("Reset") {
                        isRunning = false
                        secondsRemaining = Int(selectedSeconds)
                        sessionCompleted = false
                    }
                    .font(.headline)
                    .foregroundStyle(.green)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 28)
                    .background(Color.white)
                    .clipShape(Capsule())
                    .shadow(radius: 2)
                }

                if sessionCompleted {
                    VStack(spacing: 8) {
                        Text("Session Complete")
                            .font(.headline)
                            .foregroundStyle(.green)

                        Text("You made space for healing and peace.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .background(Color.white.opacity(0.7))
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                }

                Spacer()
            }
            .padding()
        }
        .onReceive(timer) { _ in
            guard isRunning else { return }

            if secondsRemaining > 0 {
                secondsRemaining -= 1
            } else {
                isRunning = false
                sessionCompleted = true
            }
        }
    }

    private func timeString(_ totalSeconds: Int) -> String {
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

#Preview {
    ForgivenessView()
}
