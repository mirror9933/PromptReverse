import Foundation

struct HistoryEntry: Codable, Identifiable, Equatable {
    let id: UUID
    let imageHash: String
    let result: ReverseResult
    let createdAt: Date
}
