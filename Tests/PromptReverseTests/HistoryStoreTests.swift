import XCTest
@testable import PromptReverse

final class HistoryStoreTests: XCTestCase {
    private var storeURL: URL!

    override func setUp() {
        super.setUp()
        storeURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("promptreverse-history-\(UUID().uuidString).json")
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: storeURL)
        storeURL = nil
        super.tearDown()
    }

    func testSaveAndRetrieve() {
        let store = HistoryStore(storageURL: storeURL)
        let result = makeResult(prompt: "A sunset over mountains")
        store.save(result, imageHash: "abc123")
        XCTAssertEqual(store.entries.count, 1)
        XCTAssertEqual(store.entries[0].result.prompt, "A sunset over mountains")
        XCTAssertEqual(store.entries[0].imageHash, "abc123")
    }

    func testDeleteRemovesEntry() {
        let store = HistoryStore(storageURL: storeURL)
        store.save(makeResult(prompt: "test1"), imageHash: "h1")
        store.save(makeResult(prompt: "test2"), imageHash: "h2")
        XCTAssertEqual(store.entries.count, 2)
        store.delete(store.entries[0])
        XCTAssertEqual(store.entries.count, 1)
        XCTAssertEqual(store.entries[0].result.prompt, "test1")
    }

    func testSearchFiltersByPrompt() {
        let store = HistoryStore(storageURL: storeURL)
        store.save(makeResult(prompt: "Dragon in the sky"), imageHash: "h1")
        store.save(makeResult(prompt: "Peaceful garden"), imageHash: "h2")
        store.save(makeResult(prompt: "Sky dragon at night"), imageHash: "h3")

        let results = store.search(query: "dragon")
        XCTAssertEqual(results.count, 2)
    }

    func testMaxEntriesEviction() {
        let store = HistoryStore(storageURL: storeURL)
        for i in 0..<250 {
            store.save(makeResult(prompt: "prompt \(i)"), imageHash: "h\(i)")
        }
        XCTAssertEqual(store.entries.count, HistoryStore.maxEntries)
        XCTAssertEqual(store.entries[0].result.prompt, "prompt 249")
    }

    private func makeResult(prompt: String) -> ReverseResult {
        ReverseResult(
            id: UUID(),
            prompt: prompt,
            imageInfo: ImageInfo(width: 100, height: 100, format: "png", fileSize: 1000),
            modelName: "test-model",
            timestamp: Date()
        )
    }
}
