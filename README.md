# Read - iOS E-Reading App MVP

An iOS e-reading app that supports EPUB and plain text files with text-to-speech functionality, bookmarks, and persistent reading progress.

## Features

- **File Support**: Import and read EPUB and plain text (.txt) files
- **Text-to-Speech**: Seamless handoff from reading to listening with auto-scroll
- **Bookmarks**: Add and manage bookmarks for quick navigation
- **Persistent Progress**: Automatically saves reading position across app restarts
- **Library Management**: Sort and search your book collection

## Requirements

- iOS 18.0+
- Xcode 15.0+
- Swift 5.9+

## Setup Instructions

### 1. Create Xcode Project

1. Open Xcode
2. Create a new project:
   - Choose "App" template
   - Product Name: `Read`
   - Interface: SwiftUI
   - Language: Swift
   - Use Core Data: ✅ (checked)
   - Storage: Core Data

### 2. Add ZIPFoundation Dependency

1. In Xcode, go to File → Add Package Dependencies
2. Enter URL: `https://github.com/weichsel/ZIPFoundation.git`
3. Select version: `0.9.0` or later
4. Add to target: `Read`

### 3. Replace Core Data Model

1. Delete the default `Read.xcdatamodeld` file
2. Copy the `Read/Resources/Read.xcdatamodeld` folder from this repository into your Xcode project
3. Ensure it's added to the Read target

### 4. Add All Source Files

Copy all Swift files from this repository into your Xcode project, maintaining the folder structure:

```
Read/
├── App/
│   └── ReadApp.swift
├── Models/
│   ├── DocumentModel.swift
│   ├── BookItem.swift
│   └── Bookmark.swift
├── Core/
│   ├── BookStorage/
│   │   ├── BookStorage.swift
│   │   └── BookStorage+Extensions.swift
│   ├── BookParser/
│   │   ├── BookParser.swift
│   │   ├── EPUBParser.swift
│   │   ├── TXTParser.swift
│   │   ├── EPUBModels.swift
│   │   └── LazyDocumentModel.swift
│   ├── TTS/
│   │   ├── TTSController.swift
│   │   └── TTSDelegate.swift
│   └── DocumentModel/
│       └── DocumentModel.swift
├── ViewModels/
│   ├── LibraryViewModel.swift
│   └── ReaderViewModel.swift
├── Views/
│   ├── Library/
│   │   ├── LibraryView.swift
│   │   └── LibraryRow.swift
│   ├── Reader/
│   │   ├── ReaderView.swift
│   │   ├── ReaderToolbar.swift
│   │   └── HighlightedTextView.swift
│   └── Bookmarks/
│       └── BookmarkSheet.swift
└── Resources/
    ├── Read.xcdatamodeld
    └── Info.plist
```

### 5. Configure Info.plist

Add the following keys to your `Info.plist`:

- `UIBackgroundModes` → `audio` (array item)
- `UISupportsDocumentBrowser` → `false`
- `UIFileSharingEnabled` → `false`

### 6. Configure Capabilities

1. In Xcode, select your target
2. Go to Signing & Capabilities
3. Add "Background Modes" capability
4. Enable "Audio, AirPlay, and Picture in Picture"

### 7. Build and Run

1. Select a simulator or device (iOS 18.0+)
2. Build and run the project (⌘R)

## Project Structure

The app follows a modular architecture:

- **Models**: Data structures (DocumentModel, BookItem, Bookmark)
- **Core**: Business logic (parsing, storage, TTS)
- **ViewModels**: State management
- **Views**: SwiftUI user interface

## Testing

Unit tests are included in the `ReadTests` target. Run tests with ⌘U.

## Performance Optimizations

- Background parsing queues for EPUB files
- Windowed text rendering (only visible chapters)
- Debounced position persistence (every 3 seconds)
- Lazy chapter loading support

## License

This is an MVP implementation for demonstration purposes.














