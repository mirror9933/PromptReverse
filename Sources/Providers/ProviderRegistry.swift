import Foundation

@Observable
final class ProviderRegistry {
    private var providers: [String: any LLMProvider] = [:]
    private var order: [String] = []

    var allProviders: [any LLMProvider] { order.compactMap { providers[$0] } }

    func register(_ provider: any LLMProvider) {
        providers[provider.id] = provider
        if !order.contains(provider.id) { order.append(provider.id) }
    }

    func provider(for id: String) -> (any LLMProvider)? {
        providers[id]
    }
}
