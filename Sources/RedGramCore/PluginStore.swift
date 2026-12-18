import Foundation
import Combine

@MainActor
public final class PluginStore: ObservableObject {
    @Published public private(set) var plugins: [RedGramPlugin] = []

    private let fileManager = FileManager.default

    public init() {}

    public func install(data: Data) throws {
        let package = try RedGramPluginPackage.decode(data)
        guard !plugins.contains(where: { $0.id == package.manifest.id }) else {
            throw PluginError.duplicatePlugin
        }

        do {
            let root = try fileManager.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            )
            let directory = root.appendingPathComponent("RedGram/Plugins", isDirectory: true)
            try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
            let destination = directory.appendingPathComponent(package.manifest.id + ".plugin")
            try data.write(to: destination, options: .atomic)
            register(package.manifest)
        } catch {
            throw PluginError.couldNotSave
        }
    }

    public func register(_ plugin: RedGramPlugin) {
        guard !plugins.contains(where: { $0.id == plugin.id }) else { return }
        plugins.append(plugin)
    }

    public func setEnabled(_ enabled: Bool, for id: String) {
        guard let index = plugins.firstIndex(where: { $0.id == id }) else { return }
        plugins[index].isEnabled = enabled
    }
}
