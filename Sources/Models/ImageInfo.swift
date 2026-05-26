import Foundation

struct ImageInfo: Codable, Equatable {
    let width: Int
    let height: Int
    let format: String
    let fileSize: Int
    let exif: [String: String]?

    init(width: Int, height: Int, format: String, fileSize: Int, exif: [String: String]? = nil) {
        self.width = width
        self.height = height
        self.format = format
        self.fileSize = fileSize
        self.exif = exif
    }

    var sizeDescription: String { "\(width)×\(height)" }
    var fileSizeDescription: String {
        ByteCountFormatter.string(fromByteCount: Int64(fileSize), countStyle: .file)
    }
}
