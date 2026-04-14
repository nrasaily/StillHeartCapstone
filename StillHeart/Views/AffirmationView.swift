//
//  AffirmationView.swift
//  StillHeart
//

import SwiftUI
import Combine

struct AffirmationView: View {
    @State private var selectedSeconds: Double = 90
    @State private var secondsRemaining: Int = 90
    @State private var isRunning = false
    @State private var affirmationIndex = 0
    @State private var sessionCompleted = false

    private let maxSeconds: Double = 300

    private let affirmations = [
        "I am calm. I am grounded. I am worthy of peace. With each breath, I welcome stillness into my heart.",
        "I release stress and invite peace into my body and mind.",
        "I am strong, safe, and capable of handling this moment.",
        "My heart is steady. My mind is clear. My spirit is at ease.",
        "Each breath I take fills me with calm and confidence."
    ]

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var progress: Double {
        guard selectedSeconds > 0 else { return 0 }
        return Double(secondsRemaining) / selectedSeconds
    }

    var currentAffirmation: String {
        affirmations[affirmationIndex]
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.pink.opacity(0.15), Color.purple.opacity(0.15)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                Text("Affirmation")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.purple)

                Text("Positive Affirmation Session")
                    .font(.title2.bold())

                VStack(spacing: 16) {
                    Text(currentAffirmation)
                        .font(.body)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                        .padding()

                    Button("New Affirmation") {
                        affirmationIndex = (affirmationIndex + 1) % affirmations.count
                    }
                    .font(.headline)
                    .foregroundStyle(.purple)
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
                        .stroke(Color.purple, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut, value: progress)

                    VStack {
                        Text(timeString(secondsRemaining))
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundStyle(.purple)

                        Text(isRunning ? "Stay present" : "Ready")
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

                    Text("Tip: Breathe in slowly and repeat the affirmation silently.")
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
                    .background(isRunning ? Color.orange : Color.purple)
                    .clipShape(Capsule())

                    Button("Reset") {
                        isRunning = false
                        secondsRemaining = Int(selectedSeconds)
                        sessionCompleted = false
                    }
                    .font(.headline)
                    .foregroundStyle(.purple)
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

                        Text("You took a moment for your peace today.")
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
    AffirmationView()
}
