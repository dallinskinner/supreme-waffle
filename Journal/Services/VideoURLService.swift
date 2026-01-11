//
//  VideoURLService.swift
//  Journal
//
//  Created by Dallin Skinner on 1/10/26.
//

import Foundation

struct VideoURLService {
    static func extractVideoID(from urlString: String) -> (platform: String, videoID: String)? {
        guard let url = URL(string: urlString) else { return nil }
        
        // YouTube patterns
        if url.host?.contains("youtube.com") == true || url.host?.contains("youtu.be") == true {
            if let videoID = extractYouTubeID(from: url) {
                return ("youtube", videoID)
            }
        }
        
        // Vimeo patterns
        if url.host?.contains("vimeo.com") == true {
            if let videoID = extractVimeoID(from: url) {
                return ("vimeo", videoID)
            }
        }
        
        return nil
    }
    
    static func isVideoURL(_ urlString: String) -> Bool {
        return extractVideoID(from: urlString) != nil
    }
    
    static func getEmbedURL(for urlString: String) -> String? {
        guard let (platform, videoID) = extractVideoID(from: urlString) else {
            return nil
        }
        
        switch platform {
        case "youtube":
            return "https://www.youtube.com/embed/\(videoID)"
        case "vimeo":
            return "https://player.vimeo.com/video/\(videoID)"
        default:
            return nil
        }
    }
    
    private static func extractYouTubeID(from url: URL) -> String? {
        // youtube.com/watch?v=VIDEO_ID
        if let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
           let queryItems = components.queryItems,
           let videoID = queryItems.first(where: { $0.name == "v" })?.value {
            return videoID
        }
        
        // youtu.be/VIDEO_ID
        if url.host == "youtu.be" {
            return url.pathComponents.last
        }
        
        // youtube.com/embed/VIDEO_ID
        if url.pathComponents.contains("embed") {
            return url.pathComponents.last
        }
        
        return nil
    }
    
    private static func extractVimeoID(from url: URL) -> String? {
        // vimeo.com/VIDEO_ID
        let pathComponents = url.pathComponents.filter { $0 != "/" }
        return pathComponents.first
    }
}
