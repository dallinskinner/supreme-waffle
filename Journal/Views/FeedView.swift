//
//  FeedView.swift
//  Journal
//
//  Created by Dallin Skinner on 1/10/26.
//

import SwiftUI
import SwiftData

struct FeedView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var store: PostStore
    @State private var showingCreatePost = false
    @State private var searchText = ""
    
    init(modelContext: ModelContext) {
        _store = StateObject(wrappedValue: PostStore(modelContext: modelContext))
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search bar
                SearchBar(text: $searchText)
                    .onChange(of: searchText) { oldValue, newValue in
                        store.updateSearchText(newValue)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                
                // Filter toolbar
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(FilterPeriod.allCases) { period in
                            FilterChip(
                                title: period.rawValue,
                                isSelected: store.selectedFilter == period
                            ) {
                                store.updateFilter(period)
                            }
                        }
                        
                        if !store.selectedTags.isEmpty {
                            ForEach(Array(store.selectedTags), id: \.self) { tag in
                                TagChip(tag: tag, isSelected: true) {
                                    store.toggleTag(tag)
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical, 8)
                
                // Posts list
                if store.posts.isEmpty {
                    ContentUnavailableView(
                        "No Posts",
                        systemImage: "doc.text",
                        description: Text(store.searchText.isEmpty && store.selectedFilter == .all ? "Create your first post to get started!" : "Try adjusting your filters or search.")
                    )
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(store.posts) { post in
                                NavigationLink(value: post) {
                                    PostRowView(post: post)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Journal")
            .navigationDestination(for: Post.self) { post in
                PostDetailView(post: post, store: store)
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingCreatePost = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCreatePost) {
                CreatePostView(store: store)
            }
            .onAppear {
                store.fetchPosts()
            }
        }
    }
}

struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("Search posts...", text: $text)
                .textFieldStyle(.plain)
            
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(12)
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.accentColor : Color(.systemGray5))
                .cornerRadius(20)
        }
    }
}

struct TagChip: View {
    let tag: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Text("#\(tag)")
                    .font(.subheadline)
                    .fontWeight(isSelected ? .semibold : .regular)
                if isSelected {
                    Image(systemName: "xmark.circle.fill")
                        .font(.caption)
                }
            }
            .foregroundColor(isSelected ? .white : .primary)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color.accentColor : Color(.systemGray5))
            .cornerRadius(20)
        }
    }
}

#Preview {
    FeedView(modelContext: previewContainer().mainContext)
}
