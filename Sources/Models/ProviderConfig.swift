import Foundation

struct ProviderConfig: Codable, Equatable, Identifiable {
    var id: String = ""
    var apiKey: String = ""
    var baseURL: String = ""
    var model: String = ""
    var systemPrompt: String = ""
    var enabled: Bool = true
}
