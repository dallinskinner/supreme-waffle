//
//  PostStore.swift
//  Journal
//
//  Created by Dallin Skinner on 1/10/26.
//

import Foundation
import SwiftData
import Combine

@MainActor
class PostStore: ObservableObject {
    @Published var posts: [Post] = []
    @Published var searchText: String = ""
    @Published var selectedFilter: FilterPeriod = .all
    @Published var selectedTags: Set<String> = []
    
    private var modelContext: ModelContext
    
    private func buildDescriptor() -> FetchDescriptor<Post> {
        var descriptor = FetchDescriptor<Post>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        
        // Filter by date if needed
        let dateRange = selectedFilter.dateRange
        if let start = dateRange.start, let end = dateRange.end {
            descriptor.predicate = #Predicate<Post> { post in
                post.createdAt >= start && post.createdAt < end
            }
        }
        
        return descriptor
    }
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        fetchPosts()
    }
    
    func fetchPosts() {
        do {
            var fetchedPosts = try modelContext.fetch(buildDescriptor())
            
            // Apply search filter
            if !searchText.isEmpty {
                let searchTerm = searchText.lowercased()
                fetchedPosts = fetchedPosts.filter { post in
                    post.textContent?.lowercased().contains(searchTerm) == true ||
                    post.caption?.lowercased().contains(searchTerm) == true ||
                    post.linkTitle?.lowercased().contains(searchTerm) == true ||
                    post.linkDescription?.lowercased().contains(searchTerm) == true ||
                    post.linkURL?.lowercased().contains(searchTerm) == true ||
                    post.tags.joined(separator: " ").lowercased().contains(searchTerm)
                }
            }
            
            // Apply tag filter
            if !selectedTags.isEmpty {
                fetchedPosts = fetchedPosts.filter { post in
                    !Set(post.tags).isDisjoint(with: selectedTags)
                }
            }
            
            posts = fetchedPosts
        } catch {
            print("Error fetching posts: \(error)")
            posts = []
        }
    }
    
    func savePost(_ post: Post) {
        modelContext.insert(post)
        do {
            try modelContext.save()
            fetchPosts()
        } catch {
            print("Error saving post: \(error)")
        }
    }
    
    func deletePost(_ post: Post) {
        modelContext.delete(post)
        do {
            try modelContext.save()
            fetchPosts()
        } catch {
            print("Error deleting post: \(error)")
        }
    }
    
    func updateSearchText(_ text: String) {
        searchText = text
        fetchPosts()
    }
    
    func updateFilter(_ filter: FilterPeriod) {
        selectedFilter = filter
        fetchPosts()
    }
    
    func toggleTag(_ tag: String) {
        if selectedTags.contains(tag) {
            selectedTags.remove(tag)
        } else {
            selectedTags.insert(tag)
        }
        fetchPosts()
    }
    
    func clearTagFilters() {
        selectedTags.removeAll()
        fetchPosts()
    }
    
    func extractTags(from text: String) -> [String] {
        let tagPattern = #"#(\w+)"#
        let regex = try? NSRegularExpression(pattern: tagPattern, options: [])
        let nsString = text as NSString
        let results = regex?.matches(in: text, options: [], range: NSRange(location: 0, length: nsString.length))
        
        return results?.compactMap { result in
            guard result.numberOfRanges > 1 else { return nil }
            let tagRange = result.range(at: 1)
            return nsString.substring(with: tagRange).lowercased()
        } ?? []
    }
    
    func getAllTags() -> [String] {
        let allTags = posts.flatMap { $0.tags }
        return Array(Set(allTags)).sorted()
    }
}

