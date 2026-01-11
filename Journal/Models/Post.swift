//
//  Post.swift
//  Journal
//
//  Created by Dallin Skinner on 1/10/26.
//

import Foundation
import SwiftData

@Model
final class Post: Identifiable {
    var id: UUID
    var type: String // PostType rawValue
    var createdAt: Date
    var tags: [String]
    
    // Text post
    var textContent: String?
    
    // Image post
    var imageData: Data?
    var imageURL: String?
    var caption: String?
    
    // Link post
    var linkURL: String?
    var linkTitle: String?
    var linkDescription: String?
    var linkImageURL: String?
    
    // Video post
    var videoData: Data?
    var videoURL: String?
    var videoThumbnailData: Data?
    var videoIsEmbedded: Bool // true for YouTube/Vimeo, false for uploaded
    
    init(
        type: PostType,
        createdAt: Date = Date(),
        tags: [String] = [],
        textContent: String? = nil,
        imageData: Data? = nil,
        imageURL: String? = nil,
        caption: String? = nil,
        linkURL: String? = nil,
        linkTitle: String? = nil,
        linkDescription: String? = nil,
        linkImageURL: String? = nil,
        videoData: Data? = nil,
        videoURL: String? = nil,
        videoThumbnailData: Data? = nil,
        videoIsEmbedded: Bool = false
    ) {
        self.id = UUID()
        self.type = type.rawValue
        self.createdAt = createdAt
        self.tags = tags
        self.textContent = textContent
        self.imageData = imageData
        self.imageURL = imageURL
        self.caption = caption
        self.linkURL = linkURL
        self.linkTitle = linkTitle
        self.linkDescription = linkDescription
        self.linkImageURL = linkImageURL
        self.videoData = videoData
        self.videoURL = videoURL
        self.videoThumbnailData = videoThumbnailData
        self.videoIsEmbedded = videoIsEmbedded
    }
    
    var postType: PostType {
        PostType(rawValue: type) ?? .text
    }
    
    var displayDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: createdAt)
    }
}
