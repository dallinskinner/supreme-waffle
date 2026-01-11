//
//  LinkPostEditorView.swift
//  Journal
//
//  Created by Dallin Skinner on 1/10/26.
//

import SwiftUI
import SwiftData

struct LinkPostEditorView: View {
    @ObservedObject var store: PostStore
    let onDismiss: () -> Void
    
    @State private var urlString = ""
    @State private var metadata: OpenGraphMetadata? = nil
    @State private var isLoading = false
    @State private var errorMessage: String? = nil
    @State private var tags: [String] = []
    @State private var tagInput = ""
    
    var body: some View {
        Form {
            Section {
                TextField("https://example.com", text: $urlString)
                    .keyboardType(.URL)
                    .autocapitalization(.none)
                    .autocorrectionDisabled()
                    .onSubmit {
                        fetchMetadata()
                    }
                
                Button("Fetch Link Preview") {
                    fetchMetadata()
                }
                .disabled(urlString.isEmpty || isLoading)
                
                if isLoading {
                    HStack {
                        ProgressView()
                        Text("Loading...")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                if let error = errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                }
            } header: {
                Text("URL")
            }
            
            if let metadata = metadata {
                Section {
                    VStack(alignment: .leading, spacing: 12) {
                        if let imageURL = metadata.imageURL,
                           let url = URL(string: imageURL) {
                            AsyncImage(url: url) { image in
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            } placeholder: {
                                Color.gray.opacity(0.3)
                            }
                            .frame(height: 200)
                            .cornerRadius(8)
                            .clipped()
                        }
                        
                        if let title = metadata.title {
                            Text(title)
                                .font(.headline)
                        }
                        
                        if let description = metadata.description {
                            Text(description)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        Text(metadata.url)
                            .font(.caption)
                            .foregroundColor(.accentColor)
                            .lineLimit(1)
                    }
                    .padding(.vertical, 8)
                } header: {
                    Text("Preview")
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
        .navigationTitle("Link Post")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    savePost()
                }
                .disabled(metadata == nil || urlString.isEmpty)
            }
        }
    }
    
    private func fetchMetadata() {
        guard !urlString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }
        
        var urlToFetch = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Add https:// if no scheme
        if !urlToFetch.hasPrefix("http://") && !urlToFetch.hasPrefix("https://") {
            urlToFetch = "https://\(urlToFetch)"
        }
        
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let fetchedMetadata = try await OpenGraphService.shared.fetchMetadata(for: urlToFetch)
                await MainActor.run {
                    self.metadata = fetchedMetadata
                    self.urlString = urlToFetch
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Failed to fetch link preview: \(error.localizedDescription)"
                    self.isLoading = false
                }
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
        guard let metadata = metadata else { return }
        
        let post = Post(
            type: .link,
            tags: tags,
            linkURL: metadata.url,
            linkTitle: metadata.title,
            linkDescription: metadata.description,
            linkImageURL: metadata.imageURL
        )
        
        store.savePost(post)
        onDismiss()
    }
}

#Preview {
    NavigationStack {
        LinkPostEditorView(
            store: PostStore(modelContext: previewContainer().mainContext),
            onDismiss: {}
        )
    }
}
