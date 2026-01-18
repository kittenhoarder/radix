# Project Structure Documentation

## Active Xcode Project (Source of Truth)

**Location**: `/Users/owenperry/dev/read/xcode-project/read/`

### Directory Structure

```
xcode-project/read/
├── read.xcodeproj/          # Xcode project file
└── read/                    # Source code (ACTIVE - this is what Xcode builds)
    ├── Assets.xcassets/     # App icons and assets
    ├── Core/                # Core business logic
    │   ├── BookParser/      # EPUB and TXT parsing
    │   ├── BookStorage/     # Core Data storage
    │   └── TTS/             # Text-to-speech functionality
    ├── Models/              # Data models
    ├── Resources/           # Info.plist, Core Data model
    ├── ViewModels/          # SwiftUI view models
    ├── Views/               # SwiftUI views
    │   ├── Bookmarks/
    │   ├── Import/
    │   ├── Library/
    │   └── Reader/
    └── readApp.swift        # App entry point
```

### Why the Nested "read" Folder?

The nested `read/read` structure exists because:

1. **Xcode Project Configuration**: The `project.pbxproj` file uses `PBXFileSystemSynchronizedRootGroup` with `path = read`, which means it looks for a folder named "read" relative to the project file location.

2. **Project File Location**: Since the project file is at `xcode-project/read/read.xcodeproj`, Xcode correctly finds `xcode-project/read/read/` as the source folder.

3. **This is Correct**: This structure is valid and working. The project builds successfully from this location.

### Key Files

- **Project File**: `xcode-project/read/read.xcodeproj/project.pbxproj`
- **Info.plist**: `xcode-project/read/read/Resources/Info.plist`
- **App Entry**: `xcode-project/read/read/readApp.swift`
- **Source Files**: 22 Swift files in `xcode-project/read/read/`

## Backup/Unused Directories

### Read-unused-package-backup/

**Location**: `/Users/owenperry/dev/read/Read-unused-package-backup/`

- **Purpose**: Original Swift Package structure (not used by Xcode)
- **Status**: Backup only - safe to remove after verification
- **Differences**: 
  - Has `App/ReadApp.swift` instead of `readApp.swift` at root
  - Has 23 Swift files (one more than active)
  - Code has diverged - missing recent features and debug logging
  - Different structure (App/ folder vs root-level readApp.swift)

### xcode-project/unused-duplicates-backup/

**Location**: `/Users/owenperry/dev/read/xcode-project/unused-duplicates-backup/`

- **Purpose**: Duplicate files that were at `xcode-project/` root level
- **Status**: Backup only - safe to remove after verification
- **Contents**: App/, Core/, Models/, Views/, ViewModels/, Resources/ folders

## Verification Results

✅ **Project Configuration**: Valid
- Project file correctly references `read/` folder
- All file paths are valid
- `xcodebuild -list` succeeds
- Info.plist path is correct: `read/Resources/Info.plist`

✅ **Code Divergence**: Confirmed
- Active code has newer features (voice selection, debug logging)
- Active code is the source of truth
- Backup directories are outdated

## Recommendations

1. **Keep Current Structure**: The nested `read/read` structure is correct and working. No changes needed.

2. **Remove Backups After Verification**: Once you've confirmed everything works:
   - `Read-unused-package-backup/` can be removed
   - `xcode-project/unused-duplicates-backup/` can be removed

3. **Optional Simplification**: If the nested structure is confusing, we could:
   - Move project to `xcode-project/read.xcodeproj`
   - Keep source at `xcode-project/read/` (remove one nesting level)
   - Update project.pbxproj references
   - **However, this is not necessary** - current structure works fine

## Opening the Project

To open the project in Xcode:

```bash
cd /Users/owenperry/dev/read/xcode-project/read
open read.xcodeproj
```

Or from Xcode: File → Open → Navigate to `xcode-project/read/read.xcodeproj`





