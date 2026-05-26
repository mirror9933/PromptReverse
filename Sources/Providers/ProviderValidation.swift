import Foundation

enum ProviderValidationSeverity: Equatable {
    case success
    case info
    case warning
    case error

    var symbolName: String {
        switch self {
        case .success: return "checkmark.circle.fill"
        case .info: return "info.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .error: return "xmark.octagon.fill"
        }
    }
}

struct ProviderValidationMessage: Equatable, Identifiable {
    let id: String
    let severity: ProviderValidationSeverity
    let text: String

    init(severity: ProviderValidationSeverity, text: String) {
        self.id = "\(severity)-\(text)"
        self.severity = severity
        self.text = text
    }
}

enum ProviderValidator {
    static func validate(config: ProviderConfig, metadata: ProviderMetadata) -> [ProviderValidationMessage] {
        var messages: [ProviderValidationMessage] = []

        if config.enabled && config.apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            messages.append(.init(severity: .error, text: "API Key 未配置"))
        }

        let effectiveBaseURL = config.baseURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? metadata.defaultBaseURL
            : config.baseURL.trimmingCharacters(in: .whitespacesAndNewlines)

        if metadata.category == .custom && effectiveBaseURL.isEmpty {
            messages.append(.init(severity: .error, text: "自定义 Provider 需要请求地址"))
        }

        if !effectiveBaseURL.isEmpty && !isValidHTTPURL(effectiveBaseURL) {
            messages.append(.init(severity: .warning, text: "请求地址必须是 http 或 https URL"))
        }

        if config.enabled && config.model.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && metadata.category != .custom {
            messages.append(.init(severity: .error, text: "模型未填写"))
        }

        for warning in metadata.warnings {
            switch warning {
            case .textOnly:
                messages.append(.init(severity: .warning, text: warning.message))
            case .modelListMayFail:
                messages.append(.init(severity: .info, text: warning.message))
            case .requiresCustomBaseURL:
                if metadata.category == .custom {
                    messages.append(.init(severity: .info, text: warning.message))
                }
            }
        }

        if !metadata.supportsModelList {
            messages.append(.init(severity: .info, text: "该 Provider 不支持通用模型列表拉取"))
        }

        let hasError = messages.contains { $0.severity == .error }
        if !hasError {
            messages.insert(.init(severity: .success, text: "本地配置看起来可用"), at: 0)
        }

        return deduplicated(messages)
    }

    private static func isValidHTTPURL(_ value: String) -> Bool {
        guard let url = URL(string: value),
              let scheme = url.scheme?.lowercased(),
              ["http", "https"].contains(scheme),
              url.host?.isEmpty == false else {
            return false
        }
        return true
    }

    private static func deduplicated(_ messages: [ProviderValidationMessage]) -> [ProviderValidationMessage] {
        var seen: Set<String> = []
        return messages.filter { message in
            if seen.contains(message.id) { return false }
            seen.insert(message.id)
            return true
        }
    }
}
