import Foundation

enum ProviderCategory: String, CaseIterable, Equatable {
    case aggregator
    case custom

    var title: String {
        switch self {
        case .aggregator: return "厂商"
        case .custom: return "自定义"
        }
    }
}

enum ProviderAuthRule: String, Equatable {
    case bearer

    var label: String {
        switch self {
        case .bearer: return "Bearer Token"
        }
    }
}

enum ProviderAPIStyle: String, Equatable {
    case openAICompatibleChatCompletions

    var label: String {
        switch self {
        case .openAICompatibleChatCompletions: return "OpenAI Compatible"
        }
    }
}

enum ModelListStrategy: Equatable {
    case openAICompatibleModelsEndpoint
    case unavailable
    case customPath(String)

    var label: String {
        switch self {
        case .openAICompatibleModelsEndpoint: return "/models"
        case .unavailable: return "不可通用拉取"
        case .customPath(let path): return path
        }
    }
}

enum ProviderWarning: String, Equatable {
    case textOnly
    case modelListMayFail
    case requiresCustomBaseURL

    var message: String {
        switch self {
        case .textOnly: return "文本模型/不推荐图片"
        case .modelListMayFail: return "模型列表可能无法通用拉取"
        case .requiresCustomBaseURL: return "需要填写自定义请求地址"
        }
    }
}

struct ProviderMetadata: Identifiable, Equatable {
    let id: String
    let category: ProviderCategory
    let displayName: String
    let shortDescription: String
    let defaultBaseURL: String
    let docsURL: URL?
    let auth: ProviderAuthRule
    let apiStyle: ProviderAPIStyle
    let supportsVision: Bool
    let supportsModelList: Bool
    let modelListStrategy: ModelListStrategy
    let defaultModel: String
    let knownVisionModels: [String]
    let warnings: [ProviderWarning]
}

enum ProviderMetadataStore {
    static let all: [ProviderMetadata] = [
        ProviderMetadata(
            id: "ofox",
            category: .aggregator,
            displayName: "OfoxAI",
            shortDescription: "聚合 100+ 模型 · Vision",
            defaultBaseURL: "https://api.ofox.ai/v1/chat/completions",
            docsURL: URL(string: "https://ofox.ai/zh/docs/develop"),
            auth: .bearer,
            apiStyle: .openAICompatibleChatCompletions,
            supportsVision: true,
            supportsModelList: true,
            modelListStrategy: .openAICompatibleModelsEndpoint,
            defaultModel: "anthropic/claude-sonnet-4-6",
            knownVisionModels: ["anthropic/claude-sonnet-4-6", "openai/gpt-5.4-mini"],
            warnings: []
        ),
        ProviderMetadata(
            id: "aihubmix",
            category: .aggregator,
            displayName: "AIHubMix",
            shortDescription: "聚合 500+ 模型 · Vision",
            defaultBaseURL: "https://aihubmix.com/v1/chat/completions",
            docsURL: URL(string: "https://docs.aihubmix.com/en"),
            auth: .bearer,
            apiStyle: .openAICompatibleChatCompletions,
            supportsVision: true,
            supportsModelList: true,
            modelListStrategy: .openAICompatibleModelsEndpoint,
            defaultModel: "gpt-5.4",
            knownVisionModels: ["gpt-5.4", "claude-sonnet-4-6", "gpt-4.1-free"],
            warnings: []
        ),
        ProviderMetadata(
            id: "siliconflow",
            category: .aggregator,
            displayName: "SiliconFlow",
            shortDescription: "硅基流动 · Qwen-VL 视觉模型",
            defaultBaseURL: "https://api.siliconflow.cn/v1/chat/completions",
            docsURL: URL(string: "https://docs.siliconflow.cn/cn/api-reference/chat-completions/chat-completions"),
            auth: .bearer,
            apiStyle: .openAICompatibleChatCompletions,
            supportsVision: true,
            supportsModelList: true,
            modelListStrategy: .openAICompatibleModelsEndpoint,
            defaultModel: "Qwen/Qwen2.5-VL-32B-Instruct",
            knownVisionModels: [
                "Qwen/Qwen2.5-VL-7B-Instruct",
                "Qwen/Qwen2.5-VL-32B-Instruct",
                "Qwen/Qwen2.5-VL-72B-Instruct",
                "Qwen/Qwen2-VL-72B-Instruct",
                "deepseek-ai/deepseek-vl2"
            ],
            warnings: []
        ),
        ProviderMetadata(
            id: "bailian",
            category: .aggregator,
            displayName: "阿里云百炼",
            shortDescription: "DashScope · 通义千问视觉模型",
            defaultBaseURL: "https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions",
            docsURL: URL(string: "https://bailian.console.aliyun.com"),
            auth: .bearer,
            apiStyle: .openAICompatibleChatCompletions,
            supportsVision: true,
            supportsModelList: false,
            modelListStrategy: .unavailable,
            defaultModel: "qwen-vl-max",
            knownVisionModels: [
                "qwen-vl-plus",
                "qwen-vl-max",
                "qwen2.5-vl-72b-instruct",
                "qwen2.5-vl-32b-instruct",
                "qwen2.5-vl-7b-instruct"
            ],
            warnings: [.modelListMayFail]
        ),
        ProviderMetadata(
            id: "deepseek",
            category: .aggregator,
            displayName: "DeepSeek",
            shortDescription: "DeepSeek V4",
            defaultBaseURL: "https://api.deepseek.com/chat/completions",
            docsURL: URL(string: "https://api-docs.deepseek.com/zh-cn/"),
            auth: .bearer,
            apiStyle: .openAICompatibleChatCompletions,
            supportsVision: true,
            supportsModelList: false,
            modelListStrategy: .unavailable,
            defaultModel: "deepseek-v4-pro",
            knownVisionModels: [
                "deepseek-v4-pro",
                "deepseek-v4-flash",
                "deepseek-chat"
            ],
            warnings: [.modelListMayFail]
        ),
        ProviderMetadata(
            id: "custom",
            category: .custom,
            displayName: "自定义",
            shortDescription: "OpenAI 兼容接口",
            defaultBaseURL: "",
            docsURL: nil,
            auth: .bearer,
            apiStyle: .openAICompatibleChatCompletions,
            supportsVision: true,
            supportsModelList: true,
            modelListStrategy: .openAICompatibleModelsEndpoint,
            defaultModel: "",
            knownVisionModels: [],
            warnings: [.requiresCustomBaseURL]
        )
    ]

    static func metadata(for id: String) -> ProviderMetadata? {
        all.first { $0.id == id }
    }
}
