import Foundation
import Combine

@MainActor
public final class PluginStore: ObservableObject {
    @Published public private(set) var plugins: [RedGramPlugin] = []

    private let fileManager = FileManager.default

    public init() {
        restoreInstalledPlugins()
    }

    public func install(data: Data) throws {
        let package = try RedGramPluginPackage.decode(data)
        guard !plugins.contains(where: { $0.id == package.manifest.id }) else {
            throw PluginError.duplicatePlugin
        }

        do {
            let directory = try pluginDirectory()
            let destination = directory.appendingPathComponent(package.manifest.id + ".plugin")
            try data.write(to: destination, options: .atomic)
            register(package.manifest)
        } catch let error as PluginError {
            throw error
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

    private func pluginDirectory() throws -> URL {
        let root = try fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let directory = root.appendingPathComponent("RedGram/Plugins", isDirectory: true)
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }

    private func restoreInstalledPlugins() {
        guard let directory = try? pluginDirectory(),
              let files = try? fileManager.contentsOfDirectory(
                at: directory,
                includingPropertiesForKeys: nil
              ) else { return }

        for file in files where file.pathExtension == "plugin" {
            guard let data = try? Data(contentsOf: file),
                  let package = try? RedGramPluginPackage.decode(data) else { continue }
            register(package.manifest)
        }
    }
}
