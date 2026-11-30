//
//  StillnessExercisesView.swift
//  StillHeart
//
//  Created by Nar Rasaily on 3/26/26.
//

import SwiftUI
import Combine
import UserNotifications
import AVFoundation

struct StillnessExercisesView: View {
    @State private var selectedExerciseIndex: Int
    @State private var selectedDuration = 120
    @State private var secondsRemaining = 120
    @State private var isRunning = false

    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    let durationOptions = [120, 300, 600, 900] // 2, 5, 10, 15 min

    init(initialIndex: Int = 0) {
        // Clamp to valid range just in case
        let clamped = max(0, min(initialIndex, stillnessExercises.count - 1))
        _selectedExerciseIndex = State(initialValue: clamped)
    }

    var progress: Double {
        guard selectedDuration > 0 else { return 0 }
        return Double(secondsRemaining) / Double(selectedDuration)
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.blue.opacity(0.15), Color.purple.opacity(0.12)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {

                Text("Stillness Exercises")
                    .font(.largeTitle.bold())

                Picker("Exercise", selection: $selectedExerciseIndex) {
                    ForEach(0..<stillnessExercises.count, id: \.self) { index in
                        Text(stillnessExercises[index].title).tag(index)
                    }
                }
                .pickerStyle(.menu)

                Text(stillnessExercises[selectedExerciseIndex].title)
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)

                Text(stillnessExercises[selectedExerciseIndex].instruction)
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)

                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.2), lineWidth: 12)

                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(Color.blue, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut, value: progress)

                    Text(timeString(secondsRemaining))
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                }
                .frame(width: 180, height: 180)

                VStack(spacing: 10) {
                    Text("Choose Alarm Duration")
                        .font(.headline)

                    Picker("Duration", selection: $selectedDuration) {
                        Text("2 min").tag(120)
                        Text("5 min").tag(300)
                        Text("10 min").tag(600)
                        Text("15 min").tag(900)
                    }
                    .pickerStyle(.segmented)
                    .disabled(isRunning)
                    .onChange(of: selectedDuration) { _, newValue in
                        if !isRunning {
                            secondsRemaining = newValue
                        }
                    }
                }
                .padding(.horizontal)

                HStack(spacing: 16) {
                    Button(isRunning ? "Pause" : "Start") {
                        if !isRunning {
                            AudioServicesPlaySystemSound(1013)
                            if secondsRemaining <= 0 {
                                secondsRemaining = selectedDuration
                            }
                        }
                        requestNotificationPermission()
                        isRunning.toggle()
                    }
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 28)
                    .background(isRunning ? Color.orange : Color.blue)
                    .clipShape(Capsule())

                    Button("Reset") {
                        isRunning = false
                        secondsRemaining = selectedDuration
                        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["stillness_alarm"])
                    }
                    .font(.headline)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 28)
                    .background(Color.white)
                    .clipShape(Capsule())
                    .shadow(radius: 2)
                }

                Spacer()

                HStack(spacing: 20) {
                    Button("Previous"){
                        if selectedExerciseIndex > 0 {
                            selectedExerciseIndex -= 1
                        }
                    }
                    .disabled(selectedExerciseIndex == 0)
                    Spacer()
                    Button("Next") {
                        if selectedExerciseIndex < stillnessExercises.count - 1 {
                            selectedExerciseIndex += 1
                        }
                    }
                    .disabled(selectedExerciseIndex == stillnessExercises.count - 1)
                }
                .padding(.horizontal, 80)
            }
            .padding()
        }
        .onAppear {
            secondsRemaining = selectedDuration
        }
        .onReceive(timer) { _ in
            guard isRunning else { return }

            if secondsRemaining > 0 {
                secondsRemaining -= 1
            } else {
                isRunning = false
                scheduleAlarm()
                AudioServicesPlaySystemSound(1013)
            }
        }
    }

    private func timeString(_ totalSeconds: Int) -> String {
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    private func scheduleAlarm() {
        let content = UNMutableNotificationContent()
        content.title = "Stillness Complete"
        content.body = "\(stillnessExercises[selectedExerciseIndex].title) has ended."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "stillness_alarm",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }
}

#Preview {
    StillnessExercisesView()
}
