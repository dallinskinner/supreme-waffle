//
//  ImagePostEditorView.swift
//  Journal
//
//  Created by Dallin Skinner on 1/10/26.
//

import SwiftUI
import Combine
import SwiftData
import PhotosUI

struct ImagePostEditorView: View {
    @ObservedObject var store: PostStore
    let onDismiss: () -> Void
    
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var selectedImage: UIImage? = nil
    @State private var caption = ""
    @State private var tags: [String] = []
    @State private var tagInput = ""
    
    var body: some View {
        Form {
            Section {
                if let image = selectedImage {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxHeight: 300)
                        .cornerRadius(8)
                        .padding(.vertical, 8)
                } else {
                    PhotosPicker(selection: $selectedItem, matching: .images) {
                        VStack(spacing: 16) {
                            Image(systemName: "photo.badge.plus")
                                .font(.system(size: 50))
                                .foregroundColor(.accentColor)
                            
                            Text("Select Image")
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
                Text("Image")
            }
            
            Section {
                TextField("Add a caption...", text: $caption, axis: .vertical)
                    .lineLimit(3...6)
            } header: {
                Text("Caption")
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
        .navigationTitle("Image Post")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    savePost()
                }
                .disabled(selectedImage == nil)
            }
        }
        .onChange(of: selectedItem) { oldValue, newValue in
            Task {
                if let data = try? await newValue?.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    selectedImage = image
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
        guard let image = selectedImage,
              let imageData = image.jpegData(compressionQuality: 0.8) else {
            return
        }
        
        // Extract tags from caption as well
        let allTags = Set(store.extractTags(from: caption) + tags)
        
        let post = Post(
            type: .image,
            tags: Array(allTags),
            imageData: imageData,
            caption: caption.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        
        store.savePost(post)
        onDismiss()
    }
}

#Preview {
    NavigationStack {
        ImagePostEditorView(
            store: PostStore(modelContext: previewContainer().mainContext),
            onDismiss: {}
        )
    }
}
