import XCTest
@testable import Read

final class DocumentModelTests: XCTestCase {
    func testDocumentModelStructure() {
        let sentences = [
            Sentence(text: "First sentence.", globalIndex: 0, chapterIndex: 0, paragraphIndex: 0, sentenceIndex: 0),
            Sentence(text: "Second sentence.", globalIndex: 1, chapterIndex: 0, paragraphIndex: 0, sentenceIndex: 1)
        ]
        let paragraph = Paragraph(sentences: sentences)
        let chapter = Chapter(title: "Test Chapter", paragraphs: [paragraph])
        let document = DocumentModel(title: "Test Book", author: "Test Author", chapters: [chapter])
        
        XCTAssertEqual(document.title, "Test Book")
        XCTAssertEqual(document.author, "Test Author")
        XCTAssertEqual(document.chapters.count, 1)
        XCTAssertEqual(document.totalSentences, 2)
    }
    
    func testSentenceRetrieval() {
        let sentences1 = [
            Sentence(text: "Chapter 1 sentence 1", globalIndex: 0, chapterIndex: 0, paragraphIndex: 0, sentenceIndex: 0),
            Sentence(text: "Chapter 1 sentence 2", globalIndex: 1, chapterIndex: 0, paragraphIndex: 0, sentenceIndex: 1)
        ]
        let sentences2 = [
            Sentence(text: "Chapter 2 sentence 1", globalIndex: 2, chapterIndex: 1, paragraphIndex: 0, sentenceIndex: 0)
        ]
        
        let chapter1 = Chapter(title: "Chapter 1", paragraphs: [Paragraph(sentences: sentences1)])
        let chapter2 = Chapter(title: "Chapter 2", paragraphs: [Paragraph(sentences: sentences2)])
        let document = DocumentModel(title: "Test", author: nil, chapters: [chapter1, chapter2])
        
        XCTAssertEqual(document.sentence(at: 0)?.text, "Chapter 1 sentence 1")
        XCTAssertEqual(document.sentence(at: 1)?.text, "Chapter 1 sentence 2")
        XCTAssertEqual(document.sentence(at: 2)?.text, "Chapter 2 sentence 1")
        XCTAssertNil(document.sentence(at: 3))
    }
    
    func testChapterIndexMapping() {
        let chapter1 = Chapter(title: "Ch1", paragraphs: [
            Paragraph(sentences: [
                Sentence(text: "S1", globalIndex: 0, chapterIndex: 0, paragraphIndex: 0, sentenceIndex: 0),
                Sentence(text: "S2", globalIndex: 1, chapterIndex: 0, paragraphIndex: 0, sentenceIndex: 1)
            ])
        ])
        let chapter2 = Chapter(title: "Ch2", paragraphs: [
            Paragraph(sentences: [
                Sentence(text: "S3", globalIndex: 2, chapterIndex: 1, paragraphIndex: 0, sentenceIndex: 0)
            ])
        ])
        let document = DocumentModel(title: "Test", author: nil, chapters: [chapter1, chapter2])
        
        XCTAssertEqual(document.chapterIndex(for: 0), 0)
        XCTAssertEqual(document.chapterIndex(for: 1), 0)
        XCTAssertEqual(document.chapterIndex(for: 2), 1)
    }
    
    func testSnippetGeneration() {
        let sentences = (0..<10).map { index in
            Sentence(
                text: "Sentence \(index)",
                globalIndex: index,
                chapterIndex: 0,
                paragraphIndex: 0,
                sentenceIndex: index
            )
        }
        let chapter = Chapter(title: "Test", paragraphs: [Paragraph(sentences: sentences)])
        let document = DocumentModel(title: "Test", author: nil, chapters: [chapter])
        
        let snippet = document.snippet(around: 5, length: 50)
        XCTAssertFalse(snippet.isEmpty)
    }
}














