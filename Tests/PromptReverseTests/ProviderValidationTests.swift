import XCTest
@testable import PromptReverse

final class ProviderValidationTests: XCTestCase {
    func testMissingAPIKeyForBuiltInProviderIsError() {
        let metadata = ProviderMetadataStore.metadata(for: "ofox")!
        let config = ProviderConfig(id: "ofox", apiKey: "", model: "anthropic/claude-sonnet-4-6")

        let messages = ProviderValidator.validate(config: config, metadata: metadata)

        XCTAssertTrue(messages.contains { $0.severity == .error && $0.text == "API Key 未配置" })
    }

    func testCustomProviderRequiresBaseURL() {
        let metadata = ProviderMetadataStore.metadata(for: "custom")!
        let config = ProviderConfig(id: "custom", apiKey: "sk-test", baseURL: "", model: "vision-model")

        let messages = ProviderValidator.validate(config: config, metadata: metadata)

        XCTAssertTrue(messages.contains { $0.severity == .error && $0.text == "自定义 Provider 需要请求地址" })
    }

    func testInvalidBaseURLIsWarning() {
        let metadata = ProviderMetadataStore.metadata(for: "custom")!
        let config = ProviderConfig(id: "custom", apiKey: "sk-test", baseURL: "notaurl", model: "vision-model")

        let messages = ProviderValidator.validate(config: config, metadata: metadata)

        XCTAssertTrue(messages.contains { $0.severity == .warning && $0.text == "请求地址必须是 http 或 https URL" })
    }

    func testCustomProviderShowsRequiresBaseURLInfo() {
        let metadata = ProviderMetadataStore.metadata(for: "custom")!
        let config = ProviderConfig(id: "custom", apiKey: "sk-test", baseURL: "https://example.com/v1/chat/completions", model: "vision-model")

        let messages = ProviderValidator.validate(config: config, metadata: metadata)

        XCTAssertTrue(messages.contains { $0.severity == .info && $0.text == "需要填写自定义请求地址" })
    }

    func testValidOfoxProviderShowsReadyMessage() {
        let metadata = ProviderMetadataStore.metadata(for: "ofox")!
        let config = ProviderConfig(id: "ofox", apiKey: "sk-test", model: "anthropic/claude-sonnet-4-6")

        let messages = ProviderValidator.validate(config: config, metadata: metadata)

        XCTAssertTrue(messages.contains { $0.severity == .success && $0.text == "本地配置看起来可用" })
    }
}
