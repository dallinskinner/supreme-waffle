//
//  PostType.swift
//  Journal
//
//  Created by Dallin Skinner on 1/10/26.
//

import Foundation

enum PostType: String, Codable, CaseIterable, Identifiable {
    case text
    case image
    case link
    case video
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .text: "Text"
        case .image: "Image"
        case .link: "Link"
        case .video: "Video"
        }
    }
    
    var systemImage: String {
        switch self {
        case .text: "text.alignleft"
        case .image: "photo"
        case .link: "link"
        case .video: "video"
        }
    }
}
