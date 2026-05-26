import AppKit
import UniformTypeIdentifiers

final class ImageAnalyzer {
    static let maxFileSize: Int = 20 * 1024 * 1024
    static let maxDimension: Int = 2048

    enum AnalyzerError: LocalizedError {
        case unsupportedFormat
        case fileTooLarge(Int)

        var errorDescription: String? {
            switch self {
            case .unsupportedFormat: return "不支持的图片格式"
            case .fileTooLarge(let size): return "文件过大 (\(ByteCountFormatter.string(fromByteCount: Int64(size), countStyle: .file)))"
            }
        }
    }

    func analyze(_ data: Data, sourceURL: URL? = nil) throws -> ImageInfo {
        guard data.count <= Self.maxFileSize else {
            throw AnalyzerError.fileTooLarge(data.count)
        }
        guard let image = NSImage(data: data) else {
            throw AnalyzerError.unsupportedFormat
        }

        let width = Int(image.representations.first?.pixelsWide ?? 0)
        let height = Int(image.representations.first?.pixelsHigh ?? 0)
        let format = detectFormat(data, url: sourceURL)
        let exif = extractEXIF(data)

        return ImageInfo(
            width: width > 0 ? width : 0,
            height: height > 0 ? height : 0,
            format: format,
            fileSize: data.count,
            exif: exif
        )
    }

    func resizeIfNeeded(_ data: Data) -> Data? {
        guard let image = NSImage(data: data) else { return nil }
        let width = Int(image.representations.first?.pixelsWide ?? 0)
        let height = Int(image.representations.first?.pixelsHigh ?? 0)

        if width <= Self.maxDimension && height <= Self.maxDimension { return nil }

        let scale = min(
            CGFloat(Self.maxDimension) / CGFloat(width),
            CGFloat(Self.maxDimension) / CGFloat(height)
        )
        let newSize = NSSize(width: CGFloat(width) * scale, height: CGFloat(height) * scale)

        let resized = NSImage(size: newSize)
        resized.lockFocus()
        image.draw(in: NSRect(origin: .zero, size: newSize),
                   from: .zero, operation: .copy, fraction: 1.0)
        resized.unlockFocus()

        guard let tiff = resized.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiff) else { return nil }
        return bitmap.representation(using: .png, properties: [:])
    }

    private func detectFormat(_ data: Data, url: URL?) -> String {
        if let url = url {
            if let uti = UTType(filenameExtension: url.pathExtension),
               let ext = uti.preferredFilenameExtension {
                return ext.lowercased()
            }
        }
        if data.count > 8 {
            let header = data.prefix(8)
            if header.starts(with: [0x89, 0x50, 0x4E, 0x47]) { return "png" }
            if header.starts(with: [0xFF, 0xD8, 0xFF]) { return "jpeg" }
            if header.starts(with: [0x47, 0x49, 0x46, 0x38]) { return "gif" }
            if header.starts(with: [0x52, 0x49, 0x46, 0x46]) { return "webp" }
        }
        return "unknown"
    }

    private func extractEXIF(_ data: Data) -> [String: String]? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [String: Any],
              let exif = properties[kCGImagePropertyExifDictionary as String] as? [String: Any] else {
            return nil
        }
        var result: [String: String] = [:]
        for (key, value) in exif {
            result[key] = "\(value)"
        }
        return result.isEmpty ? nil : result
    }
}
