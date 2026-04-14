//
//  StillnessExercisesView.swift
//  StillHeart
//
//  Created by Nar Rasaily on 3/26/26.
//  StillHeart
//

import SwiftUI
import Combine
import UserNotifications
import AVFoundation

struct StillnessExercise: Identifiable {
    let id = UUID()
    let title: String
    let instruction: String
}

struct StillnessExercisesView: View {
    @State private var selectedExerciseIndex = 0
    @State private var selectedDuration = 120
    @State private var secondsRemaining = 120
    @State private var isRunning = false
    //@State private var selectedExerciseIndex = 0

    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    let durationOptions = [120, 300, 600, 900] // 2, 5, 10, 15 min

    let exercises: [StillnessExercise] = [
        StillnessExercise(
            title: "1. Conscious Breathing",
            instruction: "Focus all your attention on your breath. Slowly inhale, then exhale. If your mind wanders, gently come back to the breath."
        ),
        StillnessExercise(
            title: "2. Watch the Thinker",
            instruction: "Notice each thought as it appears. Do not judge or follow it. Simply observe it and let it pass."
        ),
        StillnessExercise(
            title: "3. Inner Body Awareness",
            instruction: "Place attention inside your body. Feel the aliveness in your hands, chest, legs, and whole body."
        ),
        StillnessExercise(
            title: "4. Presence Pause",
            instruction: "Stop for a moment. Feel your breathing, your posture, and the stillness available right now."
        ),
        StillnessExercise(
            title: "5. Listening to Silence",
            instruction: "Listen to sounds around you, then notice the silence underneath and between the sounds."
        ),
        StillnessExercise(
            title: "6. Accept This Moment",
            instruction: "Ask yourself: Can I allow this moment to be exactly as it is? Breathe and soften."
        ),
        StillnessExercise(
            title: "7. Emotional Awareness",
            instruction: "Notice any emotional discomfort in the body. Do not create a story around it. Just feel it."
        ),
        StillnessExercise(
            title: "8. Nature Stillness",
            instruction: "Observe a tree, sky, flower, or light. Look quietly without naming or analyzing."
        ),
        StillnessExercise(
            title: "9. Mindful Walking",
            instruction: "Walk slowly and feel each step. Let your attention rest in movement and contact with the ground."
        ),
        StillnessExercise(
            title: "10. Space Awareness",
            instruction: "Notice the space around objects, around your body, and in the room. Rest in openness."
        ),
        StillnessExercise(
            title: "11. Present-Moment Sensing",
            instruction: "Become aware of what is here now: breathing, hearing, sitting, temperature, and light."
        ),
        StillnessExercise(
            title: "12. Let Go of Labels",
            instruction: "Look at something familiar without naming it. Experience it directly in silence."
        ),
        StillnessExercise(
            title: "13. Three Conscious Breaths",
            instruction: "Before speaking or reacting, take three slow, aware breaths and feel your body."
        ),
        StillnessExercise(
            title: "14. Gratitude for Being",
            instruction: "Sit quietly and feel gratitude for simple existence. No need to achieve anything right now."
        ),
        StillnessExercise(
            title: "15. Alert Stillness",
            instruction: "Sit upright and relaxed. Stay awake, present, and still without chasing thoughts."
        )
    ]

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
                    ForEach(0..<exercises.count, id: \.self) { index in
                        Text(exercises[index].title).tag(index)
                    }
                }
                .pickerStyle(.menu)

                Text(exercises[selectedExerciseIndex].title)
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)

                Text(exercises[selectedExerciseIndex].instruction)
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
                        if selectedExerciseIndex < exercises.count - 1 {
                            selectedExerciseIndex += 1
                        }
                    }
                    .disabled(selectedExerciseIndex == exercises.count - 1)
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
        content.body = "\(exercises[selectedExerciseIndex].title) has ended."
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
