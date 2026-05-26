import Foundation

enum ProviderPresets {
    /// OfoxAI — 聚合 100+ 模型，支持 Vision
    static let ofox = OpenAICompatibleProvider(
        id: "ofox",
        displayName: "OfoxAI",
        baseURL: "https://api.ofox.ai/v1/chat/completions",
        defaultModel: "anthropic/claude-sonnet-4-6"
    )

    /// AIHubMix — 聚合 500+ 模型，支持 Vision
    static let aihubmix = OpenAICompatibleProvider(
        id: "aihubmix",
        displayName: "AIHubMix",
        baseURL: "https://aihubmix.com/v1/chat/completions",
        defaultModel: "gpt-5.4"
    )

    /// SiliconFlow — 硅基流动，支持 Qwen-VL 等视觉模型
    static let siliconflow = OpenAICompatibleProvider(
        id: "siliconflow",
        displayName: "SiliconFlow",
        baseURL: "https://api.siliconflow.cn/v1/chat/completions",
        defaultModel: "Qwen/Qwen2.5-VL-32B-Instruct"
    )

    /// 阿里百炼 — DashScope，通义千问视觉模型
    static let bailian = OpenAICompatibleProvider(
        id: "bailian",
        displayName: "阿里云百炼",
        baseURL: "https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions",
        defaultModel: "qwen-vl-max"
    )

    /// 自定义 OpenAI 兼容接口
    static let custom = OpenAICompatibleProvider(
        id: "custom",
        displayName: "自定义",
        baseURL: "",
        defaultModel: ""
    )
}
