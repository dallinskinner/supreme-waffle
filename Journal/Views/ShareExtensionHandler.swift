//
//  ShareExtensionHandler.swift
//  Journal
//
//  Created by Dallin Skinner on 1/10/26.
//

import Foundation
import SwiftData

class ShareExtensionHandler {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    static var shared: ShareExtensionHandler?
    
    func setupNotificationObserver() {
        ShareExtensionHandler.shared = self
        
        let notificationCenter = CFNotificationCenterGetDarwinNotifyCenter()
        
        CFNotificationCenterAddObserver(
            notificationCenter,
            nil,
            { (center, observer, name, object, userInfo) in
                ShareExtensionHandler.shared?.processPendingPosts()
            },
            "com.dallinskinner.Journal.newSharedPost" as CFString,
            nil,
            .deliverImmediately
        )
    }
    
    func processPendingPosts() {
        guard let sharedContainer = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.dallinskinner.Journal") else {
            print("Unable to access shared container. Make sure App Groups capability is enabled with identifier: group.com.dallinskinner.Journal")
            return
        }
        
        Task { @MainActor in
            do {
                let files = try FileManager.default.contentsOfDirectory(at: sharedContainer, includingPropertiesForKeys: nil)
                let pendingPosts = files.filter { $0.lastPathComponent.hasPrefix("pending_post_") && $0.pathExtension == "json" }
                
                for postURL in pendingPosts {
                    guard let data = try? Data(contentsOf: postURL),
                          let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                        continue
                    }
                    
                    let typeString = json["type"] as? String ?? "image"
                    let tags = json["tags"] as? [String] ?? []
                    let caption = json["caption"] as? String
                    
                    if typeString == "image", let imageFileName = json["imageFileName"] as? String {
                        let imageURL = sharedContainer.appendingPathComponent(imageFileName)
                        if let imageData = try? Data(contentsOf: imageURL) {
                            let post = Post(
                                type: .image,
                                tags: tags,
                                imageData: imageData,
                                caption: caption
                            )
                            
                            modelContext.insert(post)
                            try? modelContext.save()
                            
                            // Clean up
                            try? FileManager.default.removeItem(at: postURL)
                            try? FileManager.default.removeItem(at: imageURL)
                        }
                    } else if typeString == "link", let urlString = json["url"] as? String {
                        // Fetch Open Graph metadata
                        do {
                            let metadata = try await OpenGraphService.shared.fetchMetadata(for: urlString)
                            
                            let post = Post(
                                type: .link,
                                tags: tags,
                                linkURL: metadata.url,
                                linkTitle: metadata.title,
                                linkDescription: metadata.description,
                                linkImageURL: metadata.imageURL
                            )
                            
                            modelContext.insert(post)
                            try? modelContext.save()
                        } catch {
                            // Create post without metadata
                            let post = Post(
                                type: .link,
                                tags: tags,
                                linkURL: urlString
                            )
                            
                            modelContext.insert(post)
                            try? modelContext.save()
                        }
                        
                        // Clean up
                        try? FileManager.default.removeItem(at: postURL)
                    }
                }
            } catch {
                print("Error processing pending posts: \(error)")
            }
        }
    }
}
