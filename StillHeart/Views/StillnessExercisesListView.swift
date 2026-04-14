////
////  StillnessExercisesListView.swift
////  StillHeart
////
////  Created by Nar Rasaily on 3/28/26.
////
//import SwiftUI
//import Combine
//import UserNotifications
//import AVFoundation
//
//import Foundation
//
//struct StillnessExercise: Identifiable {
//    let id = UUID()
//    let title: String
//    let instruction: String
//}
//
//let stillnessExercises: [StillnessExercise] = [
//    StillnessExercise(
//        title: "1. Conscious Breathing",
//        instruction: "Focus all your attention on your breath. Slowly inhale, then exhale. If your mind wanders, gently come back to the breath."
//    ),
//    StillnessExercise(
//        title: "2. Watch the Thinker",
//        instruction: "Notice each thought as it appears. Do not judge or follow it. Simply observe it and let it pass."
//    ),
//    StillnessExercise(
//        title: "3. Inner Body Awareness",
//        instruction: "Place attention inside your body. Feel the aliveness in your hands, chest, legs, and whole body."
//    )
//]
//
//struct StillnessExercisesView: View {
//    @State private var selectedExerciseIndex = 0
//    @State private var selectedDuration = 120
//    @State private var secondsRemaining = 120
//    @State private var isRunning = false
//
//    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
//    let durationOptions = [120, 300, 600, 900] // 2, 5, 10, 15 min
//
//    var progress: Double {
//        guard selectedDuration > 0 else { return 0 }
//        return Double(secondsRemaining) / Double(selectedDuration)
//    }
//
//    var body: some View {
//        ZStack {
//            LinearGradient(
////                            colors: [Color.blue.opacity(0.15), Color.purple.opacity(0.12)],
//÷//            =?    startPoint: .topLeading,]'
//            '
//                endPoint: .bottomTrailing
//            )
//            .ignoresSafeArea()
//
//            VStack(spacing: 20) {
//                Text("Stillness Exercises")
//                    .font(.largeTitle.bold())
//
//                Picker("Exercise", selection: $selectedExerciseIndex) {
//                    ForEach(0..<stillnessExercises.count, id: \.self) { index in
//                        Text(stillnessExercises[index].title).tag(index)
//                    }
//                }
//                .pickerStyle(.menu)
//                .disabled(isRunning)
//
//                Text(stillnessExercises[selectedExerciseIndex].title)
//                    .font(.title2.bold())
//                    .multilineTextAlignment(.center)
//
//                Text(stillnessExercises[selectedExerciseIndex].instruction)
//                    .font(.body)
//                    .multilineTextAlignment(.center)
//                    .foregroundStyle(.secondary)
//                    .padding(.horizontal)
//
//                HStack(spacing: 16) {
//                    Button {
//                        if selectedExerciseIndex > 0 {
//                            selectedExerciseIndex -= 1
//                            resetTimerForNewExercise()
//                        }
//                    } label: {
//                        Label("Previous", systemImage: "chevron.left")
//                    }
//                    .disabled(selectedExerciseIndex == 0 || isRunning)
//
//                    Button {
//                        if selectedExerciseIndex < stillnessExercises.count - 1 {
//                            selectedExerciseIndex += 1
//                            resetTimerForNewExercise()
//                        }
//                    } label: {
//                        Label("Next", systemImage: "chevron.right")
//                    }
//                    .disabled(selectedExerciseIndex == stillnessExercises.count - 1 || isRunning)
//                }
//                .font(.headline)
//
//                ZStack {
//                    Circle()
//                        .stroke(Color.gray.opacity(0.2), lineWidth: 12)
//
//                    Circle()
//                        .trim(from: 0, to: progress)
//                        .stroke(
//                            Color.blue,
//                            style: StrokeStyle(lineWidth: 12, lineCap: .round)
//                        )
//                        .rotationEffect(.degrees(-90))
//                        .animation(.easeInOut, value: progress)
//
//                    Text(timeString(secondsRemaining))
//                        .font(.system(size: 32, weight: .bold, design: .rounded))
//                }
//                .frame(width: 180, height: 180)
//
//                VStack(spacing: 10) {
//                    Text("Choose Alarm Duration")
//                        .font(.headline)
//
//                    Picker("Duration", selection: $selectedDuration) {
//                        Text("2 min").tag(120)
//                        Text("5 min").tag(300)
//                        Text("10 min").tag(600)
//                        Text("15 min").tag(900)
//                    }
//                    .pickerStyle(.segmented)
//                    .disabled(isRunning)
//                    .onChange(of: selectedDuration) { _, newValue in
//                        if !isRunning {
//                            secondsRemaining = newValue
//                        }
//                    }
//                }
//                .padding(.horizontal)
//
//                HStack(spacing: 16) {
//                    Button(isRunning ? "Pause" : "Start") {
//                        if !isRunning {
//                            AudioServicesPlaySystemSound(1013)
//
//                            if secondsRemaining <= 0 {
//                                secondsRemaining = selectedDuration
//                            }
//                        }
//
//                        requestNotificationPermission()
//                        isRunning.toggle()
//                    }
//                    .font(.headline)
//                    .foregroundStyle(.white)
//                    .padding(.vertical, 12)
//                    .padding(.horizontal, 28)
//                    .background(isRunning ? Color.orange : Color.blue)
//                    .clipShape(Capsule())
//
//                    Button("Reset") {
//                        isRunning = false
//                        secondsRemaining = selectedDuration
//                        UNUserNotificationCenter.current()
//                            .removePendingNotificationRequests(withIdentifiers: ["stillness_alarm"])
//                    }
//                    .font(.headline)
//                    .padding(.vertical, 12)
//                    .padding(.horizontal, 28)
//                    .background(Color.white)
//                    .clipShape(Capsule())
//                    .shadow(radius: 2)
//                }
//
//                Spacer()
//            }
//            .padding()
//        }
//        .onAppear {
//            secondsRemaining = selectedDuration
//        }
//        .onReceive(timer) { _ in
//            guard isRunning else { return }
//
//            if secondsRemaining > 0 {
//                secondsRemaining -= 1
//            } else {
//                isRunning = false
//                scheduleAlarm()
//                AudioServicesPlaySystemSound(1013)
//            }
//        }
//    }
//
//    private func resetTimerForNewExercise() {
//        isRunning = false
//        secondsRemaining = selectedDuration
//        UNUserNotificationCenter.current()
//            .removePendingNotificationRequests(withIdentifiers: ["stillness_alarm"])
//    }
//
//    private func timeString(_ totalSeconds: Int) -> String {
//        let minutes = totalSeconds / 60
//        let seconds = totalSeconds % 60
//        return String(format: "%02d:%02d", minutes, seconds)
//    }
//
//    private func requestNotificationPermission() {
//        UNUserNotificationCenter.current()
//            .requestAuthorization(options: [.alert, .sound]) { _, _ in }
//    }
//
//    private func scheduleAlarm() {
//        let content = UNMutableNotificationContent()
//        content.title = "Stillness Complete"
//        content.body = "\(stillnessExercises[selectedExerciseIndex].title) has ended."
//        content.sound = .default
//
//        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
//        let request = UNNotificationRequest(
//            identifier: "stillness_alarm",
//            content: content,
//            trigger: trigger
//        )
//
//        UNUserNotificationCenter.current().add(request)
//    }
//}
//import Foundation
//
//struct StillnessExercise: Identifiable {
//    let id = UUID()
//    let title: String
//    let instruction: String
//}
//
//let stillnessExercises: [StillnessExercise] = [
//    StillnessExercise(
//        title: "1. Conscious Breathing",
//        instruction: "Focus all your attention on your breath. Slowly inhale, then exhale. If your mind wanders, gently come back to the breath."
//    ),
//    StillnessExercise(
//        title: "2. Watch the Thinker",
//        instruction: "Notice each thought as it appears. Do not judge or follow it. Simply observe it and let it pass."
//    ),
//    StillnessExercise(
//        title: "3. Inner Body Awareness",
//        instruction: "Place attention inside your body. Feel the aliveness in your hands, chest, legs, and whole body."
//    )
//]
//#Preview {
//    StillnessExercisesView()
//}
