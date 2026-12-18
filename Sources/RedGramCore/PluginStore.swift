import Foundation
import Combine

@MainActor
public final class PluginStore: ObservableObject {
    @Published public private(set) var plugins: [S1lentGramPlugin] = []
    @Published public private(set) var lastError: String?

    private let fileManager = FileManager.default
    private let runtime = PluginRuntime()

    public init() {
        restoreInstalledPlugins()
    }

    public func install(data: Data) throws {
        let package = try S1lentGramPluginPackage.decode(data)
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

    public func register(_ plugin: S1lentGramPlugin) {
        guard !plugins.contains(where: { $0.id == plugin.id }) else { return }
        plugins.append(plugin)
    }

    public func setEnabled(_ enabled: Bool, for id: String) {
        guard let index = plugins.firstIndex(where: { $0.id == id }),
              plugins[index].isEnabled != enabled else { return }

        do {
            let file = try pluginFile(for: id)
            let data = try Data(contentsOf: file)
            let package = try S1lentGramPluginPackage.decode(data)
            let updatedManifest = S1lentGramPlugin(
                id: package.manifest.id,
                name: package.manifest.name,
                version: package.manifest.version,
                description: package.manifest.description,
                isEnabled: enabled,
                settings: package.manifest.settings,
                settingValues: package.manifest.settingValues
            )
            let updatedPackage = S1lentGramPluginPackage(manifest: updatedManifest, source: package.source)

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
                      let package = try? S1lentGramPluginPackage.decode(data) {
                try? activate(package)
            }
            lastError = error.localizedDescription
            NSLog("S1lentGram plugin toggle failed: %@", error.localizedDescription)
        }
    }

    public func removePlugin(with id: String) throws {
        guard let index = plugins.firstIndex(where: { $0.id == id }) else { return }

        let file = try pluginFile(for: id)
        let data = try Data(contentsOf: file)
        let package = try S1lentGramPluginPackage.decode(data)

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
            let package = try S1lentGramPluginPackage.decode(data)
            guard let definition = package.manifest.settings.first(where: { $0.id == key }) else {
                throw PluginError.invalidSettingValue(key)
            }
            guard Self.isValidSettingValue(value, for: definition) else {
                throw PluginError.invalidSettingValue(definition.title)
            }
            var values = package.manifest.settingValues
            values[key] = value
            let manifest = S1lentGramPlugin(
                id: package.manifest.id,
                name: package.manifest.name,
                version: package.manifest.version,
                description: package.manifest.description,
                isEnabled: package.manifest.isEnabled,
                settings: package.manifest.settings,
                settingValues: values
            )
            let updated = S1lentGramPluginPackage(manifest: manifest, source: package.source)
            let encoded = try JSONEncoder().encode(updated)
            try encoded.write(to: file, options: .atomic)

            if plugins[index].isEnabled {
                do {
                    try runtime.updateSettings(pluginID: pluginID, settings: resolvedSettings(for: manifest))
                } catch {
                    // Keep the persisted package and the running plugin in sync if its
                    // settings-change callback rejects the update.
                    let rollbackManifest = S1lentGramPlugin(
                        id: package.manifest.id,
                        name: package.manifest.name,
                        version: package.manifest.version,
                        description: package.manifest.description,
                        isEnabled: package.manifest.isEnabled,
                        settings: package.manifest.settings,
                        settingValues: package.manifest.settingValues
                    )
                    let rollback = S1lentGramPluginPackage(manifest: rollbackManifest, source: package.source)
                    if let rollbackData = try? JSONEncoder().encode(rollback) {
                        try? rollbackData.write(to: file, options: .atomic)
                    }
                    try? runtime.updateSettings(
                        pluginID: pluginID,
                        settings: resolvedSettings(for: package.manifest)
                    )
                    throw error
                }
            }

            plugins[index].settingValues = values
            lastError = nil
        } catch {
            lastError = error.localizedDescription
            NSLog("S1lentGram plugin setting save failed: %@", error.localizedDescription)
        }
    }

    private static func isValidSettingValue(_ value: String, for setting: S1lentGramPluginSetting) -> Bool {
        guard value.count <= 4096 else { return false }
        switch setting.kind {
        case .text:
            return true
        case .toggle:
            return value == "true" || value == "false"
        case .select:
            return setting.options.contains(value)
        }
    }

    private func resolvedSettings(for plugin: S1lentGramPlugin) -> [String: String] {
        var values = plugin.settingValues
        for setting in plugin.settings where values[setting.id] == nil {
            values[setting.id] = setting.defaultValue
        }
        return values
    }

    private func activate(_ package: S1lentGramPluginPackage) throws {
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
        let directory = root.appendingPathComponent("S1lentGram/Plugins", isDirectory: true)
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
                  let package = try? S1lentGramPluginPackage.decode(data) else { continue }
            register(package.manifest)
            if package.manifest.isEnabled {
                do {
                    try activate(package)
                } catch {
                    let disabledManifest = S1lentGramPlugin(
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
                    let disabledPackage = S1lentGramPluginPackage(manifest: disabledManifest, source: package.source)
                    if let encoded = try? JSONEncoder().encode(disabledPackage) {
                        try? encoded.write(to: file, options: .atomic)
                    }
                    lastError = "Не удалось запустить «\(package.manifest.name)»: \(error.localizedDescription)"
                    NSLog("S1lentGram plugin restore failed: %@", error.localizedDescription)
                }
            }
        }
    }
}
