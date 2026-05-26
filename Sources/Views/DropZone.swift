import SwiftUI
import UniformTypeIdentifiers

struct DropZone: View {
    @Environment(AppState.self) private var state
    @State private var isTargeted = false

    var body: some View {
        VStack(spacing: 10) {
            if state.isAnalyzing {
                Image(systemName: "sparkles")
                    .font(.system(size: 24))
                    .foregroundStyle(.secondary.opacity(0.55))
                ProgressView()
                    .scaleEffect(0.9)
                Text("正在分析...")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else if let image = state.droppedImage {
                // 已选择图片预览
                Image(nsImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: 160, maxHeight: 100)
                    .cornerRadius(8)

                HStack(spacing: 12) {
                    Button {
                        openFilePicker()
                    } label: {
                        Label("更换图片", systemImage: "arrow.triangle.2.circlepath")
                            .font(.caption)
                    }
                    .buttonStyle(.borderless)

                    Button {
                        state.droppedImage = nil
                        state.droppedImageData = nil
                        state.currentResult = nil
                        state.errorMessage = nil
                    } label: {
                        Label("清除", systemImage: "trash")
                            .font(.caption)
                    }
                    .buttonStyle(.borderless)
                }
            } else {
                // 空状态 — 上传入口
                Image(systemName: "photo.badge.plus")
                    .font(.system(size: 30))
                    .foregroundStyle(.secondary.opacity(0.6))

                Text("拖拽图片到此处")
                    .font(.callout)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)

                HStack(spacing: 10) {
                    Button {
                        openFilePicker()
                    } label: {
                        Label("上传图片", systemImage: "folder")
                            .font(.caption)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)

                    Button {
                        state.handlePaste()
                    } label: {
                        Label("粘贴图片", systemImage: "doc.on.clipboard")
                            .font(.caption)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 154)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(
                    style: StrokeStyle(lineWidth: 1.5, dash: [6, 4])
                )
                .foregroundStyle(isTargeted ? Color.accentColor : Color.secondary.opacity(0.25))
        )
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isTargeted ? Color.accentColor.opacity(0.08) : Color(nsColor: .textBackgroundColor))
        )
        .onDrop(of: [.image, .fileURL], isTargeted: $isTargeted) { providers in
            handleDrop(providers: providers)
            return true
        }
        .onPasteCommand(of: [.image, .png, .tiff]) { _ in
            state.handlePaste()
        }
    }

    private func handleDrop(providers: [NSItemProvider]) {
        guard !state.isAnalyzing else { return }
        for provider in providers {
            if provider.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) {
                provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, _ in
                    guard let data = item as? Data,
                          let url = URL(dataRepresentation: data, relativeTo: nil) else { return }
                    if let imageData = try? Data(contentsOf: url),
                       let image = NSImage(data: imageData) {
                        DispatchQueue.main.async {
                            state.droppedImage = image
                            state.droppedImageData = imageData
                            Task { await state.reverse() }
                        }
                    }
                }
            } else if provider.canLoadObject(ofClass: NSImage.self) {
                provider.loadObject(ofClass: NSImage.self) { image, _ in
                    guard let nsImage = image as? NSImage else { return }
                    let data = nsImage.tiffRepresentation
                    DispatchQueue.main.async {
                        state.droppedImage = nsImage
                        state.droppedImageData = data
                        Task { await state.reverse() }
                    }
                }
            }
        }
    }

    private func openFilePicker() {
        guard !state.isAnalyzing else { return }
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.png, .jpeg, .gif, .webP, .bmp, .tiff]
        panel.allowsMultipleSelection = false
        panel.begin { response in
            guard response == .OK, let url = panel.url,
                  let data = try? Data(contentsOf: url),
                  let image = NSImage(data: data) else { return }
            state.droppedImage = image
            state.droppedImageData = data
            Task { await state.reverse() }
        }
    }
}
