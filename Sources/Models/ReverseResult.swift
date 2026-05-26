import Foundation

struct ReverseResult: Codable, Identifiable, Equatable {
    let id: UUID
    let prompt: String
    let imageInfo: ImageInfo
    let modelName: String
    let timestamp: Date
}
