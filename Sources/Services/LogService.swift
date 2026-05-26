import Foundation
import SwiftUI

enum LogLevel: String, CaseIterable, Codable {
    case info = "信息"
    case success = "成功"
    case error = "错误"

    var color: Color {
        switch self {
        case .info: return .blue
        case .success: return .green
        case .error: return .red
        }
    }

    var icon: String {
        switch self {
        case .info: return "info.circle"
        case .success: return "checkmark.circle"
        case .error: return "exclamationmark.circle"
        }
    }
}

struct LogEntry: Identifiable, Codable {
    let id: UUID
    let timestamp: Date
    let level: LogLevel
    let message: String
}

@Observable
final class LogService {
    static let maxEntries = 500

    var entries: [LogEntry] = []

    func log(_ message: String, level: LogLevel = .info) {
        let entry = LogEntry(
            id: UUID(),
            timestamp: Date(),
            level: level,
            message: message
        )
        entries.insert(entry, at: 0)
        if entries.count > Self.maxEntries {
            entries = Array(entries.prefix(Self.maxEntries))
        }
    }

    func info(_ message: String)  { log(message, level: .info) }
    func success(_ message: String) { log(message, level: .success) }
    func error(_ message: String)  { log(message, level: .error) }

    func clear() {
        entries.removeAll()
    }
}
