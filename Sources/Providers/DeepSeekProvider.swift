import Foundation

struct DeepSeekProvider: LLMProvider {
    let id = "deepseek"
    let displayName = "DeepSeek"
    let baseURL = "https://api.deepseek.com/chat/completions"
    let defaultModel = "deepseek-v4-pro"
    let requiresAuth = true

    func buildRequest(imageBase64: String, imageInfo: ImageInfo, config: ProviderConfig) throws -> URLRequest {
        guard !config.apiKey.isEmpty else { throw ProviderError.missingAPIKey }
        let model = config.model.isEmpty ? defaultModel : config.model

        var request = URLRequest(url: URL(string: baseURL)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "content-type")
        request.setValue("Bearer \(config.apiKey)", forHTTPHeaderField: "authorization")
        request.timeoutInterval = 60

        let systemPrompt = config.systemPrompt.isEmpty ? Self.defaultSystemPrompt : config.systemPrompt

        let body: [String: Any] = [
            "model": model,
            "messages": [
                ["role": "system", "content": systemPrompt],
                [
                    "role": "user",
                    "content": "请反推这张图像的 AI 生成提示词。输出英文提示词，纯文本，不要任何解释。",
                    "image_data": imageBase64  // DeepSeek V4 native: pure base64, no data URI prefix
                ]
            ]
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        return request
    }

    func parseResponse(_ data: Data, imageInfo: ImageInfo, config: ProviderConfig) throws -> ReverseResult {
        let model = config.model.isEmpty ? defaultModel : config.model

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = json["choices"] as? [[String: Any]],
              let message = choices.first?["message"] as? [String: Any],
              let text = message["content"] as? String else {
            throw ProviderError.parseFailure
        }
        return ReverseResult(
            id: UUID(),
            prompt: text.trimmingCharacters(in: .whitespacesAndNewlines),
            imageInfo: imageInfo,
            modelName: model,
            timestamp: Date()
        )
    }

    static let defaultSystemPrompt = OpenAICompatibleProvider.defaultSystemPrompt
}
