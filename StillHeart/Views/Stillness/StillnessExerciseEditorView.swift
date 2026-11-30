//
//  StillnessExerciseEditorView.swift
//  StillHeart
//

import SwiftUI
import SwiftData
import PhotosUI
import UniformTypeIdentifiers
import AVFoundation
import AVKit

struct StillnessExerciseEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @AppStorage("user") private var userId: String = ""

    var existing: CustomStillnessExercise?

    @State private var title: String
    @State private var instruction: String

    // Attachments in-memory (we’ll persist to URLs on save)
    @State private var imageURLs: [URL]
    @State private var videoURLs: [URL]
    @State private var audioURLs: [URL]
    @State private var youtubeLinkOrID: String

    // Pickers
    @State private var photoSelections: [PhotosPickerItem] = []
    @State private var showingAudioPicker = false

    init(existing: CustomStillnessExercise? = nil) {
        self.existing = existing
        _title = State(initialValue: existing?.title ?? "")
        _instruction = State(initialValue: existing?.instruction ?? "")
        _imageURLs = State(initialValue: existing?.imageURLs ?? [])
        _videoURLs = State(initialValue: existing?.videoURLs ?? [])
        _audioURLs = State(initialValue: existing?.audioURLs ?? [])
        _youtubeLinkOrID = State(initialValue: existing?.youtubeVideoID ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Title")) {
                    TextField("e.g., My Calm Breath", text: $title)
                        .textInputAutocapitalization(.sentences)
                }

                Section(header: Text("Instruction (Optional)")) {
                    TextEditor(text: $instruction)
                        .frame(minHeight: 140)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.secondary.opacity(0.2))
                        )
                }

                Section(header: Text("YouTube (Optional)")) {
                    TextField("Paste YouTube URL or ID", text: $youtubeLinkOrID)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                        .textContentType(.URL)
                    if let id = parsedYouTubeID(from: youtubeLinkOrID), !id.isEmpty {
                        Text("Parsed ID: \(id)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else if !youtubeLinkOrID.isEmpty {
                        Text("Could not parse a valid video ID")
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }

                Section(header: Text("Images & Videos (Optional)")) {
                    PhotosPicker(
                        selection: $photoSelections,
                        maxSelectionCount: 10,
                        matching: .any(of: [.images, .videos])
                    ) {
                        Label("Add from Photos", systemImage: "photo.on.rectangle.angled")
                    }
                    .onChange(of: photoSelections) { _, newItems in
                        Task { await importFromPhotos(items: newItems) }
                    }

                    // Thumbnails grid
                    if !(imageURLs.isEmpty && videoURLs.isEmpty) {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(imageURLs, id: \.self) { url in
                                    AttachmentThumb(url: url, type: .image) {
                                        removeImage(url)
                                    }
                                }
                                ForEach(videoURLs, id: \.self) { url in
                                    AttachmentThumb(url: url, type: .video) {
                                        removeVideo(url)
                                    }
                                }
                            }
                            .padding(.vertical, 6)
                        }
                    }
                }

                Section(header: Text("Audio (Optional)")) {
                    Button {
                        showingAudioPicker = true
                    } label: {
                        Label("Import Audio", systemImage: "waveform")
                    }

                    if !audioURLs.isEmpty {
                        ForEach(audioURLs, id: \.self) { url in
                            HStack {
                                Image(systemName: "waveform")
                                Text(url.lastPathComponent)
                                    .lineLimit(1)
                                Spacer()
                                Button(role: .destructive) {
                                    removeAudio(url)
                                } label: {
                                    Image(systemName: "trash")
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle(existing == nil ? "New Exercise" : "Edit Exercise")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        //.disabled(title.trimmed().isEmpty) // Title required only
                }
            }
            .fileImporter(isPresented: $showingAudioPicker,
                          allowedContentTypes: [.audio, .mp3, .wav, .movie],
                          allowsMultipleSelection: true) { result in
                switch result {
                case .success(let urls):
                    Task { await importAudioFiles(at: urls) }
                case .failure(let error):
                    print("Audio import failed: \(error)")
                }
            }
        }
    }

    // MARK: - Save

    private func save() {
        let trimmedTitle = title.trimmed()
        // Only title is required now
        guard !trimmedTitle.isEmpty else { return }

        // Instruction can be empty; store as-is
        let trimmedInstruction = instruction // keep user’s text, including empty

        // Parse/normalize YouTube ID (optional)
        let videoID = parsedYouTubeID(from: youtubeLinkOrID)

        if let existing = existing {
            existing.title = trimmedTitle
            existing.instruction = trimmedInstruction
            existing.imageURLs = imageURLs
            existing.videoURLs = videoURLs
            existing.audioURLs = audioURLs
            existing.youtubeVideoID = videoID
        } else {
            let item = CustomStillnessExercise(
                userId: userId,
                title: trimmedTitle,
                instruction: trimmedInstruction,
                imageURLs: imageURLs,
                videoURLs: videoURLs,
                audioURLs: audioURLs,
                youtubeVideoID: videoID
            )
            modelContext.insert(item)
        }

        do {
            try modelContext.save()
            print("Saved")
            dismiss()
        } catch {
            print("Failed to save custom exercise: \(error)")
        }
    }

    // MARK: - Import helpers

    private func importFromPhotos(items: [PhotosPickerItem]) async {
        for item in items {
            do {
                if let data = try await item.loadTransferable(type: Data.self) {
                    if let uniformType = item.supportedContentTypes.first {
                        if uniformType.conforms(to: .image),
                           let url = try? saveDataToDocuments(data, suggestedName: "image", ext: "jpg") {
                            imageURLs.append(url)
                        } else if uniformType.conforms(to: .movie),
                                  let url = try? saveDataToDocuments(data, suggestedName: "video", ext: "mov") {
                            videoURLs.append(url)
                        } else {
                            // Fallback: try image first
                            if let url = try? saveDataToDocuments(data, suggestedName: "media", ext: "bin") {
                                print("Imported unclassified media to: \(url)")
                            }
                        }
                    } else {
                        // No UTI; guess image
                        if let url = try? saveDataToDocuments(data, suggestedName: "image", ext: "jpg") {
                            imageURLs.append(url)
                        }
                    }
                }
            } catch {
                print("Photos import error: \(error)")
            }
        }
        photoSelections = []
    }

    private func importAudioFiles(at urls: [URL]) async {
        for sourceURL in urls {
            do {
                let ext = sourceURL.pathExtension
                let dest = try copyFileToDocuments(from: sourceURL, suggestedName: "audio", ext: ext.isEmpty ? "m4a" : ext)
                audioURLs.append(dest)
            } catch {
                print("Audio import error: \(error)")
            }
        }
    }

    // MARK: - Remove

    private func removeImage(_ url: URL) {
        imageURLs.removeAll { $0 == url }
        try? FileManager.default.removeItem(at: url)
    }

    private func removeVideo(_ url: URL) {
        videoURLs.removeAll { $0 == url }
        try? FileManager.default.removeItem(at: url)
    }

    private func removeAudio(_ url: URL) {
        audioURLs.removeAll { $0 == url }
        try? FileManager.default.removeItem(at: url)
    }

    // MARK: - File storage

    private func documentsDirectory() throws -> URL {
        guard let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            throw NSError(domain: "StillHeart", code: 1, userInfo: [NSLocalizedDescriptionKey: "Documents directory not found"])
        }
        return dir
    }

    private func saveDataToDocuments(_ data: Data, suggestedName: String, ext: String) throws -> URL {
        let dir = try documentsDirectory()
        let fileURL = dir.appendingPathComponent("\(suggestedName)-\(UUID().uuidString).\(ext)")
        try data.write(to: fileURL, options: .atomic)
        return fileURL
    }

    private func copyFileToDocuments(from src: URL, suggestedName: String, ext: String) throws -> URL {
        let dir = try documentsDirectory()
        let fileURL = dir.appendingPathComponent("\(suggestedName)-\(UUID().uuidString).\(ext)")
        try FileManager.default.copyItem(at: src, to: fileURL)
        return fileURL
    }

    // MARK: - YouTube parsing

    private func parsedYouTubeID(from text: String) -> String? {
        let trimmed = text.trimmed()
        guard !trimmed.isEmpty else { return nil }
        if trimmed.count == 11, trimmed.rangeOfCharacter(from: .whitespacesAndNewlines) == nil {
            return trimmed
        }
        if let url = URL(string: trimmed) {
            if let queryItems = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems,
               let v = queryItems.first(where: { $0.name == "v" })?.value,
               v.count == 11 {
                return v
            }
            let path = url.path
            let components = path.split(separator: "/").map(String.init)
            if url.host?.contains("youtu.be") == true, let id = components.first, id.count == 11 {
                return id
            }
            if url.host?.contains("youtube.com") == true, components.count >= 2, components[0] == "embed" {
                let id = components[1]
                if id.count == 11 { return id }
            }
        }
        return nil
    }
}

// MARK: - Small helpers

private extension String {
    func trimmed() -> String { trimmingCharacters(in: .whitespacesAndNewlines) }
}

private enum AttachmentType {
    case image, video
}

private struct AttachmentThumb: View {
    let url: URL
    let type: AttachmentType
    let onDelete: () -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Group {
                switch type {
                case .image:
                    if let uiImage = UIImage(contentsOfFile: url.path) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                    } else {
                        placeholder
                    }
                case .video:
                    ZStack {
                        Image(systemName: "video.fill")
                            .font(.largeTitle)
                            .foregroundStyle(.white)
                        Color.black.opacity(0.2)
                    }
                }
            }
            .frame(width: 96, height: 96)
            .background(Color.black.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.secondary.opacity(0.2))
            )

            Button(role: .destructive, action: onDelete) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title3)
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.white, .red)
                    .padding(6)
            }
        }
    }

    private var placeholder: some View {
        ZStack {
            Color.gray.opacity(0.2)
            Image(systemName: "photo")
                .font(.title)
                .foregroundStyle(.secondary)
        }
    }
}
#Preview {
    StillnessExerciseEditorView()
}
