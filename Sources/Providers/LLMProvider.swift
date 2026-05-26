import Foundation

protocol LLMProvider: Identifiable, Hashable {
    var id: String { get }
    var displayName: String { get }
    var baseURL: String { get }
    var defaultModel: String { get }
    var requiresAuth: Bool { get }

    func buildRequest(imageBase64: String, imageInfo: ImageInfo, config: ProviderConfig) throws -> URLRequest
    func parseResponse(_ data: Data, imageInfo: ImageInfo, config: ProviderConfig) throws -> ReverseResult
}

extension LLMProvider {
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (lhs: Self, rhs: Self) -> Bool { lhs.id == rhs.id }
}

enum ProviderError: LocalizedError {
    case parseFailure
    case missingAPIKey
    case httpError(Int, String)

    var errorDescription: String? {
        switch self {
        case .parseFailure: return "API 响应解析失败"
        case .missingAPIKey: return "API Key 未配置"
        case .httpError(let code, let body): return "HTTP \(code): \(body)"
        }
    }
}
