import Foundation
import Combine

@MainActor
public final class PluginStore: ObservableObject {
    @Published public private(set) var plugins: [SilentGramPlugin] = []
    @Published public private(set) var lastError: String?

    private let fileManager = FileManager.default
    private let runtime = PluginRuntime()

    public init() {
        restoreInstalledPlugins()
    }

    public func install(data: Data) throws {
        let package = try SilentGramPluginPackage.decode(data)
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

    public func register(_ plugin: SilentGramPlugin) {
        guard !plugins.contains(where: { $0.id == plugin.id }) else { return }
        plugins.append(plugin)
    }

    public func setEnabled(_ enabled: Bool, for id: String) {
        guard let index = plugins.firstIndex(where: { $0.id == id }),
              plugins[index].isEnabled != enabled else { return }

        do {
            let file = try pluginFile(for: id)
            let data = try Data(contentsOf: file)
            let package = try SilentGramPluginPackage.decode(data)
            let updatedManifest = SilentGramPlugin(
                id: package.manifest.id,
                name: package.manifest.name,
                version: package.manifest.version,
                description: package.manifest.description,
                isEnabled: enabled,
                settings: package.manifest.settings,
                settingValues: package.manifest.settingValues
            )
            let updatedPackage = SilentGramPluginPackage(manifest: updatedManifest, source: package.source)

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
                      let package = try? SilentGramPluginPackage.decode(data) {
                try? activate(package)
            }
            lastError = error.localizedDescription
            NSLog("SilentGram plugin toggle failed: %@", error.localizedDescription)
        }
    }

    public func removePlugin(with id: String) throws {
        guard let index = plugins.firstIndex(where: { $0.id == id }) else { return }

        let file = try pluginFile(for: id)
        let data = try Data(contentsOf: file)
        let package = try SilentGramPluginPackage.decode(data)

        do {
            if package.manifest.isEnabled {
                try runtime.stop(pluginID: id)
            }
            try fileManager.removeItem(at: file)
            runtime.unload(pluginID: id)
            plugins.remove(at: index)
            lastError = nil
        } catch {
            if package.manifest.isEnabled {
                try? activate(package)
            }
            throw error
        }
    }

    public func settingValue(for pluginID: String, key: String) -> String {
        guard let plugin = plugins.first(where: { $0.id == pluginID }),
              let definition = plugin.settings.first(where: { $0.id == key }) else { return "" }
        return plugin.settingValues[key] ?? definition.defaultValue
    }

    public func setSettingValue(_ value: String, for pluginID: String, key: String) {
        guard let index = plugins.firstIndex(where: { $0.id == pluginID }),
              plugins[index].settings.contains(where: { $0.id == key }) else { return }

        do {
            let file = try pluginFile(for: pluginID)
            let data = try Data(contentsOf: file)
            let package = try SilentGramPluginPackage.decode(data)
            var values = package.manifest.settingValues
            values[key] = value
            let manifest = SilentGramPlugin(
                id: package.manifest.id,
                name: package.manifest.name,
                version: package.manifest.version,
                description: package.manifest.description,
                isEnabled: package.manifest.isEnabled,
                settings: package.manifest.settings,
                settingValues: values
            )
            let updated = SilentGramPluginPackage(manifest: manifest, source: package.source)
            let encoded = try JSONEncoder().encode(updated)
            try encoded.write(to: file, options: .atomic)
            plugins[index].settingValues = values
            if plugins[index].isEnabled {
                try runtime.updateSettings(pluginID: pluginID, settings: resolvedSettings(for: plugins[index]))
            }
            lastError = nil
        } catch {
            lastError = error.localizedDescription
            NSLog("SilentGram plugin setting save failed: %@", error.localizedDescription)
        }
    }

    private func resolvedSettings(for plugin: SilentGramPlugin) -> [String: String] {
        var values = plugin.settingValues
        for setting in plugin.settings where values[setting.id] == nil {
            values[setting.id] = setting.defaultValue
        }
        return values
    }

    private func activate(_ package: SilentGramPluginPackage) throws {
        runtime.unload(pluginID: package.manifest.id)
        try runtime.load(
            pluginID: package.manifest.id,
            source: package.source,
            settings: resolvedSettings(for: package.manifest)
        )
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
        let directory = root.appendingPathComponent("SilentGram/Plugins", isDirectory: true)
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
                  let package = try? SilentGramPluginPackage.decode(data) else { continue }
            register(package.manifest)
            if package.manifest.isEnabled {
                do {
                    try activate(package)
                } catch {
                    let disabledManifest = SilentGramPlugin(
                        id: package.manifest.id,
                        name: package.manifest.name,
                        version: package.manifest.version,
                        description: package.manifest.description,
                        isEnabled: false,
                        settings: package.manifest.settings,
                        settingValues: package.manifest.settingValues
                    )
                    if let index = plugins.firstIndex(where: { $0.id == package.manifest.id }) {
                        plugins[index].isEnabled = false
                    }
                    let disabledPackage = SilentGramPluginPackage(manifest: disabledManifest, source: package.source)
                    if let encoded = try? JSONEncoder().encode(disabledPackage) {
                        try? encoded.write(to: file, options: .atomic)
                    }
                    lastError = "Не удалось запустить «\(package.manifest.name)»: \(error.localizedDescription)"
                    NSLog("SilentGram plugin restore failed: %@", error.localizedDescription)
                }
            }
        }
    }
}
