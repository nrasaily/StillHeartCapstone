//
//  StillnessCustomListView.swift
//  StillHeart
//

import SwiftUI
import SwiftData

struct StillnessCustomListView: View {
    @Environment(\.modelContext) private var modelContext
    @AppStorage("user") private var userId: String = ""

    // Fetch all, filter by userId in-memory (fine for small datasets).
    // If you prefer, we can add a predicate once userId is injectable at init.
    @Query private var allCustom: [CustomStillnessExercise]

    @State private var showAddSheet = false
    @State private var itemToEdit: CustomStillnessExercise?

    private var userItemsSorted: [CustomStillnessExercise] {
        allCustom
            .filter { $0.userId == userId }
            .sorted(by: { $0.createdAt > $1.createdAt })
    }

    var body: some View {
        NavigationStack {
            List {
                if userItemsSorted.isEmpty {
                    Section {
                        Text("You haven’t added any custom exercises yet.\nTap the + button to create one.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 24)
                    }
                } else {
                    Section(header: Text("My Exercises")) {
                        ForEach(userItemsSorted) { item in
                            NavigationLink {
                                // Navigate to the detail timer preloaded with a "virtual" index.
                                // Since StillnessExercisesView currently uses built-in array,
                                // we’ll present the detail-like view inline for custom items:
                                CustomExerciseDetailView(custom: item)
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(item.title)
                                        .font(.headline)
                                    Text(item.instruction)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)
                                }
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    delete(item)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }

                                Button {
                                    itemToEdit = item
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                .tint(.blue)
                            }
                        }
                        .onDelete { offsets in
                            let items = userItemsSorted
                            for index in offsets {
                                delete(items[index])
                            }
                        }
                    }
                }
            }
            .navigationTitle("My Stillness")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                    .accessibilityLabel("Add Exercise")
                }
            }
            .sheet(isPresented: $showAddSheet) {
                StillnessExerciseEditorView()
            }
            .sheet(item: $itemToEdit) { item in
                StillnessExerciseEditorView(existing: item)
            }
        }
    }

    private func delete(_ item: CustomStillnessExercise) {
        modelContext.delete(item)
        do {
            try modelContext.save()
        } catch {
            print("Failed to delete custom exercise: \(error)")
        }
    }
}

// A minimal detail view for custom exercises to mimic the built-in detail.
// You can replace this with your StillnessExercisesView if you refactor it
// to read from a unified source (built-ins + custom). For now, this displays
// the custom title/instruction and reuses the same timer UI pattern if desired.
private struct CustomExerciseDetailView: View {
    let custom: CustomStillnessExercise

    @State private var selectedDuration = 120
    @State private var secondsRemaining = 120
    @State private var isRunning = false

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var progress: Double {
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
                Text(custom.title)
                    .font(.largeTitle.bold())
                    .multilineTextAlignment(.center)

                Text(custom.instruction)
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
                            if secondsRemaining <= 0 {
                                secondsRemaining = selectedDuration
                            }
                        }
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
                    }
                    .font(.headline)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 28)
                    .background(Color.white)
                    .clipShape(Capsule())
                    .shadow(radius: 2)
                }

                Spacer()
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
    StillnessCustomListView()
}
