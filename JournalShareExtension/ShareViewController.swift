//
//  ShareViewController.swift
//  JournalShareExtension
//
//  Created by Dallin Skinner on 1/10/26.
//

import UIKit
import SwiftUI
import UniformTypeIdentifiers

class ShareViewController: UIViewController {
    var extensionContext: NSExtensionContext?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Get extension context from parent
        extensionContext = self.extensionContext
        
        // Create SwiftUI view
        let contentView = ShareView(extensionContext: extensionContext)
        let hostingController = UIHostingController(rootView: contentView)
        
        addChild(hostingController)
        view.addSubview(hostingController.view)
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            hostingController.view.topAnchor.constraint(equalTo: view.topAnchor),
            hostingController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hostingController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            hostingController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        hostingController.didMove(toParent: self)
    }
}

struct ShareView: View {
    let extensionContext: NSExtensionContext?
    @State private var sharedItems: [SharedItem] = []
    @State private var isLoading = true
    @State private var errorMessage: String? = nil
    @State private var caption = ""
    @State private var tags: [String] = []
    @State private var tagInput = ""
    
    var body: some View {
        NavigationStack {
            if isLoading {
                ProgressView("Loading...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = errorMessage {
                VStack(spacing: 16) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.largeTitle)
                        .foregroundColor(.orange)
                    Text(error)
                        .multilineTextAlignment(.center)
                        .padding()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Form {
                    Section {
                        ForEach(sharedItems) { item in
                            switch item.type {
                            case .image:
                                if let image = item.image {
                                    Image(uiImage: image)
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                        .frame(maxHeight: 300)
                                        .cornerRadius(8)
                                }
                            case .url:
                                if let url = item.url {
                                    Link(destination: url) {
                                        HStack {
                                            Text(url.absoluteString)
                                                .lineLimit(1)
                                            Spacer()
                                            Image(systemName: "arrow.up.right.square")
                                        }
                                    }
                                }
                            case .text:
                                if let text = item.text {
                                    Text(text)
                                        .font(.body)
                                }
                            }
                        }
                    } header: {
                        Text("Shared Content")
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
                .navigationTitle("Save to Journal")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            extensionContext?.completeRequest(returningItems: nil, completionHandler: nil)
                        }
                    }
                    
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            saveToJournal()
                        }
                        .disabled(sharedItems.isEmpty)
                    }
                }
            }
        }
        .onAppear {
            loadSharedItems()
        }
    }
    
    private func loadSharedItems() {
        guard let extensionContext = extensionContext,
              let inputItems = extensionContext.inputItems as? [NSExtensionItem] else {
            errorMessage = "No items to share"
            isLoading = false
            return
        }
        
        Task {
            var items: [SharedItem] = []
            
            for item in inputItems {
                // Handle images
                if let attachments = item.attachments {
                    for attachment in attachments {
                        if attachment.hasItemConformingToTypeIdentifier(UTType.image.identifier) {
                            if let data = try? await attachment.loadItem(forTypeIdentifier: UTType.image.identifier, options: nil) as? Data,
                               let image = UIImage(data: data) {
                                items.append(SharedItem(type: .image, image: image))
                            } else if let image = try? await attachment.loadItem(forTypeIdentifier: UTType.image.identifier, options: nil) as? UIImage {
                                items.append(SharedItem(type: .image, image: image))
                            }
                        } else if attachment.hasItemConformingToTypeIdentifier(UTType.url.identifier) {
                            if let url = try? await attachment.loadItem(forTypeIdentifier: UTType.url.identifier, options: nil) as? URL {
                                items.append(SharedItem(type: .url, url: url))
                            }
                        } else if attachment.hasItemConformingToTypeIdentifier(UTType.plainText.identifier) {
                            if let text = try? await attachment.loadItem(forTypeIdentifier: UTType.plainText.identifier, options: nil) as? String {
                                items.append(SharedItem(type: .text, text: text))
                            }
                        }
                    }
                }
                
                // Also check for text content
                if let textContent = item.attributedContentText?.string, !textContent.isEmpty {
                    items.append(SharedItem(type: .text, text: textContent))
                }
            }
            
            await MainActor.run {
                self.sharedItems = items
                self.isLoading = false
                
                if items.isEmpty {
                    self.errorMessage = "No supported content found. Please share an image, URL, or text."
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
        
        // Extract tags from input
        let tagPattern = #"#(\w+)"#
        let regex = try? NSRegularExpression(pattern: tagPattern, options: [])
        let nsString = trimmed as NSString
        let results = regex?.matches(in: trimmed, options: [], range: NSRange(location: 0, length: nsString.length))
        
        if let results = results, !results.isEmpty {
            for result in results {
                if result.numberOfRanges > 1 {
                    let tagRange = result.range(at: 1)
                    let tag = nsString.substring(with: tagRange).lowercased()
                    if !tags.contains(tag) {
                        tags.append(tag)
                    }
                }
            }
        } else {
            tags.append(trimmed)
        }
        
        tagInput = ""
    }
    
    private func saveToJournal() {
        // Get shared app container
        guard let sharedContainer = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.dallinskinner.Journal") else {
            errorMessage = "Unable to access shared container"
            return
        }
        
        // Extract tags from caption as well
        let tagPattern = #"#(\w+)"#
        let regex = try? NSRegularExpression(pattern: tagPattern, options: [])
        let captionTags = regex?.matches(in: caption, options: [], range: NSRange(location: 0, length: caption.utf16.count))
            .compactMap { result -> String? in
                guard result.numberOfRanges > 1 else { return nil }
                let tagRange = result.range(at: 1)
                return (caption as NSString).substring(with: tagRange).lowercased()
            } ?? []
        
        let allTags = Set(tags + captionTags)
        
        // Create a file to pass to the main app
        let postData: [String: Any] = [
            "type": "image", // Default to image for share extension
            "tags": Array(allTags),
            "caption": caption,
            "timestamp": Date().timeIntervalSince1970
        ]
        
        // Save image data if available
        for item in sharedItems {
            if item.type == .image, let image = item.image,
               let imageData = image.jpegData(compressionQuality: 0.8) {
                let imageFileName = "shared_image_\(UUID().uuidString).jpg"
                let imageURL = sharedContainer.appendingPathComponent(imageFileName)
                
                do {
                    try imageData.write(to: imageURL)
                    
                    // Save post metadata
                    var postDataWithImage = postData
                    postDataWithImage["imageFileName"] = imageFileName
                    
                    let postURL = sharedContainer.appendingPathComponent("pending_post_\(UUID().uuidString).json")
                    let jsonData = try JSONSerialization.data(withJSONObject: postDataWithImage, options: [])
                    try jsonData.write(to: postURL)
                    
                    // Notify main app
                    let notificationCenter = CFNotificationCenterGetDarwinNotifyCenter()
                    CFNotificationCenterPostNotification(notificationCenter, CFNotificationName("com.dallinskinner.Journal.newSharedPost" as CFString), nil, nil, true)
                    
                    extensionContext?.completeRequest(returningItems: nil) { _ in
                        // Dismiss the extension
                    }
                    return
                } catch {
                    errorMessage = "Failed to save: \(error.localizedDescription)"
                    return
                }
            } else if item.type == .url, let url = item.url {
                // Handle URL sharing
                var postDataWithURL = postData
                postDataWithURL["type"] = "link"
                postDataWithURL["url"] = url.absoluteString
                
                let postURL = sharedContainer.appendingPathComponent("pending_post_\(UUID().uuidString).json")
                if let jsonData = try? JSONSerialization.data(withJSONObject: postDataWithURL, options: []) {
                    try? jsonData.write(to: postURL)
                    
                    let notificationCenter = CFNotificationCenterGetDarwinNotifyCenter()
                    CFNotificationCenterPostNotification(notificationCenter, CFNotificationName("com.dallinskinner.Journal.newSharedPost" as CFString), nil, nil, true)
                    
                    extensionContext?.completeRequest(returningItems: nil) { _ in }
                    return
                }
            }
        }
        
        errorMessage = "Unable to process shared content"
    }
}

struct SharedItem: Identifiable {
    let id = UUID()
    let type: SharedItemType
    var image: UIImage? = nil
    var url: URL? = nil
    var text: String? = nil
}

enum SharedItemType {
    case image
    case url
    case text
}

