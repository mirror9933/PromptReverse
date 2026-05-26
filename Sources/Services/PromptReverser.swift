import AppKit

final class PromptReverser {
    private let analyzer = ImageAnalyzer()
    private let session = URLSession.shared

    func reverse(
        imageData: Data,
        provider: any LLMProvider,
        config: ProviderConfig
    ) async throws -> ReverseResult {
        let workingData = analyzer.resizeIfNeeded(imageData) ?? imageData
        let imageInfo = try analyzer.analyze(workingData)
        let base64 = workingData.base64EncodedString()

        let request = try provider.buildRequest(imageBase64: base64, imageInfo: imageInfo, config: config)
        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw ProviderError.httpError(0, "No HTTP response")
        }
        guard (200...299).contains(httpResponse.statusCode) else {
            let body = String(data: data, encoding: .utf8) ?? ""
            throw ProviderError.httpError(httpResponse.statusCode, body)
        }

        return try provider.parseResponse(data, imageInfo: imageInfo, config: config)
    }
}
