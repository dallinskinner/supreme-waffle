//
//  CreatePostView.swift
//  Journal
//
//  Created by Dallin Skinner on 1/10/26.
//

import SwiftUI
import SwiftData

struct CreatePostView: View {
    @ObservedObject var store: PostStore
    @Environment(\.dismiss) private var dismiss
    @State private var selectedPostType: PostType? = nil
    
    var body: some View {
        NavigationStack {
            if let selectedType = selectedPostType {
                postEditorView(for: selectedType)
            } else {
                postTypeSelectionView
            }
        }
    }
    
    private var postTypeSelectionView: some View {
        VStack(spacing: 24) {
            Text("Create a Post")
                .font(.title)
                .fontWeight(.bold)
                .padding(.top)
            
            Text("Choose the type of post you want to create")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                ForEach(PostType.allCases) { postType in
                    PostTypeCard(postType: postType) {
                        selectedPostType = postType
                    }
                }
            }
            .padding()
            
            Spacer()
        }
        .padding()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") {
                    dismiss()
                }
            }
        }
    }
    
    @ViewBuilder
    private func postEditorView(for type: PostType) -> some View {
        switch type {
        case .text:
            TextPostEditorView(store: store, onDismiss: { dismiss() })
                .navigationBarTitleDisplayMode(.inline)
                .navigationBarBackButtonHidden(true)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button {
                            selectedPostType = nil
                        } label: {
                            Image(systemName: "chevron.left")
                        }
                    }
                }
        case .image:
            ImagePostEditorView(store: store, onDismiss: { dismiss() })
                .navigationBarTitleDisplayMode(.inline)
                .navigationBarBackButtonHidden(true)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button {
                            selectedPostType = nil
                        } label: {
                            Image(systemName: "chevron.left")
                        }
                    }
                }
        case .link:
            LinkPostEditorView(store: store, onDismiss: { dismiss() })
                .navigationBarTitleDisplayMode(.inline)
                .navigationBarBackButtonHidden(true)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button {
                            selectedPostType = nil
                        } label: {
                            Image(systemName: "chevron.left")
                        }
                    }
                }
        case .video:
            VideoPostEditorView(store: store, onDismiss: { dismiss() })
                .navigationBarTitleDisplayMode(.inline)
                .navigationBarBackButtonHidden(true)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button {
                            selectedPostType = nil
                        } label: {
                            Image(systemName: "chevron.left")
                        }
                    }
                }
        }
    }
}

struct PostTypeCard: View {
    let postType: PostType
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: postType.systemImage)
                    .font(.system(size: 40))
                    .foregroundColor(.accentColor)
                
                Text(postType.displayName)
                    .font(.headline)
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 120)
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    CreatePostView(store: PostStore(modelContext: previewContainer().mainContext))
}
