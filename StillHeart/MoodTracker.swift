//
//  MoodTracker.swift
//  StillHeart
//

import SwiftUI
import SwiftData

struct MoodTracker: View {
    @Environment(\.modelContext) private var modelContext
    @AppStorage("user") private var userId: String = UUID().uuidString

    @State private var selectedRating: Int = 3
    @State private var note: String = ""
    @State private var showSavedToast: Bool = false

    @Query private var allEntries: [MoodEntry]

    private var userEntriesSorted: [MoodEntry] {
        allEntries
            .filter { $0.userId == userId }
            .sorted { $0.date > $1.date }
    }

    private var last7DaysAverage: Double? {
        let sevenDaysAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        let recent = userEntriesSorted.filter { $0.date >= sevenDaysAgo }

        guard !recent.isEmpty else { return nil }

        let sum = recent.reduce(0) { $0 + $1.rating }
        return Double(sum) / Double(recent.count)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color.blue.opacity(0.15), Color.purple.opacity(0.12)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 20) {
                    VStack(spacing: 8) {
                        Text("Mood Tracker")
                            .font(.largeTitle.bold())

                        Text("Check in with your emotions and reflect")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        if let avg = last7DaysAverage {
                            HStack(spacing: 10) {
                                Text("7-Day Avg:")
                                    .font(.headline)

                                Text(String(format: "%.1f", avg))
                                    .font(.headline.monospacedDigit())
                                    .foregroundStyle(.secondary)

                                Text(emoji(for: Int(round(avg))))
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(.thinMaterial)
                            .clipShape(Capsule())
                        } else {
                            Text("No entries in the last 7 days")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.top, 8)

                    VStack(spacing: 12) {
                        Text("How are you feeling today?")
                            .font(.headline)

                        HStack(spacing: 14) {
                            ForEach(1...5, id: \.self) { rating in
                                Button {
                                    selectedRating = rating
                                } label: {
                                    VStack(spacing: 6) {
                                        Text(emoji(for: rating))
                                            .font(.system(size: 34))

                                        Text("\(rating)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    .padding(10)
                                    .frame(maxWidth: .infinity)
                                    .background(
                                        RoundedRectangle(cornerRadius: 14)
                                            .fill(
                                                rating == selectedRating
                                                ? color(for: rating).opacity(0.25)
                                                : Color.white.opacity(0.7)
                                            )
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14)
                                            .stroke(
                                                rating == selectedRating ? color(for: rating) : Color.clear,
                                                lineWidth: 2
                                            )
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 20))

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Add a note (optional)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        TextField("What’s on your mind?", text: $note, axis: .vertical)
                            .textFieldStyle(.roundedBorder)
                            .lineLimit(3, reservesSpace: true)
                    }
                    .padding(.horizontal)

                    Button {
                        saveEntry()
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Save Mood")
                                .fontWeight(.semibold)
                        }
                        .padding(.vertical, 12)
                        .frame(maxWidth: .infinity)
                        .background(Color.accentColor)
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                    }
                    .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Recent Entries")
                            .font(.headline)

                        if userEntriesSorted.isEmpty {
                            Text("No entries yet. Save your first mood above.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        } else {
                            List {
                                ForEach(userEntriesSorted) { entry in
                                    HStack(alignment: .top, spacing: 12) {
                                        Text(emoji(for: entry.rating))
                                            .font(.title2)

                                        VStack(alignment: .leading, spacing: 4) {
                                            HStack {
                                                Text(formattedDate(entry.date))
                                                    .font(.subheadline)
                                                    .foregroundStyle(.secondary)

                                                Spacer()

                                                Text("\(entry.rating)")
                                                    .font(.subheadline.monospacedDigit())
                                                    .foregroundStyle(color(for: entry.rating))
                                            }

                                            if let note = entry.note, !note.isEmpty {
                                                Text(note)
                                                    .font(.body)
                                            }
                                        }
                                    }
                                    .listRowBackground(Color.white.opacity(0.6))
                                }
                                .onDelete(perform: deleteEntries)
                            }
                            .listStyle(.insetGrouped)
                            .scrollContentBackground(.hidden)
                            .frame(maxHeight: 320)
                        }
                    }
                    .padding(.horizontal)

                    Spacer()
                }
                .padding()
                .toast(isPresented: $showSavedToast) {
                    Label("Mood saved", systemImage: "checkmark.circle.fill")
                }
            }
            .navigationTitle("Mood")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func saveEntry() {
        guard !userId.isEmpty else {
            print("Warning: userId is empty")
            return
        }

        let entry = MoodEntry(
            userId: userId,
            rating: selectedRating,
            note: note.isEmpty ? nil : note
        )

        modelContext.insert(entry)

        do {
            try modelContext.save()
            note = ""
            showSavedToast = true
        } catch {
            print("Failed to save mood: \(error)")
        }
    }

    private func deleteEntries(at offsets: IndexSet) {
        let entries = userEntriesSorted

        for index in offsets {
            let entry = entries[index]
            modelContext.delete(entry)
        }

        do {
            try modelContext.save()
        } catch {
            print("Failed to delete mood: \(error)")
        }
    }

    private func formattedDate(_ date: Date) -> String {
        let df = DateFormatter()
        df.dateStyle = .medium
        df.timeStyle = .short
        return df.string(from: date)
    }

    private func emoji(for rating: Int) -> String {
        switch rating {
        case 1: return "😞"
        case 2: return "😕"
        case 3: return "😐"
        case 4: return "🙂"
        case 5: return "😄"
        default: return "😐"
        }
    }

    private func color(for rating: Int) -> Color {
        switch rating {
        case 1: return .red
        case 2: return .orange
        case 3: return .yellow
        case 4: return .green
        case 5: return .blue
        default: return .gray
        }
    }
}

private struct ToastModifier<ToastContent: View>: ViewModifier {
    @Binding var isPresented: Bool
    let toastContent: () -> ToastContent

    func body(content: Content) -> some View {
        ZStack {
            content

            if isPresented {
                VStack {
                    toastContent()
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                        .shadow(radius: 4)
                        .transition(.move(edge: .top).combined(with: .opacity))

                    Spacer()
                }
                .padding(.top, 16)
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                        withAnimation {
                            isPresented = false
                        }
                    }
                }
            }
        }
        .animation(.spring(duration: 0.3), value: isPresented)
    }
}

private extension View {
    func toast<ToastContent: View>(
        isPresented: Binding<Bool>,
        @ViewBuilder content: @escaping () -> ToastContent
    ) -> some View {
        modifier(
            ToastModifier(
                isPresented: isPresented,
                toastContent: content
            )
        )
    }
}

#Preview {
    MoodTracker()
        .modelContainer(for: MoodEntry.self, inMemory: true)
}
