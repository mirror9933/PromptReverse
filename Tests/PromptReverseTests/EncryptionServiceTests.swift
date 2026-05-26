import XCTest
@testable import PromptReverse

final class EncryptionServiceTests: XCTestCase {
    func testEncryptDecryptRoundtrip() throws {
        let service = try EncryptionService()
        let original = "Hello, secret API key!"
        let encrypted = try service.encrypt(original)
        let decrypted = try service.decrypt(encrypted)
        XCTAssertEqual(original, decrypted)
    }

    func testEncryptionProducesDifferentOutput() throws {
        let service = try EncryptionService()
        let plaintext = "test-key-12345"
        let e1 = try service.encrypt(plaintext)
        let e2 = try service.encrypt(plaintext)
        XCTAssertNotEqual(e1, e2)
    }

    func testConfigSaveAndLoadRoundtrip() throws {
        let service = try EncryptionService()
        let tmpDir = FileManager.default.temporaryDirectory
        let fileURL = tmpDir.appendingPathComponent("test-config.encrypted")
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let configs = [
            ProviderConfig(id: "claude", apiKey: "key1", model: "gpt-4o"),
            ProviderConfig(id: "openai", apiKey: "key2", model: "claude-sonnet-4-6")
        ]
        try service.saveConfigs(configs, to: fileURL)
        let loaded = try service.loadConfigs(from: fileURL)

        XCTAssertEqual(loaded.count, 2)
        XCTAssertEqual(loaded[0].apiKey, "key1")
        XCTAssertEqual(loaded[1].model, "claude-sonnet-4-6")
    }

    func testLoadConfigs_returnsEmpty_whenFileMissing() throws {
        let service = try EncryptionService()
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("nonexistent.encrypted")
        let configs = try service.loadConfigs(from: url)
        XCTAssertEqual(configs.count, 0)
    }
}
