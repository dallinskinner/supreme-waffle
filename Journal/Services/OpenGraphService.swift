//
//  OpenGraphService.swift
//  Journal
//
//  Created by Dallin Skinner on 1/10/26.
//

import Foundation

struct OpenGraphMetadata {
    let title: String?
    let description: String?
    let imageURL: String?
    let url: String
}

actor OpenGraphService {
    static let shared = OpenGraphService()
    
    private init() {}
    
    func fetchMetadata(for urlString: String) async throws -> OpenGraphMetadata {
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 16_0 like Mac OS X)", forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = 10
        
        let (data, _) = try await URLSession.shared.data(for: request)
        
        guard let html = String(data: data, encoding: .utf8) else {
            throw URLError(.badServerResponse)
        }
        
        let title = extractMetaContent(from: html, property: "og:title") ?? extractMetaContent(from: html, property: "title")
        let description = extractMetaContent(from: html, property: "og:description") ?? extractMetaContent(from: html, property: "description")
        let imageURL = extractMetaContent(from: html, property: "og:image")
        let urlString = extractMetaContent(from: html, property: "og:url") ?? urlString
        
        return OpenGraphMetadata(
            title: title,
            description: description,
            imageURL: imageURL,
            url: urlString
        )
    }
    
    private func extractMetaContent(from html: String, property: String) -> String? {
        // Handle title tag separately
        if property == "title" {
            let titlePattern = #"<title[^>]*>([^<]+)</title>"#
            if let regex = try? NSRegularExpression(pattern: titlePattern, options: [.caseInsensitive]),
               let match = regex.firstMatch(in: html, options: [], range: NSRange(location: 0, length: html.utf16.count)),
               match.numberOfRanges > 1 {
                let range = match.range(at: 1)
                if let swiftRange = Range(range, in: html) {
                    return String(html[swiftRange]).trimmingCharacters(in: .whitespacesAndNewlines)
                }
            }
            return nil
        }
        
        // Handle meta tags
        let escapedProperty = NSRegularExpression.escapedPattern(for: property)
        let patterns = [
            #"<meta\s+property=["']\#(escapedProperty)["']\s+content=["']([^"']+)["']"#,
            #"<meta\s+content=["']([^"']+)["']\s+property=["']\#(escapedProperty)["']"#,
            #"<meta\s+name=["']\#(escapedProperty)["']\s+content=["']([^"']+)["']"#,
            #"<meta\s+content=["']([^"']+)["']\s+name=["']\#(escapedProperty)["']"#
        ]
        
        for pattern in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]),
               let match = regex.firstMatch(in: html, options: [], range: NSRange(location: 0, length: html.utf16.count)),
               match.numberOfRanges > 1 {
                let range = match.range(at: 1)
                if let swiftRange = Range(range, in: html) {
                    return String(html[swiftRange]).trimmingCharacters(in: .whitespacesAndNewlines)
                }
            }
        }
        
        return nil
    }
}
