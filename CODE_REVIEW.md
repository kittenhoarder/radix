# Code Review - iOS E-Reading App MVP

## Executive Summary

**Status: Needs fixes before MVP launch**

The codebase has a solid architecture but contains several **critical bugs** and **potential crash points** that must be addressed. The foundation is good, but these issues will cause problems in production.

---

## 🔴 Critical Bugs (Must Fix)

### 1. **Duplicate Method in ReaderViewModel**
**File:** `ViewModels/ReaderViewModel.swift` lines 153-168

**Issue:** Two `persistReadingPosition()` methods - one private, one public async. This will cause compilation errors or unexpected behavior.

**Fix:**
```swift
// Remove the private version, keep only the async one
func persistReadingPosition() async throws {
    guard let bookId = bookId else { return }
    try await bookStorage.updateReadingPosition(bookId: bookId, position: currentReadingIndex)
}

// Update timer to use the async version
private func startPersistenceTimer() {
    persistenceTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { [weak self] _ in
        Task { @MainActor in
            try? await self?.persistReadingPosition()
        }
    }
}
```

### 2. **TTS Delegate Callback Logic Error**
**File:** `Core/TTS/TTSDelegate.swift` line 24

**Issue:** `onWillSpeak` is called in `didFinish` - this is semantically wrong and will cause incorrect highlighting.

**Fix:**
```swift
func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
    // Call onWillSpeak BEFORE onDidFinish to update index
    onWillSpeak?(currentIndex)
    onDidFinish?()
}
```

Actually, the logic should be: when a sentence finishes, we've spoken that index, so update it. The current implementation is backwards.

### 3. **Hardcoded Viewport Values**
**File:** `Views/Reader/ReaderView.swift` line 40

**Issue:** TTS starts from position 0,0 instead of actual viewport position.

**Fix:** Need to track actual scroll position or use currentReadingIndex:
```swift
onListen: {
    viewModel.startTTS(from: viewModel.currentReadingIndex, viewportHeight: 0)
}
```

### 4. **EPUB Path Resolution Bug**
**File:** `Core/BookParser/EPUBParser.swift` line 57

**Issue:** `manifestItem.href` might be relative, and appending it directly could fail. Need to resolve relative paths properly.

**Fix:**
```swift
let chapterPath: URL
if manifestItem.href.hasPrefix("/") {
    // Absolute path
    chapterPath = opfPath.deletingLastPathComponent().appendingPathComponent(String(manifestItem.href.dropFirst()))
} else {
    // Relative path - resolve from OPF location
    chapterPath = opfPath.deletingLastPathComponent().appendingPathComponent(manifestItem.href)
}
```

---

## ⚠️ Potential Crashes (High Priority)

### 5. **Force Unwraps in BookStorage**
**File:** `Core/BookStorage/BookStorage.swift` lines 60-66

**Issue:** `entity.id!` and `entity.title ?? "Unknown"` - if Core Data entity creation fails, this crashes.

**Fix:**
```swift
guard let id = entity.id, let title = entity.title else {
    context.delete(entity)
    throw BookStorageError.importFailed
}
```

### 6. **Fatal Errors in Core Data**
**File:** `readApp.swift` lines 43, 58

**Issue:** `fatalError` crashes the app. Should handle gracefully for MVP.

**Fix:** Log error and show user-friendly message instead of crashing.

### 7. **Missing Error Handling in EPUB Parser**
**File:** `Core/BookParser/EPUBParser.swift` multiple locations

**Issue:** Many `try?` that silently fail. User gets no feedback.

**Fix:** Propagate errors properly and show user messages.

### 8. **Timer on Main Thread**
**File:** `ViewModels/ReaderViewModel.swift` line 171

**Issue:** Timer runs on main thread, could block UI. Also, Timer needs to be on RunLoop.

**Fix:**
```swift
private func startPersistenceTimer() {
    persistenceTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { [weak self] _ in
        Task { @MainActor in
            try? await self?.persistReadingPosition()
        }
    }
    RunLoop.current.add(persistenceTimer!, forMode: .common)
}
```

---

## 🟡 Architecture Issues (Medium Priority)

### 9. **TTS Thread Safety**
**File:** `Core/TTS/TTSController.swift`

**Issue:** Delegate callbacks from AVSpeechSynthesizer may not be on main thread, but we're updating `@Published` properties.

**Fix:** Ensure all delegate callbacks explicitly use `@MainActor` or `DispatchQueue.main.async`.

### 10. **BookStorage Context Management**
**File:** `Core/BookStorage/BookStorage.swift`

**Issue:** Context is set separately, could be nil when needed. No validation.

**Fix:** Add validation or use dependency injection more explicitly.

### 11. **Viewport Calculation Placeholder**
**File:** `ViewModels/ReaderViewModel.swift` line 95

**Issue:** `Int(viewportTop / 50)` is a placeholder. Won't work correctly.

**Fix:** Need proper coordinate mapping from scroll position to sentence index. For MVP, use `currentReadingIndex` as fallback.

### 12. **Silent Error Failures**
**Multiple files**

**Issue:** Too many `try?` that swallow errors. Users get no feedback.

**Fix:** Add proper error handling and user-visible error messages.

---

## 🟢 Code Quality Issues (Low Priority)

### 13. **Inefficient Sentence Collection**
**File:** `Core/TTS/TTSController.swift` lines 48-57

**Issue:** Collects ALL sentences from start to end in a loop. For large books, this is slow.

**Fix:** Use lazy evaluation or stream sentences as needed.

### 14. **Missing Input Validation**
**File:** `Core/BookParser/EPUBParser.swift`

**Issue:** No validation of EPUB structure before parsing. Malformed EPUBs could crash.

**Fix:** Add basic validation checks.

### 15. **Preview Code Issues**
**File:** Multiple view files

**Issue:** Preview code references `PersistenceController.preview` which may not work if Core Data model isn't set up.

**Fix:** Make previews more robust or conditional.

---

## ✅ What's Good

1. **Clean Architecture:** Good separation of concerns
2. **SwiftUI Best Practices:** Proper use of `@Published`, `@StateObject`
3. **Async/Await:** Modern Swift concurrency used correctly
4. **Core Data Integration:** Proper context management structure
5. **Error Types:** Custom error types defined
6. **Modularity:** Good file organization

---

## 📋 Recommended Fix Order

1. **Fix duplicate method** (ReaderViewModel) - Blocks compilation
2. **Fix TTS delegate logic** - Core functionality broken
3. **Fix viewport calculation** - TTS won't work correctly
4. **Fix force unwraps** - Prevents crashes
5. **Fix EPUB path resolution** - Will fail on many EPUBs
6. **Add error handling** - Better UX
7. **Fix thread safety** - Prevents race conditions

---

## 🎯 MVP Readiness Assessment

**Current Status: 70% Ready**

**Blockers:**
- Duplicate method (compilation error)
- TTS delegate logic (functional bug)
- Viewport calculation (TTS won't work)

**Should Fix Before Launch:**
- Force unwraps
- EPUB path resolution
- Error handling

**Can Defer:**
- Performance optimizations
- Advanced error recovery
- Thread safety improvements (if not causing crashes)

---

## 🚀 Next Steps

1. Fix all critical bugs
2. Test with real EPUB and TXT files
3. Test TTS functionality thoroughly
4. Test app lifecycle (background/foreground)
5. Test with large books (performance)
6. Add user-visible error messages
7. Test on physical device (TTS works differently)

---

## Testing Checklist

- [ ] Import EPUB file
- [ ] Import TXT file
- [ ] Open book and see text
- [ ] Scroll through book
- [ ] Start TTS from middle of book
- [ ] TTS highlights correct sentence
- [ ] TTS auto-scrolls
- [ ] Stop TTS
- [ ] Add bookmark
- [ ] View bookmarks
- [ ] Jump to bookmark
- [ ] Close app, reopen - position restored
- [ ] Background app, foreground - state preserved
- [ ] Large book (300+ pages) - performance OK













