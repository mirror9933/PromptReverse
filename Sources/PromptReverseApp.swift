import SwiftUI

@main
struct PromptReverseApp: App {
    @State private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(appState)
                .onAppear { setupApp() }
        }
        .windowResizability(.contentMinSize)
    }

    private func setupApp() {
        do {
            appState.encryptionService = try EncryptionService()
        } catch {
            appState.errorMessage = "加密服务初始化失败: \(error.localizedDescription)"
            appState.logService.error("加密服务初始化失败: \(error.localizedDescription)")
            return
        }

        appState.providerRegistry.register(ProviderPresets.ofox)       // OfoxAI
        appState.providerRegistry.register(ProviderPresets.aihubmix)   // AIHubMix
        appState.providerRegistry.register(ProviderPresets.siliconflow) // SiliconFlow
        appState.providerRegistry.register(ProviderPresets.bailian)     // 阿里百炼
        appState.providerRegistry.register(DeepSeekProvider())         // DeepSeek
        appState.providerRegistry.register(ProviderPresets.custom)     // 自定义 OpenAI 兼容接口

        appState.loadConfig()
        appState.textInputCommandRouter.install()
        appState.logService.info("应用启动完成")

        DispatchQueue.main.async {
            guard let window = NSApp.windows.first else { return }
            FloatingWindowConfig.configure(window)
            window.delegate = appState.windowDelegate
        }
    }
}
