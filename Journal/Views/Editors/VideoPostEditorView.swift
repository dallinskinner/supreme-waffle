//
//  VideoPostEditorView.swift
//  Journal
//
//  Created by Dallin Skinner on 1/10/26.
//

import SwiftUI
import SwiftData
import PhotosUI
import AVKit

struct VideoPostEditorView: View {
    @ObservedObject var store: PostStore
    let onDismiss: () -> Void
    
    @State private var urlString = ""
    @State private var isLinkMode = true
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var videoURL: URL? = nil
    @State private var videoThumbnail: UIImage? = nil
    @State private var tags: [String] = []
    @State private var tagInput = ""
    @State private var errorMessage: String? = nil
    
    var body: some View {
        Form {
            Section {
                Picker("Source", selection: $isLinkMode) {
                    Text("YouTube/Vimeo Link").tag(true)
                    Text("Upload Video").tag(false)
                }
                .pickerStyle(.segmented)
            } header: {
                Text("Video Source")
            }
            
            if isLinkMode {
                Section {
                    TextField("https://youtube.com/watch?v=...", text: $urlString)
                        .keyboardType(.URL)
                        .autocapitalization(.none)
                        .autocorrectionDisabled()
                    
                    if let videoInfo = VideoURLService.extractVideoID(from: urlString) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("\(videoInfo.platform.capitalized) video detected")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    } else if !urlString.isEmpty {
                        Text("Enter a valid YouTube or Vimeo URL")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                    
                    if let error = errorMessage {
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                } header: {
                    Text("Video URL")
                }
            } else {
                Section {
                    if let videoURL = videoURL {
                        if let thumbnail = videoThumbnail {
                            Image(uiImage: thumbnail)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(height: 200)
                                .cornerRadius(8)
                                .clipped()
                        }
                        
                        Text(videoURL.lastPathComponent)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                        
                        Button("Remove Video") {
                            self.videoURL = nil
                            self.videoThumbnail = nil
                            self.selectedItem = nil
                        }
                        .foregroundColor(.red)
                    } else {
                        PhotosPicker(
                            selection: $selectedItem,
                            matching: .videos,
                            photoLibrary: .shared()
                        ) {
                            VStack(spacing: 16) {
                                Image(systemName: "video.badge.plus")
                                    .font(.system(size: 50))
                                    .foregroundColor(.accentColor)
                                
                                Text("Select Video")
                                    .font(.headline)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 200)
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                        }
                        .padding(.vertical, 8)
                    }
                } header: {
                    Text("Video")
                }
            }
            
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        TextField("#tag", text: $tagInput)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .onSubmit {
                                addTag()
                            }
                        
                        Button("Add") {
                            addTag()
                        }
                        .disabled(tagInput.isEmpty)
                    }
                    
                    if !tags.isEmpty {
                        FlowLayout(spacing: 8) {
                            ForEach(tags, id: \.self) { tag in
                                HStack(spacing: 4) {
                                    Text("#\(tag)")
                                        .font(.subheadline)
                                    Button {
                                        tags.removeAll { $0 == tag }
                                    } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.caption)
                                    }
                                }
                                .foregroundColor(.accentColor)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.accentColor.opacity(0.1))
                                .cornerRadius(8)
                            }
                        }
                    }
                }
            } header: {
                Text("Tags")
            }
        }
        .navigationTitle("Video Post")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    savePost()
                }
                .disabled(!canSave)
            }
        }
        .onChange(of: selectedItem) { oldValue, newValue in
            Task {
                if let item = newValue {
                    do {
                        if let url = try? await item.loadTransferable(type: Movie.self) {
                            await MainActor.run {
                                self.videoURL = url.url
                                generateThumbnail(for: url.url)
                            }
                        }
                    }
                }
            }
        }
    }
    
    private var canSave: Bool {
        if isLinkMode {
            return VideoURLService.extractVideoID(from: urlString) != nil
        } else {
            return videoURL != nil
        }
    }
    
    private func generateThumbnail(for url: URL) {
        let asset = AVAsset(url: url)
        let imageGenerator = AVAssetImageGenerator(asset: asset)
        imageGenerator.appliesPreferredTrackTransform = true
        
        Task {
            do {
                let cgImage = try await imageGenerator.image(at: .zero).image
                await MainActor.run {
                    self.videoThumbnail = UIImage(cgImage: cgImage)
                }
            } catch {
                print("Error generating thumbnail: \(error)")
            }
        }
    }
    
    private func addTag() {
        let trimmed = tagInput.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !trimmed.isEmpty,
              !tags.contains(trimmed) else {
            tagInput = ""
            return
        }
        
        let extractedTags = store.extractTags(from: trimmed)
        for tag in extractedTags {
            if !tags.contains(tag) {
                tags.append(tag)
            }
        }
        
        if extractedTags.isEmpty {
            tags.append(trimmed)
        }
        
        tagInput = ""
    }
    
    private func savePost() {
        if isLinkMode {
            guard let (platform, videoID) = VideoURLService.extractVideoID(from: urlString) else {
                return
            }
            
            let embedURL = VideoURLService.getEmbedURL(for: urlString) ?? urlString
            
            let post = Post(
                type: .video,
                tags: tags,
                videoURL: embedURL,
                videoIsEmbedded: true
            )
            
            store.savePost(post)
        } else {
            guard let videoURL = videoURL,
                  let videoData = try? Data(contentsOf: videoURL),
                  let thumbnailData = videoThumbnail?.jpegData(compressionQuality: 0.8) else {
                return
            }
            
            let post = Post(
                type: .video,
                tags: tags,
                videoData: videoData,
                videoThumbnailData: thumbnailData,
                videoIsEmbedded: false
            )
            
            store.savePost(post)
        }
        
        onDismiss()
    }
}

struct Movie: Transferable {
    let url: URL
    
    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(contentType: .movie) { movie in
            SentTransferredFile(movie.url)
        } importing: { received in
            let copy = URL.documentsDirectory.appending(path: "\(UUID().uuidString).mov")
            if FileManager.default.fileExists(atPath: copy.path()) {
                try? FileManager.default.removeItem(at: copy)
            }
            try FileManager.default.copyItem(at: received.file, to: copy)
            return Self.init(url: copy)
        }
    }
}

#Preview {
    NavigationStack {
        VideoPostEditorView(
            store: PostStore(modelContext: previewContainer().mainContext),
            onDismiss: {}
        )
    }
}
