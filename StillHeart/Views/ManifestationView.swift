//
//  ManifestationView.swift
//  StillHeart
//
//  Created by Nar Rasaily on 4/11/26.
//


import SwiftUI
import Combine

struct ManifestationView: View {
    @State private var selectedSeconds: Double = 120
    @State private var secondsRemaining: Int = 120
    @State private var isRunning = false
    @State private var phraseIndex = 0
    @State private var sessionCompleted = false

    private let maxSeconds: Double = 300

    private let manifestationPhrases = [
        "Money flows to me easily and effortlessly.",
        "I am open to receiving unlimited abundance.",
        "I attract wealth, success, and financial freedom.",
        "I am worthy of financial prosperity.",

        "I am powerful, confident, and in control of my life.",
        "I believe in my strength and my ability to succeed.",
        "I create my own opportunities.",

        "My body is strong, healthy, and full of energy.",
        "I take care of my body and it supports me.",
        "I am becoming healthier every day.",

        "I am building a stable and secure future.",
        "I attract opportunities to create wealth and property.",
        "I am creating a life of comfort and stability.",

        "I trust myself and the path I am on.",
        "I am safe, protected, and secure.",
        "Everything is working out for my highest good.",

        "I choose happiness and joy in every moment.",
        "My life is filled with positivity and peace.",
        "I allow myself to feel joy and gratitude.",

        "I am worthy of love and deep connection.",
        "I give and receive love freely.",
        "Love flows into my life effortlessly.",

        "Everything I desire is coming into my life.",
        "I am aligned with abundance, success, peace, and purpose.",
        "My life is expanding in beautiful ways.",
        "I am creating the life of my dreams."
    ]

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var progress: Double {
        guard selectedSeconds > 0 else { return 0 }
        return Double(secondsRemaining) / selectedSeconds
    }

    var currentPhrase: String {
        manifestationPhrases[phraseIndex]
    }

    var body: some View {
        ZStack {
            AppTheme.background
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                Text("Manifestation")
                    .font(.largeTitle.bold())
                    .foregroundStyle(AppTheme.accent)

                Text("Manifestation Practice")
                    .font(.title2.bold())
                    .foregroundStyle(AppTheme.primaryText)

                Text("Focus your mind. Feel it. Believe it. Receive it.")
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(AppTheme.secondaryText)
                    .padding(.horizontal)

                VStack(spacing: 16) {
                    Text(currentPhrase)
                        .font(.title3.weight(.semibold))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(AppTheme.secondaryText)
                        .padding()

                    Button("Next Phrase") {
                        phraseIndex = (phraseIndex + 1) % manifestationPhrases.count
                    }
                    .font(.headline)
                    .foregroundStyle(AppTheme.accent)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(AppTheme.surface)
                    .clipShape(Capsule())
                    .shadow(radius: 2)
                }
                .padding()
                .background(AppTheme.surface)
                .clipShape(RoundedRectangle(cornerRadius: 24))

                ZStack {
                    Circle()
                        .stroke(AppTheme.surface, lineWidth: 12)

                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(AppTheme.accent, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut, value: progress)

                    VStack {
                        Text(timeString(secondsRemaining))
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.accent)

                        Text(isRunning ? "Manifest" : "Ready")
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)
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

                    Text("Repeat the phrase slowly and picture it becoming real in your life.")
                        .font(.footnote)
                        .foregroundStyle(AppTheme.secondaryText)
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
                    .foregroundStyle(AppTheme.background)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 28)
                    .background(AppTheme.accent)
                    .clipShape(Capsule())

                    Button("Reset") {
                        isRunning = false
                        secondsRemaining = Int(selectedSeconds)
                        sessionCompleted = false
                        phraseIndex = 0
                    }
                    .font(.headline)
                    .foregroundStyle(AppTheme.accent)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 28)
                    .background(AppTheme.surface)
                    .clipShape(Capsule())
                    .shadow(radius: 2)
                }

                if sessionCompleted {
                    VStack(spacing: 8) {
                        Text("Session Complete")
                            .font(.headline)
                            .foregroundStyle(AppTheme.accent)

                        Text("You made space for abundance, trust, healing, love, and joy.")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                    .padding()
                    .background(AppTheme.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                }

                }
                .padding(20)
            }
        }
        .tint(AppTheme.accent)
        .preferredColorScheme(.dark)
        .onDisappear {
            isRunning = false
        }
        .onReceive(timer) { _ in
            guard isRunning else { return }

            secondsRemaining = max(
                0,
                secondsRemaining - 1
            )

            if secondsRemaining == 0 {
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
    ManifestationView()
}
