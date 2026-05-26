import SwiftUI

struct ResultView: View {
    @Environment(AppState.self) private var state

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                if let result = state.currentResult {
                    Text(result.modelName)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                } else {
                    Text("等待分析")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(Color(nsColor: .controlBackgroundColor).opacity(0.45))

            Divider()

            if let result = state.currentResult {
                ScrollView {
                    Text(result.prompt)
                        .textSelection(.enabled)
                        .font(.system(size: 13, design: .monospaced))
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                }
                .frame(minHeight: 116)

                Divider()

                HStack {
                    Button(action: state.copyPrompt) {
                        Label("复制提示词", systemImage: "doc.on.doc")
                    }
                    .buttonStyle(.borderless)
                    .font(.caption)

                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
            } else if let error = state.errorMessage {
                VStack(spacing: 10) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.title2)
                        .foregroundStyle(.orange)
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 14)
                    Button("重试") {
                        Task { await state.reverse() }
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                }
                .padding(.vertical, 34)
                .frame(maxWidth: .infinity)
            } else {
                VStack(spacing: 6) {
                    Image(systemName: "sparkles")
                        .font(.title2)
                        .foregroundStyle(.secondary.opacity(0.4))
                    Text("拖入图片开始反推提示词")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 38)
                .frame(maxWidth: .infinity, minHeight: 124)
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
