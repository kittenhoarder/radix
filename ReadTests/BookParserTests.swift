import XCTest
@testable import Read

final class BookParserTests: XCTestCase {
    var tempDirectory: URL!
    
    override func setUp() {
        super.setUp()
        tempDirectory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try? FileManager.default.createDirectory(at: tempDirectory, withIntermediateDirectories: true)
    }
    
    override func tearDown() {
        try? FileManager.default.removeItem(at: tempDirectory)
        super.tearDown()
    }
    
    func testTXTParserBasic() async throws {
        // Create a test TXT file
        let testText = """
        This is the first paragraph. It has multiple sentences. Each sentence should be parsed correctly.
        
        This is the second paragraph. It also has sentences. The parser should handle this.
        """
        
        let fileURL = tempDirectory.appendingPathComponent("test.txt")
        try testText.write(to: fileURL, atomically: true, encoding: .utf8)
        
        let parser = TXTParser()
        let document = try await parser.parse(url: fileURL)
        
        XCTAssertEqual(document.title, "test")
        XCTAssertNil(document.author)
        XCTAssertEqual(document.chapters.count, 1)
        XCTAssertGreaterThan(document.totalSentences, 0)
    }
    
    func testTXTParserSentenceSplitting() async throws {
        let testText = "First sentence. Second sentence! Third sentence?"
        let fileURL = tempDirectory.appendingPathComponent("test.txt")
        try testText.write(to: fileURL, atomically: true, encoding: .utf8)
        
        let parser = TXTParser()
        let document = try await parser.parse(url: fileURL)
        
        XCTAssertEqual(document.chapters.count, 1)
        let chapter = document.chapters[0]
        XCTAssertGreaterThanOrEqual(chapter.totalSentences, 3)
    }
    
    func testDocumentModelIndexMapping() {
        let sentences1 = [
            Sentence(text: "Sentence 1", globalIndex: 0, chapterIndex: 0, paragraphIndex: 0, sentenceIndex: 0),
            Sentence(text: "Sentence 2", globalIndex: 1, chapterIndex: 0, paragraphIndex: 0, sentenceIndex: 1)
        ]
        let paragraph1 = Paragraph(sentences: sentences1)
        let chapter1 = Chapter(title: "Chapter 1", paragraphs: [paragraph1])
        
        let sentences2 = [
            Sentence(text: "Sentence 3", globalIndex: 2, chapterIndex: 1, paragraphIndex: 0, sentenceIndex: 0)
        ]
        let paragraph2 = Paragraph(sentences: sentences2)
        let chapter2 = Chapter(title: "Chapter 2", paragraphs: [paragraph2])
        
        let document = DocumentModel(title: "Test", author: nil, chapters: [chapter1, chapter2])
        
        XCTAssertEqual(document.totalSentences, 3)
        XCTAssertNotNil(document.sentence(at: 0))
        XCTAssertNotNil(document.sentence(at: 1))
        XCTAssertNotNil(document.sentence(at: 2))
        XCTAssertNil(document.sentence(at: 3))
        
        XCTAssertEqual(document.chapterIndex(for: 0), 0)
        XCTAssertEqual(document.chapterIndex(for: 2), 1)
    }
}














