import Foundation
import Combine

@MainActor
public final class PluginStore: ObservableObject {
    @Published public private(set) var plugins: [RedGramPlugin] = []
    @Published public private(set) var lastError: String?

    private let fileManager = FileManager.default
    private let runtime = PluginRuntime()

    public init() {
        restoreInstalledPlugins()
    }

    public func install(data: Data) throws {
        let package = try RedGramPluginPackage.decode(data)
        guard !plugins.contains(where: { $0.id == package.manifest.id }) else {
            throw PluginError.duplicatePlugin
        }

        let directory = try pluginDirectory()
        let destination = directory.appendingPathComponent(package.manifest.id + ".plugin")
        do {
            try data.write(to: destination, options: .atomic)
            if package.manifest.isEnabled {
                try activate(package)
            }
            register(package.manifest)
        } catch {
            runtime.unload(pluginID: package.manifest.id)
            try? fileManager.removeItem(at: destination)
            throw error
        }
    }

    public func register(_ plugin: RedGramPlugin) {
        guard !plugins.contains(where: { $0.id == plugin.id }) else { return }
        plugins.append(plugin)
    }

    public func setEnabled(_ enabled: Bool, for id: String) {
        guard let index = plugins.firstIndex(where: { $0.id == id }),
              plugins[index].isEnabled != enabled else { return }

        do {
            let file = try pluginFile(for: id)
            let data = try Data(contentsOf: file)
            let package = try RedGramPluginPackage.decode(data)
            let updatedManifest = RedGramPlugin(
                id: package.manifest.id,
                name: package.manifest.name,
                version: package.manifest.version,
                description: package.manifest.description,
                isEnabled: enabled
            )
            let updatedPackage = RedGramPluginPackage(manifest: updatedManifest, source: package.source)

            if enabled {
                try activate(updatedPackage)
            } else {
                try runtime.stop(pluginID: id)
                runtime.unload(pluginID: id)
            }

            let encoded = try JSONEncoder().encode(updatedPackage)
            try encoded.write(to: file, options: .atomic)
            plugins[index].isEnabled = enabled
            lastError = nil
        } catch {
            if enabled {
                runtime.unload(pluginID: id)
            } else if let file = try? pluginFile(for: id),
                      let data = try? Data(contentsOf: file),
                      let package = try? RedGramPluginPackage.decode(data) {
                try? activate(package)
            }
            lastError = error.localizedDescription
            NSLog("RedGram plugin toggle failed: %@", error.localizedDescription)
        }
    }

    private func activate(_ package: RedGramPluginPackage) throws {
        runtime.unload(pluginID: package.manifest.id)
        try runtime.load(pluginID: package.manifest.id, source: package.source)
        do {
            try runtime.start(pluginID: package.manifest.id)
        } catch {
            runtime.unload(pluginID: package.manifest.id)
            throw error
        }
    }

    private func pluginFile(for id: String) throws -> URL {
        try pluginDirectory().appendingPathComponent(id + ".plugin")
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
            if package.manifest.isEnabled {
                do {
                    try activate(package)
                } catch {
                    let disabledManifest = RedGramPlugin(
                        id: package.manifest.id,
                        name: package.manifest.name,
                        version: package.manifest.version,
                        description: package.manifest.description,
                        isEnabled: false
                    )
                    if let index = plugins.firstIndex(where: { $0.id == package.manifest.id }) {
                        plugins[index].isEnabled = false
                    }
                    let disabledPackage = RedGramPluginPackage(manifest: disabledManifest, source: package.source)
                    if let encoded = try? JSONEncoder().encode(disabledPackage) {
                        try? encoded.write(to: file, options: .atomic)
                    }
                    lastError = "Не удалось запустить «\(package.manifest.name)»: \(error.localizedDescription)"
                    NSLog("RedGram plugin restore failed: %@", error.localizedDescription)
                }
            }
        }
    }
}
