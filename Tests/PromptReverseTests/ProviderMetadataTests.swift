import XCTest
@testable import PromptReverse

final class ProviderMetadataTests: XCTestCase {
    func testOfoxMetadataUsesOpenAICompatibleVisionAPI() {
        let metadata = ProviderMetadataStore.metadata(for: "ofox")

        XCTAssertEqual(metadata?.category, ProviderCategory.aggregator)
        XCTAssertEqual(metadata?.auth, ProviderAuthRule.bearer)
        XCTAssertEqual(metadata?.apiStyle, ProviderAPIStyle.openAICompatibleChatCompletions)
        XCTAssertEqual(metadata?.defaultBaseURL, "https://api.ofox.ai/v1/chat/completions")
        XCTAssertEqual(metadata?.modelListStrategy, ModelListStrategy.openAICompatibleModelsEndpoint)
        XCTAssertEqual(metadata?.supportsVision, true)
    }

    func testAIHubMixMetadataExposesModelListStrategy() {
        let metadata = ProviderMetadataStore.metadata(for: "aihubmix")

        XCTAssertEqual(metadata?.auth, ProviderAuthRule.bearer)
        XCTAssertEqual(metadata?.apiStyle, ProviderAPIStyle.openAICompatibleChatCompletions)
        XCTAssertEqual(metadata?.modelListStrategy, ModelListStrategy.openAICompatibleModelsEndpoint)
        XCTAssertEqual(metadata?.supportsModelList, true)
    }

    func testCustomProviderRequiresCustomBaseURL() {
        let metadata = ProviderMetadataStore.metadata(for: "custom")

        XCTAssertEqual(metadata?.category, ProviderCategory.custom)
        XCTAssertEqual(metadata?.defaultBaseURL, "")
        XCTAssertEqual(metadata?.warnings, [ProviderWarning.requiresCustomBaseURL])
    }

    func testMetadataOrderMatchesSettingsSidebar() {
        let ids = ProviderMetadataStore.all.map(\.id)

        XCTAssertEqual(ids, [
            "ofox",
            "aihubmix",
            "custom"
        ])
    }
}
