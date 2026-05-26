import Foundation

struct OpenAICompatibleProvider: LLMProvider {
    let id: String
    let displayName: String
    let baseURL: String
    let defaultModel: String
    let requiresAuth: Bool
    let extraHeaders: [String: String]
    let authPrefix: String

    static let defaultSystemPrompt = """
        你是一个世界顶级的 AI 图像提示词反推专家。你的任务是根据用户提供的图像，精确反推出用于生成该图像的提示词文本。

        ## 分析维度
        请从以下维度系统分析图像，并在最终提示词中体现：
        1. **主体与场景**：画面主体是什么，处于什么环境/场景中，动作/姿态如何
        2. **构图与视角**：景别（特写/近景/中景/远景）、拍摄角度（平视/俯视/仰视）、构图方式（三分法/对称/引导线等）
        3. **光照与影调**：光源方向与质量（柔光/硬光/逆光/侧光/自然光/影棚光）、高光与阴影分布、整体影调（高调/低调/中间调）
        4. **色彩与调色**：主色调、色彩倾向（暖/冷/中性）、饱和度、色彩对比、是否有特殊调色风格
        5. **镜头与光学**：等效焦距（广角/标准/长焦）、景深（浅景深/大景深）、光圈效果（散景/星芒等）
        6. **风格与媒介**：写实/油画/水彩/插画/3D渲染/CG/胶片/复古/赛博朋克等艺术风格
        7. **质感与细节**：皮肤质感、材质纹理、光线质感、画面锐度
        8. **后期处理**：是否有明显的后期风格（如胶片颗粒、暗角、HDR、柔焦等）

        ## 输出规则
        - 仅输出一段完整的、可直接用于 AI 图像生成的提示词文本
        - 提示词按重要性从高到低排列元素，用逗号分隔
        - 使用英文输出提示词（这是图像生成模型的标准实践）
        - 不要使用 Markdown 格式、不要添加任何解释
        - 不要输出"这是提示词："或"Prompt:"等前缀
        - 不要使用标题、序号或分段
        - 仅输出纯提示词文本，一行或一个段落
        """

    init(
        id: String,
        displayName: String,
        baseURL: String,
        defaultModel: String,
        requiresAuth: Bool = true,
        authPrefix: String = "Bearer",
        extraHeaders: [String: String] = [:]
    ) {
        self.id = id
        self.displayName = displayName
        self.baseURL = baseURL
        self.defaultModel = defaultModel
        self.requiresAuth = requiresAuth
        self.authPrefix = authPrefix
        self.extraHeaders = extraHeaders
    }

    func buildRequest(imageBase64: String, imageInfo: ImageInfo, config: ProviderConfig) throws -> URLRequest {
        let model = config.model.isEmpty ? defaultModel : config.model
        let urlString = config.baseURL.isEmpty ? baseURL : config.baseURL
        guard !urlString.isEmpty, let url = URL(string: urlString) else {
            throw ProviderError.missingAPIKey
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "content-type")
        request.setValue("\(authPrefix) \(config.apiKey)", forHTTPHeaderField: "authorization")
        request.timeoutInterval = 60

        for (key, value) in extraHeaders {
            request.setValue(value, forHTTPHeaderField: key)
        }

        let mediaType = imageInfo.format == "png" ? "image/png" : "image/jpeg"
        let systemPrompt = config.systemPrompt.isEmpty ? Self.defaultSystemPrompt : config.systemPrompt
        let body: [String: Any] = [
            "model": model,
            "messages": [
                ["role": "system", "content": systemPrompt],
                ["role": "user", "content": [
                    ["type": "image_url", "image_url": ["url": "data:\(mediaType);base64,\(imageBase64)"]],
                    ["type": "text", "text": "请反推这张图像的 AI 生成提示词。输出英文提示词，纯文本，不要任何解释。"]
                ]]
            ]
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        return request
    }

    func parseResponse(_ data: Data, imageInfo: ImageInfo, config: ProviderConfig) throws -> ReverseResult {
        let model = config.model.isEmpty ? defaultModel : config.model

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw ProviderError.parseFailure
        }

        // Standard OpenAI format: choices[0].message.content
        if let choices = json["choices"] as? [[String: Any]],
           let message = choices.first?["message"] as? [String: Any],
           let text = message["content"] as? String {
            return ReverseResult(
                id: UUID(),
                prompt: text.trimmingCharacters(in: .whitespacesAndNewlines),
                imageInfo: imageInfo,
                modelName: model,
                timestamp: Date()
            )
        }

        throw ProviderError.parseFailure
    }
}
