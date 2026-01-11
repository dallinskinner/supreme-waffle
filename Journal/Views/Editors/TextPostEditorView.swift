//
//  TextPostEditorView.swift
//  Journal
//
//  Created by Dallin Skinner on 1/10/26.
//

import SwiftUI
import SwiftData

struct TextPostEditorView: View {
    @ObservedObject var store: PostStore
    let onDismiss: () -> Void
    
    @State private var textContent = ""
    @State private var tags: [String] = []
    @State private var tagInput = ""
    @FocusState private var isTextEditorFocused: Bool
    @FocusState private var isTagInputFocused: Bool
    
    var body: some View {
        Form {
            Section {
                TextEditor(text: $textContent)
                    .frame(minHeight: 200)
                    .focused($isTextEditorFocused)
            } header: {
                Text("Content")
            } footer: {
                Text("Supports Markdown formatting")
                    .font(.caption)
            }
            
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        TextField("#tag", text: $tagInput)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .focused($isTagInputFocused)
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
        .navigationTitle("Text Post")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    savePost()
                }
                .disabled(textContent.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .onAppear {
            // Auto-focus text editor
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                isTextEditorFocused = true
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
        
        // Extract tags if user typed multiple
        let extractedTags = store.extractTags(from: trimmed)
        for tag in extractedTags {
            if !tags.contains(tag) {
                tags.append(tag)
            }
        }
        
        // Also add the input as a tag if it doesn't match the pattern
        if extractedTags.isEmpty {
            tags.append(trimmed)
        }
        
        tagInput = ""
    }
    
    private func savePost() {
        // Extract tags from text content as well
        let allTags = Set(store.extractTags(from: textContent) + tags)
        
        let post = Post(
            type: .text,
            tags: Array(allTags),
            textContent: textContent.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        
        store.savePost(post)
        onDismiss()
    }
}

#Preview {
    NavigationStack {
        TextPostEditorView(
            store: PostStore(modelContext: previewContainer().mainContext),
            onDismiss: {}
        )
    }
}
