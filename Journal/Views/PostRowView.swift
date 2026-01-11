//
//  PostRowView.swift
//  Journal
//
//  Created by Dallin Skinner on 1/10/26.
//

import SwiftUI
import SwiftData

struct PostRowView: View {
    let post: Post
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Post type indicator and date
            HStack {
                Image(systemName: post.postType.systemImage)
                    .foregroundColor(.secondary)
                    .font(.caption)
                
                Text(post.displayDate)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            
            // Post content preview
            switch post.postType {
            case .text:
                TextPreviewView(text: post.textContent ?? "")
            case .image:
                ImagePreviewView(
                    imageData: post.imageData,
                    caption: post.caption
                )
            case .link:
                LinkPreviewView(
                    url: post.linkURL ?? "",
                    title: post.linkTitle,
                    description: post.linkDescription,
                    imageURL: post.linkImageURL
                )
            case .video:
                VideoPreviewView(
                    videoURL: post.videoURL,
                    videoData: post.videoData,
                    thumbnailData: post.videoThumbnailData,
                    isEmbedded: post.videoIsEmbedded
                )
            }
            
            // Tags
            if !post.tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(post.tags, id: \.self) { tag in
                            Text("#\(tag)")
                                .font(.caption)
                                .foregroundColor(.accentColor)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.accentColor.opacity(0.1))
                                .cornerRadius(8)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
}

struct TextPreviewView: View {
    let text: String
    
    var body: some View {
        Text(text)
            .font(.body)
            .lineLimit(3)
            .foregroundColor(.primary)
    }
}

struct ImagePreviewView: View {
    let imageData: Data?
    let caption: String?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let imageData = imageData,
               let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(maxHeight: 200)
                    .clipped()
                    .cornerRadius(8)
            }
            
            if let caption = caption, !caption.isEmpty {
                Text(caption)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
        }
    }
}

struct LinkPreviewView: View {
    let url: String
    let title: String?
    let description: String?
    let imageURL: String?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                if let imageURL = imageURL,
                   let url = URL(string: imageURL) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Color.gray.opacity(0.3)
                    }
                    .frame(width: 80, height: 80)
                    .cornerRadius(8)
                    .clipped()
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    if let title = title {
                        Text(title)
                            .font(.headline)
                            .lineLimit(2)
                    }
                    
                    if let description = description {
                        Text(description)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                    
                    Text(url)
                        .font(.caption2)
                        .foregroundColor(.accentColor)
                        .lineLimit(1)
                }
                
                Spacer()
            }
        }
    }
}

struct VideoPreviewView: View {
    let videoURL: String?
    let videoData: Data?
    let thumbnailData: Data?
    let isEmbedded: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            if let thumbnailData = thumbnailData,
               let uiImage = UIImage(data: thumbnailData) {
                ZStack {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 120, height: 80)
                        .clipped()
                        .cornerRadius(8)
                    
                    Image(systemName: "play.circle.fill")
                        .font(.title)
                        .foregroundColor(.white)
                        .shadow(radius: 4)
                }
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 120, height: 80)
                    
                    Image(systemName: "play.circle.fill")
                        .font(.title)
                        .foregroundColor(.white)
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(isEmbedded ? "Video" : "Uploaded Video")
                    .font(.headline)
                
                if let videoURL = videoURL, isEmbedded {
                    Text(videoURL)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }
            
            Spacer()
        }
    }
}

#Preview {
    let post = Post(type: .text, textContent: "This is a sample text post with some content to preview. It should show nicely in the feed.")
    return PostRowView(post: post)
        .padding()
}
