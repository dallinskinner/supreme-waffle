# Journal - Personal Journaling App

A private journaling app similar to Tumblr, but designed for personal use. Create and organize posts with text, images, links, and videos.

## Features

### Main Feed
- View all posts in a chronological feed
- Filter by time period (Today, This Week, This Month, This Year, All)
- Search posts by content or tags
- Filter by tags
- Tap any post to view details

### Post Types

#### Text Posts
- Markdown-capable text editor
- Auto-extract tags from content (e.g., #thoughts, #meme)
- Manual tag addition

#### Image Posts
- Upload images from photo library
- Add captions
- Support for multiple tags

#### Link Posts
- Share URLs with automatic Open Graph metadata fetching
- Displays preview with title, description, and thumbnail
- Manual tag addition

#### Video Posts
- Upload videos from photo library
- Or share YouTube/Vimeo links (embedded playback)
- Automatic thumbnail generation for uploaded videos
- Tag support

### Tags System
- All posts can be tagged with #hashtags
- Tags are automatically extracted from text content
- Tag filtering in the main feed
- View all posts with a specific tag

### Share Extension
- Share images, links, or text from other apps
- Create posts directly from the iOS share sheet
- Support for screenshots, photos, URLs, and text

## Architecture

### Data Layer
- **SwiftData** for persistence
- Models: `Post`, `PostType`, `FilterPeriod`
- All posts stored locally on device

### View Layer
- **SwiftUI** for all interfaces
- MVVM architecture with `PostStore` as ViewModel
- Clean separation of concerns

### Services
- **OpenGraphService**: Fetches Open Graph metadata for links
- **VideoURLService**: Extracts and validates YouTube/Vimeo URLs
- **ShareExtensionHandler**: Processes shared content from extension

## Project Structure

```
Journal/
├── Models/
│   ├── Post.swift           # SwiftData model for posts
│   ├── PostType.swift       # Enum for post types
│   └── FilterPeriod.swift   # Filter options
├── Views/
│   ├── FeedView.swift       # Main feed screen
│   ├── PostRowView.swift    # Post row in feed
│   ├── PostDetailView.swift # Full post detail view
│   ├── CreatePostView.swift # Post type selection
│   ├── Editors/
│   │   ├── TextPostEditorView.swift
│   │   ├── ImagePostEditorView.swift
│   │   ├── LinkPostEditorView.swift
│   │   └── VideoPostEditorView.swift
│   └── ShareExtensionHandler.swift
├── ViewModels/
│   └── PostStore.swift      # Main view model for posts
├── Services/
│   ├── OpenGraphService.swift
│   └── VideoURLService.swift
└── JournalApp.swift         # App entry point
```

## Setup

1. Open the project in Xcode
2. Build and run on iOS 17.0+ device or simulator
3. For Share Extension functionality, see `SHARE_EXTENSION_SETUP.md`

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+

## Notes

- All data is stored locally using SwiftData
- No internet connection required (except for Open Graph metadata fetching)
- Share Extension requires App Groups capability (see setup guide)
- Markdown rendering in text posts is basic - full markdown parsing can be added

## Future Enhancements

- Full markdown rendering with syntax highlighting
- Video playback for uploaded videos (currently only embedded links work)
- Advanced search with filters
- Export posts
- Backup/restore functionality
- Dark mode optimization
- Accessibility improvements
