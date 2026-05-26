import Foundation

@Observable
final class HistoryStore {
    static let maxEntries = 200

    private let storageURL: URL

    var entries: [HistoryEntry] = []

    init(storageURL: URL? = nil) {
        if let storageURL {
            self.storageURL = storageURL
            load()
            return
        }

        let base = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".prompt-tool")
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        self.storageURL = base.appendingPathComponent("history.json")
        load()
    }

    func save(_ result: ReverseResult, imageHash: String) {
        let entry = HistoryEntry(
            id: UUID(),
            imageHash: imageHash,
            result: result,
            createdAt: Date()
        )
        entries.insert(entry, at: 0)
        if entries.count > Self.maxEntries {
            entries = Array(entries.prefix(Self.maxEntries))
        }
        persist()
    }

    func delete(_ entry: HistoryEntry) {
        entries.removeAll { $0.id == entry.id }
        persist()
    }

    func search(query: String) -> [HistoryEntry] {
        guard !query.isEmpty else { return entries }
        return entries.filter {
            $0.result.prompt.localizedCaseInsensitiveContains(query) ||
            $0.result.modelName.localizedCaseInsensitiveContains(query)
        }
    }

    private func load() {
        guard FileManager.default.fileExists(atPath: storageURL.path),
              let data = try? Data(contentsOf: storageURL),
              let loaded = try? JSONDecoder().decode([HistoryEntry].self, from: data) else {
            entries = []
            return
        }
        entries = loaded
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(entries) else { return }
        try? data.write(to: storageURL, options: .atomic)
    }
}
