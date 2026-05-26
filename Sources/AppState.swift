import AppKit
import SwiftUI

@Observable
final class AppState {
    // Input
    var droppedImage: NSImage?
    var droppedImageData: Data?
    var isAnalyzing = false

    // Result
    var currentResult: ReverseResult?
    var errorMessage: String?

    // Providers
    var providers: [ProviderConfig] = []
    var selectedProviderID = "ofox"

    // History
    var history = HistoryStore()
    var isHistoryExpanded = false

    // Settings
    var isSettingsPresented = false
    var isLogViewerPresented = false

    // Services
    let reverser = PromptReverser()
    var providerRegistry = ProviderRegistry()
    var encryptionService: EncryptionService?
    var windowDelegate = FloatingWindowDelegate()
    let textInputCommandRouter = TextInputCommandRouter()
    let logService = LogService()

    // Computed
    var selectedProviderConfig: ProviderConfig? {
        providers.first { $0.id == selectedProviderID }
    }

    func displayName(for providerID: String) -> String {
        providerRegistry.provider(for: providerID)?.displayName ?? providerID.capitalized
    }

    func baseURL(for providerID: String) -> String {
        if let config = providers.first(where: { $0.id == providerID }), !config.baseURL.isEmpty {
            return config.baseURL
        }
        return providerRegistry.provider(for: providerID)?.baseURL ?? ""
    }

    func fetchModels(for providerID: String) async -> [String] {
        guard let config = providers.first(where: { $0.id == providerID }),
              !config.apiKey.isEmpty else { return [] }

        let chatURL = baseURL(for: providerID)
        guard !chatURL.isEmpty,
              let modelsURL = URL(string: chatURL.replacingOccurrences(of: "/chat/completions", with: "/models")) else {
            return []
        }

        var request = URLRequest(url: modelsURL)
        request.setValue("Bearer \(config.apiKey)", forHTTPHeaderField: "authorization")
        request.timeoutInterval = 15

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode),
                  let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let models = json["data"] as? [[String: Any]] else {
                return []
            }
            return models.compactMap { $0["id"] as? String }.sorted()
        } catch {
            return []
        }
    }

    // MARK: - Config persistence

    var configDirectoryURL: URL {
        let base = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".prompt-tool")
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        return base
    }

    private var configURL: URL {
        configDirectoryURL.appendingPathComponent("config.encrypted")
    }

    func loadConfig() {
        guard let svc = encryptionService else { return }

        if svc.isNewKey {
            logService.info("密钥已重置，配置需重新输入")
            return
        }

        do {
            providers = try svc.loadConfigs(from: configURL)
            ensureDefaultProviders()
            logService.info("已加载配置")
        } catch {
            logService.error("配置加载失败: \(error.localizedDescription)")
            providers = []
            ensureDefaultProviders()
        }
    }

    func saveConfig() {
        guard let svc = encryptionService else { return }
        try? svc.saveConfigs(providers, to: configURL)
        logService.info("配置已保存")
    }

    private func ensureDefaultProviders() {
        let defaults: [(String, String)] = [
            ("ofox", "anthropic/claude-sonnet-4-6"),
            ("aihubmix", "gpt-5.4"),
            ("siliconflow", "Qwen/Qwen2.5-VL-32B-Instruct"),
            ("bailian", "qwen-vl-max"),
            ("deepseek", "deepseek-v4-pro"),
            ("custom", ""),
        ]
        let validIDs = Set(defaults.map { $0.0 })
        // 移除已废弃的 provider
        providers.removeAll { !validIDs.contains($0.id) }
        // 添加缺失的 provider
        for (id, model) in defaults {
            if !providers.contains(where: { $0.id == id }) {
                var config = ProviderConfig()
                config.id = id
                config.model = model
                providers.append(config)
            }
        }
    }

    // MARK: - Reverse

    func reverse() async {
        guard let imageData = droppedImageData,
              let config = selectedProviderConfig, config.enabled else { return }

        isAnalyzing = true
        errorMessage = nil
        defer { isAnalyzing = false }

        guard let provider = providerRegistry.provider(for: selectedProviderID) else {
            errorMessage = "未找到该模型提供商"
            return
        }
        guard !config.apiKey.isEmpty else {
            errorMessage = "\(selectedProviderID) 的 API Key 未配置"
            isSettingsPresented = true
            return
        }

        do {
            let result = try await reverser.reverse(
                imageData: imageData,
                provider: provider,
                config: config
            )
            currentResult = result
            let hash = (imageData as NSData).description.prefix(16).description
            history.save(result, imageHash: hash)
            logService.success("\(displayName(for: selectedProviderID)) / \(config.model.isEmpty ? provider.defaultModel : config.model) — 反推成功")
        } catch {
            errorMessage = error.localizedDescription
            logService.error("\(displayName(for: selectedProviderID)) — \(error.localizedDescription)")
        }
    }

    func copyPrompt() {
        guard let result = currentResult else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(result.prompt, forType: .string)
    }

    func handlePaste() {
        guard let items = NSPasteboard.general.pasteboardItems else { return }
        for item in items {
            if let data = item.data(forType: .tiff),
               let image = NSImage(data: data) {
                droppedImage = image
                droppedImageData = data
                Task { await reverse() }
                return
            }
            if let data = item.data(forType: .png) {
                droppedImage = NSImage(data: data)
                droppedImageData = data
                Task { await reverse() }
                return
            }
        }
    }

    func loadHistoryEntry(_ entry: HistoryEntry) {
        currentResult = entry.result
        droppedImage = nil
        droppedImageData = nil
    }
}
