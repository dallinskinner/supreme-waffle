//
//  PostDetailView.swift
//  Journal
//
//  Created by Dallin Skinner on 1/10/26.
//

import SwiftUI
import SwiftData
import WebKit

struct PostDetailView: View {
    let post: Post
    @ObservedObject var store: PostStore
    @Environment(\.dismiss) private var dismiss
    @State private var showingDeleteAlert = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Image(systemName: post.postType.systemImage)
                                .foregroundColor(.secondary)
                            Text(post.postType.displayName)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        Text(post.displayDate)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Button(role: .destructive) {
                        showingDeleteAlert = true
                    } label: {
                        Image(systemName: "trash")
                            .foregroundColor(.red)
                    }
                }
                
                Divider()
                
                // Post content
                switch post.postType {
                case .text:
                    TextPostDetailView(text: post.textContent ?? "")
                case .image:
                    ImagePostDetailView(
                        imageData: post.imageData,
                        caption: post.caption
                    )
                case .link:
                    LinkPostDetailView(
                        url: post.linkURL ?? "",
                        title: post.linkTitle,
                        description: post.linkDescription,
                        imageURL: post.linkImageURL
                    )
                case .video:
                    VideoPostDetailView(
                        videoURL: post.videoURL,
                        videoData: post.videoData,
                        thumbnailData: post.videoThumbnailData,
                        isEmbedded: post.videoIsEmbedded
                    )
                }
                
                // Tags
                if !post.tags.isEmpty {
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Tags")
                            .font(.headline)
                        
                        FlowLayout(spacing: 8) {
                            ForEach(post.tags, id: \.self) { tag in
                                Text("#\(tag)")
                                    .font(.subheadline)
                                    .foregroundColor(.accentColor)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.accentColor.opacity(0.1))
                                    .cornerRadius(8)
                            }
                        }
                    }
                }
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .alert("Delete Post", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                store.deletePost(post)
                dismiss()
            }
        } message: {
            Text("Are you sure you want to delete this post? This action cannot be undone.")
        }
    }
}

struct TextPostDetailView: View {
    let text: String
    
    var body: some View {
        Text(text)
            .font(.body)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct ImagePostDetailView: View {
    let imageData: Data?
    let caption: String?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let imageData = imageData,
               let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .cornerRadius(12)
            }
            
            if let caption = caption, !caption.isEmpty {
                Text(caption)
                    .font(.body)
                    .foregroundColor(.primary)
            }
        }
    }
}

struct LinkPostDetailView: View {
    let url: String
    let title: String?
    let description: String?
    let imageURL: String?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let imageURL = imageURL,
               let imageUrl = URL(string: imageURL) {
                AsyncImage(url: imageUrl) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray.opacity(0.3)
                        .frame(height: 200)
                }
                .frame(maxHeight: 300)
                .clipped()
                .cornerRadius(12)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                if let title = title {
                    Text(title)
                        .font(.title2)
                        .fontWeight(.bold)
                }
                
                if let description = description {
                    Text(description)
                        .font(.body)
                        .foregroundColor(.secondary)
                }
                
                Link(destination: URL(string: url) ?? URL(string: "https://example.com")!) {
                    HStack {
                        Text(url)
                            .font(.caption)
                            .foregroundColor(.accentColor)
                            .lineLimit(1)
                        
                        Image(systemName: "arrow.up.right.square")
                            .foregroundColor(.accentColor)
                    }
                }
            }
        }
    }
}

struct VideoPostDetailView: View {
    let videoURL: String?
    let videoData: Data?
    let thumbnailData: Data?
    let isEmbedded: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if isEmbedded, let videoURL = videoURL,
               let embedURL = VideoURLService.getEmbedURL(for: videoURL),
               let url = URL(string: embedURL) {
                WebView(url: url)
                    .frame(height: 300)
                    .cornerRadius(12)
            } else if let videoURL = videoURL,
                      let url = URL(string: videoURL) {
                Link(destination: url) {
                    VStack(spacing: 12) {
                        if let thumbnailData = thumbnailData,
                           let uiImage = UIImage(data: thumbnailData) {
                            ZStack {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(height: 300)
                                    .clipped()
                                    .cornerRadius(12)
                                
                                Image(systemName: "play.circle.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(.white)
                                    .shadow(radius: 8)
                            }
                        }
                        
                        Text(videoURL)
                            .font(.caption)
                            .foregroundColor(.accentColor)
                            .lineLimit(1)
                    }
                }
            }
            
            // For uploaded videos, we'd typically use AVPlayer
            // This is a simplified version - in production you'd want full video playback
            if videoData != nil {
                Text("Uploaded video - Playback support would be implemented with AVPlayer")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct WebView: UIViewRepresentable {
    let url: URL
    
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.navigationDelegate = context.coordinator
        return webView
    }
    
    func updateUIView(_ webView: WKWebView, context: Context) {
        let request = URLRequest(url: url)
        webView.load(request)
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator: NSObject, WKNavigationDelegate {
        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            decisionHandler(.allow)
        }
    }
}

// FlowLayout helper for tag display
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews,
            spacing: spacing
        )
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: bounds.width,
            subviews: subviews,
            spacing: spacing
        )
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.frames[index].minX, y: bounds.minY + result.frames[index].minY), proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        var size: CGSize = .zero
        var frames: [CGRect] = []
        
        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var currentX: CGFloat = 0
            var currentY: CGFloat = 0
            var lineHeight: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                if currentX + size.width > maxWidth && currentX > 0 {
                    currentX = 0
                    currentY += lineHeight + spacing
                    lineHeight = 0
                }
                
                frames.append(CGRect(x: currentX, y: currentY, width: size.width, height: size.height))
                lineHeight = max(lineHeight, size.height)
                currentX += size.width + spacing
            }
            
            self.size = CGSize(width: maxWidth, height: currentY + lineHeight)
        }
    }
}

#Preview {
    NavigationStack {
        PostDetailView(
            post: Post(type: .text, textContent: "Sample post content"),
            store: PostStore(modelContext: previewContainer().mainContext)
        )
    }
}
