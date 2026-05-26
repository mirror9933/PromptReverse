import SwiftUI

struct ContentView: View {
    @Environment(AppState.self) private var state

    var body: some View {
        ZStack {
            Color(nsColor: .windowBackgroundColor)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                MainToolbar()

                Divider()

                ScrollView {
                    VStack(spacing: 12) {
                        DropZone()
                        ResultView()
                        HistoryDrawer()
                    }
                    .padding(12)
                }

                Divider()

                MainStatusBar()
            }
        }
        .toast(message: state.errorMessage, isError: true)
        .sheet(isPresented: Binding(get: { state.isSettingsPresented }, set: { state.isSettingsPresented = $0 })) {
            SettingsSheet()
        }
    }
}

private struct MainToolbar: View {
    @Environment(AppState.self) private var state

    var body: some View {
        HStack(spacing: 10) {
            LogoView()
                .frame(width: 28, height: 28)

            VStack(alignment: .leading, spacing: 1) {
                Text("提示词反推")
                    .font(.system(size: 13, weight: .semibold))
                Text("Drop image · Reverse prompt")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Picker("Provider", selection: Binding(get: { state.selectedProviderID }, set: { state.selectedProviderID = $0 })) {
                ForEach(state.providers.filter(\.enabled)) { config in
                    Text(state.displayName(for: config.id)).tag(config.id)
                }
            }
            .pickerStyle(.menu)
            .labelsHidden()
            .frame(maxWidth: 140)

            Button {
                state.isSettingsPresented = true
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 13, weight: .medium))
                    .frame(width: 28, height: 28)
            }
            .buttonStyle(.plain)
            .help("设置")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.45))
    }
}

private struct MainStatusBar: View {
    @Environment(AppState.self) private var state

    var body: some View {
        HStack {
            Text("本地运行 · 配置已加密")
            Spacer()
            Text(statusText)
        }
        .font(.caption2)
        .foregroundStyle(.secondary)
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.45))
    }

    private var statusText: String {
        if state.isAnalyzing { return "Analyzing" }
        if state.currentResult != nil { return "Ready" }
        if state.errorMessage != nil { return "Needs attention" }
        return "Waiting"
    }
}
