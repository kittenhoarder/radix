import XCTest
import CoreData
@testable import Read

final class BookStorageTests: XCTestCase {
    var context: NSManagedObjectContext!
    var storage: BookStorage!
    
    override func setUp() {
        super.setUp()
        let container = NSPersistentContainer(name: "Read")
        let description = NSPersistentStoreDescription()
        description.type = NSInMemoryStoreType
        container.persistentStoreDescriptions = [description]
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("Failed to load store: \(error)")
            }
        }
        context = container.viewContext
        storage = BookStorage.shared
        storage.setContext(context)
    }
    
    func testBookImport() async throws {
        // Create a temporary file
        let tempDir = FileManager.default.temporaryDirectory
        let testFile = tempDir.appendingPathComponent("test.txt")
        try "Test content".write(to: testFile, atomically: true, encoding: .utf8)
        
        let book = try await storage.importBook(at: testFile)
        
        XCTAssertNotNil(book.id)
        XCTAssertEqual(book.title, "test")
        XCTAssertNotNil(book.filePath)
        
        // Clean up
        try? FileManager.default.removeItem(at: testFile)
    }
    
    func testFetchBooks() async throws {
        // Import a test book
        let tempDir = FileManager.default.temporaryDirectory
        let testFile = tempDir.appendingPathComponent("test.txt")
        try "Test content".write(to: testFile, atomically: true, encoding: .utf8)
        
        _ = try await storage.importBook(at: testFile)
        
        let books = try await storage.fetchBooks(sortBy: .title, searchQuery: nil)
        XCTAssertGreaterThan(books.count, 0)
        
        // Clean up
        try? FileManager.default.removeItem(at: testFile)
    }
    
    func testUpdateReadingPosition() async throws {
        // Import a test book
        let tempDir = FileManager.default.temporaryDirectory
        let testFile = tempDir.appendingPathComponent("test.txt")
        try "Test content".write(to: testFile, atomically: true, encoding: .utf8)
        
        let book = try await storage.importBook(at: testFile)
        
        try await storage.updateReadingPosition(bookId: book.id, position: 100)
        
        let updatedBook = try await storage.getBook(byId: book.id)
        XCTAssertEqual(updatedBook?.lastPosition, 100)
        
        // Clean up
        try? FileManager.default.removeItem(at: testFile)
    }
    
    func testBookmarks() async throws {
        // Import a test book
        let tempDir = FileManager.default.temporaryDirectory
        let testFile = tempDir.appendingPathComponent("test.txt")
        try "Test content".write(to: testFile, atomically: true, encoding: .utf8)
        
        let book = try await storage.importBook(at: testFile)
        
        // Add bookmark
        let bookmark = try await storage.addBookmark(
            bookId: book.id,
            position: 50,
            label: "Test Bookmark",
            snippet: "Test snippet"
        )
        
        XCTAssertEqual(bookmark.position, 50)
        XCTAssertEqual(bookmark.label, "Test Bookmark")
        
        // Fetch bookmarks
        let bookmarks = try await storage.getBookmarks(bookId: book.id)
        XCTAssertEqual(bookmarks.count, 1)
        XCTAssertEqual(bookmarks.first?.id, bookmark.id)
        
        // Delete bookmark
        try await storage.deleteBookmark(bookmarkId: bookmark.id)
        let remainingBookmarks = try await storage.getBookmarks(bookId: book.id)
        XCTAssertEqual(remainingBookmarks.count, 0)
        
        // Clean up
        try? FileManager.default.removeItem(at: testFile)
    }
}














