import AppKit
import SwiftUI

enum TestStatus: Equatable {
    case idle
    case loading
    case success(ms: Int)
    case failure(String)
}

struct SettingsSheet: View {
    @Environment(AppState.self) private var state
    @Environment(\.dismiss) private var dismiss

    @State private var localProviders: [ProviderConfig] = []
    @State private var selectedConfigID: String = ""
    @State private var fetchedModels: [String] = []
    @State private var isFetchingModels = false
    @State private var testStatus: TestStatus = .idle

    private var selectedIndex: Int? {
        localProviders.firstIndex(where: { $0.id == selectedConfigID })
    }

    private var selectedMetadata: ProviderMetadata? {
        ProviderMetadataStore.metadata(for: selectedConfigID)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ProviderSidebar(
                    providers: localProviders,
                    selectedProviderID: $selectedConfigID
                )
                Divider()
                detailContent
            }
            Divider()
            footer
        }
        .frame(width: 720, height: 520)
        .background(.ultraThinMaterial)
        .sheet(isPresented: Binding(get: { state.isLogViewerPresented }, set: { state.isLogViewerPresented = $0 })) {
            LogViewer()
        }
        .background(SetWindowFloating())
        .onAppear {
            NSApp.activate(ignoringOtherApps: true)
            localProviders = state.providers
            selectedConfigID = state.selectedProviderID
        }
        .onChange(of: selectedConfigID) { _, _ in
            fetchedModels = []
            testStatus = .idle
        }
    }

    @ViewBuilder
    private var detailContent: some View {
        if let index = selectedIndex,
           let metadata = selectedMetadata {
            ProviderDetailView(
                config: $localProviders[index],
                metadata: metadata,
                fetchedModels: $fetchedModels,
                isFetchingModels: $isFetchingModels,
                testStatus: $testStatus,
                fetchModels: { Task { await fetchModels() } },
                testConnection: { Task { await testConnection() } },
                openDocs: { openDocumentation(metadata) }
            )
        } else {
            VStack(spacing: 12) {
                Image(systemName: "gearshape")
                    .font(.largeTitle)
                    .foregroundStyle(.secondary)
                Text("选择一个模型服务")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                Button {
                    state.isLogViewerPresented = true
                } label: {
                    Label("软件运行日志", systemImage: "terminal")
                        .font(.caption)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var footer: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 4) {
                    Text(state.configDirectoryURL.path)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Button {
                        NSWorkspace.shared.activateFileViewerSelecting([state.configDirectoryURL.appendingPathComponent("config.encrypted")])
                    } label: {
                        Image(systemName: "folder")
                            .font(.caption2)
                    }
                    .buttonStyle(.plain)
                    .help("在 Finder 中显示")
                }
            }
            Spacer()
            Button("取消") {
                dismiss()
            }
            Button("保存") {
                state.providers = localProviders
                state.saveConfig()
                dismiss()
            }
            .keyboardShortcut(.defaultAction)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.thinMaterial)
    }

    private func openDocumentation(_ metadata: ProviderMetadata) {
        guard let docsURL = metadata.docsURL else { return }
        NSWorkspace.shared.open(docsURL)
    }

    private func testConnection() async {
        guard let index = selectedIndex,
              let metadata = selectedMetadata else { return }

        let config = localProviders[index]
        let chatURL = config.baseURL.isEmpty ? metadata.defaultBaseURL : config.baseURL
        let model = config.model.isEmpty ? metadata.defaultModel : config.model

        guard !chatURL.isEmpty, let url = URL(string: chatURL) else {
            testStatus = .failure("无效的请求地址")
            return
        }
        guard !config.apiKey.isEmpty else {
            testStatus = .failure("API Key 未填写")
            return
        }

        testStatus = .loading
        let start = CFAbsoluteTimeGetCurrent()

        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "content-type")
            request.setValue("Bearer \(config.apiKey)", forHTTPHeaderField: "authorization")
            request.timeoutInterval = 15

            let body: [String: Any] = [
                "model": model,
                "max_tokens": 1,
                "messages": [["role": "user", "content": "hi"]]
            ]
            request.httpBody = try JSONSerialization.data(withJSONObject: body)

            let (data, response) = try await URLSession.shared.data(for: request)
            let ms = Int((CFAbsoluteTimeGetCurrent() - start) * 1000)

            guard let httpResponse = response as? HTTPURLResponse else {
                testStatus = .failure("无 HTTP 响应")
                return
            }
            guard (200...299).contains(httpResponse.statusCode) else {
                let bodyStr = String(data: data, encoding: .utf8)?.prefix(120) ?? ""
                testStatus = .failure("HTTP \(httpResponse.statusCode): \(bodyStr)")
                return
            }
            testStatus = .success(ms: ms)
        } catch {
            testStatus = .failure(error.localizedDescription)
        }
    }

    private func fetchModels() async {
        guard let index = selectedIndex,
              let metadata = selectedMetadata,
              metadata.supportsModelList else { return }

        let requestProviderID = selectedConfigID
        isFetchingModels = true
        defer { isFetchingModels = false }

        let config = localProviders[index]
        let chatURL = config.baseURL.isEmpty ? metadata.defaultBaseURL : config.baseURL

        guard !chatURL.isEmpty, !config.apiKey.isEmpty,
              let modelsURL = URL(string: chatURL.replacingOccurrences(of: "/chat/completions", with: "/models")) else {
            return
        }

        var request = URLRequest(url: modelsURL)
        request.setValue("Bearer \(config.apiKey)", forHTTPHeaderField: "authorization")
        request.timeoutInterval = 15

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode),
                  let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let models = json["data"] as? [[String: Any]] else { return }
            guard selectedConfigID == requestProviderID else { return }
            fetchedModels = models.compactMap { $0["id"] as? String }.sorted()
        } catch {}
    }
}

private struct ProviderSidebar: View {
    @Environment(AppState.self) private var state
    let providers: [ProviderConfig]
    @Binding var selectedProviderID: String

    private var availableMetadata: [ProviderMetadata] {
        ProviderMetadataStore.all.filter { metadata in
            providers.contains { $0.id == metadata.id }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 3) {
                Text("模型服务")
                    .font(.headline)
                Text("选择用于反推提示词的模型服务")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .padding(12)

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(ProviderCategory.allCases, id: \.self) { category in
                        let items = availableMetadata.filter { $0.category == category }
                        if !items.isEmpty {
                            ProviderCategorySection(
                                category: category,
                                metadata: items,
                                providers: providers,
                                selectedProviderID: $selectedProviderID
                            )
                        }
                    }
                }
                .padding(.horizontal, 10)
                .padding(.bottom, 12)
            }

            Divider()

            Button {
                state.isLogViewerPresented = true
            } label: {
                HStack {
                    Image(systemName: "terminal")
                        .font(.caption2)
                    Text("软件运行日志")
                        .font(.caption2)
                    Spacer()
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .frame(width: 175)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.55))
    }
}

private struct ProviderCategorySection: View {
    let category: ProviderCategory
    let metadata: [ProviderMetadata]
    let providers: [ProviderConfig]
    @Binding var selectedProviderID: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(category.title)
                .font(.caption2)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .padding(.horizontal, 6)

            ForEach(metadata) { item in
                if let config = providers.first(where: { $0.id == item.id }) {
                    ProviderRow(
                        metadata: item,
                        config: config,
                        isSelected: selectedProviderID == item.id
                    ) {
                        selectedProviderID = item.id
                    }
                }
            }
        }
    }
}

private struct ProviderRow: View {
    let metadata: ProviderMetadata
    let config: ProviderConfig
    let isSelected: Bool
    let action: () -> Void

    private var statusColor: Color {
        if !config.enabled { return .secondary }
        if config.apiKey.isEmpty { return .orange }
        if metadata.warnings.contains(.textOnly) { return .red }
        return .green
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Circle()
                    .fill(statusColor)
                    .frame(width: 6, height: 6)
                Text(metadata.displayName)
                    .font(.system(size: 12))
                    .fontWeight(.medium)
                if metadata.id == "custom" {
                    Text(metadata.shortDescription)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Spacer()
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 7)
            .background(isSelected ? Color.accentColor.opacity(0.16) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
    }
}

private struct ProviderDetailView: View {
    @Binding var config: ProviderConfig
    let metadata: ProviderMetadata
    @Binding var fetchedModels: [String]
    @Binding var isFetchingModels: Bool
    @Binding var testStatus: TestStatus
    let fetchModels: () -> Void
    let testConnection: () -> Void
    let openDocs: () -> Void

    private var validationMessages: [ProviderValidationMessage] {
        ProviderValidator.validate(config: config, metadata: metadata)
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            ScrollView {
                HStack(alignment: .top, spacing: 16) {
                    VStack(spacing: 16) {
                        ProviderConnectionSection(
                            config: $config,
                            metadata: metadata,
                            fetchedModels: $fetchedModels,
                            isFetchingModels: $isFetchingModels,
                            fetchModels: fetchModels
                        )
                        ProviderPromptSection(config: $config)
                    }
                    .frame(maxWidth: .infinity)

                    VStack(spacing: 12) {
                        ProviderRulesPanel(metadata: metadata)
                        ProviderStatusPanel(messages: validationMessages)
                        ProviderTestPanel(
                            testStatus: $testStatus,
                            testConnection: testConnection
                        )
                        Button {
                            openDocs()
                        } label: {
                            Label("打开官方文档", systemImage: "safari")
                                .frame(maxWidth: .infinity)
                        }
                        .disabled(metadata.docsURL == nil)
                    }
                    .frame(width: 180)
                }
                .padding(16)
            }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(metadata.displayName)
                    .font(.title3)
                    .fontWeight(.semibold)
                Text(metadata.shortDescription)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Toggle("启用", isOn: $config.enabled)
                .toggleStyle(.switch)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

private struct ProviderConnectionSection: View {
    @Binding var config: ProviderConfig
    let metadata: ProviderMetadata
    @Binding var fetchedModels: [String]
    @Binding var isFetchingModels: Bool
    let fetchModels: () -> Void

    var body: some View {
        SettingsCard(title: "连接") {
            LabeledContent("API Key") {
                SafeTextField(text: $config.apiKey, isSecure: true)
                    .frame(maxWidth: .infinity)
            }

            LabeledContent("请求地址") {
                HStack(spacing: 4) {
                    SafeTextField(
                        placeholder: metadata.defaultBaseURL.isEmpty ? "请输入 OpenAI 兼容接口地址" : metadata.defaultBaseURL,
                        text: $config.baseURL
                    )
                    .frame(maxWidth: .infinity)
                    Button("默认") {
                        config.baseURL = ""
                    }
                    .controlSize(.small)
                    .disabled(metadata.defaultBaseURL.isEmpty)
                }
            }

            LabeledContent("模型") {
                HStack(spacing: 4) {
                    if fetchedModels.isEmpty {
                        SafeTextField(placeholder: metadata.defaultModel, text: $config.model)
                            .frame(maxWidth: .infinity)
                    } else {
                        Picker("", selection: $config.model) {
                            ForEach(fetchedModels, id: \.self) { model in
                                Text(model).tag(model)
                            }
                        }
                        .pickerStyle(.menu)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    Button {
                        if fetchedModels.isEmpty {
                            fetchModels()
                        } else {
                            fetchedModels = []
                        }
                    } label: {
                        if isFetchingModels {
                            ProgressView()
                                .scaleEffect(0.7)
                                .frame(width: 16, height: 16)
                        } else {
                            Image(systemName: fetchedModels.isEmpty ? "arrow.down.circle" : "xmark.circle")
                        }
                    }
                    .buttonStyle(.plain)
                    .disabled(isFetchingModels || !metadata.supportsModelList)
                    .help(metadata.supportsModelList ? "拉取模型列表" : "该 Provider 不支持通用模型列表拉取")
                }
            }
        }
    }
}

private struct ProviderPromptSection: View {
    @Binding var config: ProviderConfig

    var body: some View {
        SettingsCard(title: "系统提示词") {
            TextEditor(text: $config.systemPrompt)
                .font(.system(size: 11, design: .monospaced))
                .frame(minHeight: 110)
                .overlay(
                    RoundedRectangle(cornerRadius: 7)
                        .stroke(Color.secondary.opacity(0.18))
                )

            HStack {
                if config.systemPrompt.isEmpty {
                    Label("留空时使用内置默认提示词", systemImage: "info.circle")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                } else {
                    Label("已自定义", systemImage: "checkmark.circle")
                        .font(.caption2)
                        .foregroundStyle(.green)
                    Button("清除") {
                        config.systemPrompt = ""
                    }
                    .buttonStyle(.plain)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                }
            }
        }
    }
}

private struct ProviderTestPanel: View {
    @Binding var testStatus: TestStatus
    let testConnection: () -> Void

    var body: some View {
        SettingsCard(title: "测试连接") {
            Button {
                testConnection()
            } label: {
                Label("测试连接", systemImage: "network")
                    .font(.caption)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .disabled(testStatus == .loading)

            switch testStatus {
            case .idle:
                EmptyView()
            case .loading:
                HStack(spacing: 4) {
                    ProgressView()
                        .scaleEffect(0.6)
                    Text("测试中...")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            case .success(let ms):
                HStack(spacing: 4) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                    Text("连接成功 (\(ms)ms)")
                        .font(.caption2)
                        .foregroundStyle(.green)
                }
            case .failure(let msg):
                HStack(spacing: 4) {
                    Image(systemName: "xmark.octagon.fill")
                        .foregroundStyle(.red)
                    Text(msg)
                        .font(.caption2)
                        .foregroundStyle(.red)
                        .lineLimit(3)
                }
            }
        }
    }
}

private struct ProviderRulesPanel: View {
    let metadata: ProviderMetadata

    var body: some View {
        SettingsCard(title: "规则摘要") {
            RuleRow(label: "鉴权", value: metadata.auth.label)
            RuleRow(label: "接口", value: metadata.apiStyle.label)
            RuleRow(label: "模型列表", value: metadata.modelListStrategy.label)
            RuleRow(label: "图片", value: metadata.supportsVision ? "支持" : "不推荐")
        }
    }
}

private struct ProviderStatusPanel: View {
    let messages: [ProviderValidationMessage]

    var body: some View {
        SettingsCard(title: "本地校验") {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(messages) { message in
                    HStack(alignment: .top, spacing: 6) {
                        Image(systemName: message.severity.symbolName)
                            .foregroundStyle(color(for: message.severity))
                        Text(message.text)
                            .font(.caption)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }

    private func color(for severity: ProviderValidationSeverity) -> Color {
        switch severity {
        case .success: return .green
        case .info: return .blue
        case .warning: return .orange
        case .error: return .red
        }
    }
}

private struct SettingsCard<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
            content
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(nsColor: .textBackgroundColor).opacity(0.62))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

private struct RuleRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack(alignment: .top) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.caption)
                .multilineTextAlignment(.trailing)
        }
    }
}

private struct SetWindowFloating: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async {
            guard let window = view.window else { return }
            window.level = .floating
            window.makeKey()
            NSApp.activate(ignoringOtherApps: true)
        }
        return view
    }
    func updateNSView(_ nsView: NSView, context: Context) {}
}
