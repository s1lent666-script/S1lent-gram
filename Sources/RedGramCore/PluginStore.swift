import Foundation
import Combine

@MainActor
public final class PluginStore: ObservableObject {
    @Published public private(set) var plugins: [RedGramPlugin] = []

    public init() {}

    public func register(_ plugin: RedGramPlugin) {
        guard !plugins.contains(where: { $0.id == plugin.id }) else { return }
        plugins.append(plugin)
    }

    public func setEnabled(_ enabled: Bool, for id: String) {
        guard let index = plugins.firstIndex(where: { $0.id == id }) else { return }
        plugins[index].isEnabled = enabled
    }
}
