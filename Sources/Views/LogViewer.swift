import SwiftUI

struct LogViewer: View {
    @Environment(AppState.self) private var state

    @State private var filter: LogLevel? = nil
    @Environment(\.dismiss) private var dismiss

    private var filteredEntries: [LogEntry] {
        guard let filter else { return state.logService.entries }
        return state.logService.entries.filter { $0.level == filter }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Button {
                    dismiss()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.caption2)
                        Text("设置")
                            .font(.subheadline)
                    }
                }
                .buttonStyle(.plain)

                Text("运行日志")
                    .font(.headline)
                    .padding(.leading, 8)
                Spacer()
                Picker("过滤", selection: $filter) {
                    Text("全部").tag(nil as LogLevel?)
                    ForEach(LogLevel.allCases, id: \.self) { level in
                        HStack {
                            Image(systemName: level.icon)
                            Text(level.rawValue)
                        }
                        .tag(level as LogLevel?)
                    }
                }
                .pickerStyle(.menu)
                .labelsHidden()
                .frame(width: 100)

                Button("清空") {
                    state.logService.clear()
                }
                .buttonStyle(.plain)
                .font(.caption)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)

            Divider()

            if filteredEntries.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "clock.badge.checkmark")
                        .font(.title)
                        .foregroundStyle(.secondary)
                    Text(state.logService.entries.isEmpty ? "暂无日志" : "无匹配的日志条目")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(filteredEntries) { entry in
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: entry.level.icon)
                                    .font(.caption)
                                    .foregroundStyle(entry.level.color)
                                    .padding(.top, 1)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(entry.message)
                                        .font(.caption)
                                        .foregroundStyle(.primary)
                                    Text(entry.timestamp, style: .time)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)

                            Divider()
                        }
                    }
                }
            }
        }
        .frame(width: 480, height: 380)
        .background(.ultraThinMaterial)
    }
}
