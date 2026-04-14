//
//  MettaView.swift
//  StillHeart
//
//  Created by Nar Rasaily on 4/11/26.
//



import SwiftUI
import Combine

struct MettaView: View {
    @State private var selectedSeconds: Double = 120
    @State private var secondsRemaining: Int = 120
    @State private var isRunning = false
    @State private var phraseIndex = 0
    @State private var sessionCompleted = false

    private let maxSeconds: Double = 300

    private let mettaPhrases = [
        "May I be happy",
        "May I be healthy",
        "May I be safe",
        "May I live with ease",
        "May I be free from suffering",

        "May you be happy",
        "May you be healthy",
        "May you be safe",
        "May you live with ease",
        "May you be free from suffering",

        "May you be peaceful",
        "May your life be filled with ease",

        "May you find peace",
        "May you be free from anger",
        "May you be healed",

        "May all beings be happy",
        "May all beings be healthy",
        "May all beings be safe",
        "May all beings live with ease",
        "May all beings be free from suffering"
    ]

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var progress: Double {
        guard selectedSeconds > 0 else { return 0 }
        return Double(secondsRemaining) / selectedSeconds
    }

    var currentPhrase: String {
        mettaPhrases[phraseIndex]
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.pink.opacity(0.18), Color.orange.opacity(0.18)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                Text("Metta")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.pink)

                Text("Loving-Kindness Practice")
                    .font(.title2.bold())
                    .foregroundStyle(.primary)

                Text("Send kindness to yourself, to others, and to the world.")
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)

                VStack(spacing: 16) {
                    Text(currentPhrase)
                        .font(.title3.weight(.semibold))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                        .padding()

                    Button("Next Phrase") {
                        phraseIndex = (phraseIndex + 1) % mettaPhrases.count
                    }
                    .font(.headline)
                    .foregroundStyle(.pink)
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
                        .stroke(Color.pink, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut, value: progress)

                    VStack {
                        Text(timeString(secondsRemaining))
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundStyle(.pink)

                        Text(isRunning ? "Send kindness" : "Ready")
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

                    Text("Repeat each phrase gently and breathe with compassion.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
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
                    .background(isRunning ? Color.orange : Color.pink)
                    .clipShape(Capsule())

                    Button("Reset") {
                        isRunning = false
                        secondsRemaining = Int(selectedSeconds)
                        sessionCompleted = false
                        phraseIndex = 0
                    }
                    .font(.headline)
                    .foregroundStyle(.pink)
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
                            .foregroundStyle(.pink)

                        Text("You shared kindness with yourself and others.")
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
    MettaView()
}
