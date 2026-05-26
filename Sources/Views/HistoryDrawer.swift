import SwiftUI

struct HistoryDrawer: View {
    @Environment(AppState.self) private var state

    var body: some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.15)) {
                    state.isHistoryExpanded.toggle()
                }
            } label: {
                HStack {
                    Label("历史记录 (\(state.history.entries.count))", systemImage: "clock.arrow.circlepath")
                        .font(.caption)
                    Spacer()
                    Image(systemName: state.isHistoryExpanded ? "chevron.down" : "chevron.up")
                        .font(.caption2)
                }
                .foregroundStyle(.secondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .background(Color(nsColor: .controlBackgroundColor).opacity(0.45))

            if state.isHistoryExpanded {
                Divider()

                if state.history.entries.isEmpty {
                    Text("暂无历史记录")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 14)
                } else {
                    ScrollView {
                        VStack(spacing: 0) {
                            ForEach(state.history.entries) { entry in
                                Button {
                                    state.loadHistoryEntry(entry)
                                } label: {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(entry.result.prompt)
                                            .lineLimit(1)
                                            .font(.caption)
                                            .foregroundStyle(.primary)
                                        HStack {
                                            Text(entry.createdAt, style: .date)
                                            Text(entry.createdAt, style: .time)
                                            Text("·")
                                            Text(entry.result.modelName)
                                        }
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button("复制提示词") {
                                        NSPasteboard.general.clearContents()
                                        NSPasteboard.general.setString(entry.result.prompt, forType: .string)
                                    }
                                    Button("删除", role: .destructive) {
                                        state.history.delete(entry)
                                    }
                                }

                                Divider()
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .frame(maxHeight: 220)
                }
            }
        }
        .background(Color(nsColor: .textBackgroundColor).opacity(0.72))
        .overlay {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(Color.secondary.opacity(0.16))
        }
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}
