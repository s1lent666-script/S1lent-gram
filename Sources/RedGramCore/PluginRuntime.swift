import Foundation

#if canImport(JavaScriptCore)
import JavaScriptCore
#endif

/// Small JavaScriptCore host. This is not a security sandbox.
@MainActor
public final class PluginRuntime {
    public init() {}

    #if canImport(JavaScriptCore)
    private var contexts: [String: JSContext] = [:]

    public func load(pluginID: String, source: String, settings: [String: String] = [:]) throws {
        let context = JSContext()
        guard let context else {
            throw PluginError.javascriptUnavailable
        }

        context.exceptionHandler = { _, exception in
            if let exception {
                NSLog("S1lentGram plugin error: %@", exception.toString())
            }
        }

        let logBlock: @convention(block) (String) -> Void = { message in
            NSLog("[S1lentGram plugin] %@", message)
        }
        context.setObject(logBlock, forKeyedSubscript: "silentGramHostLog" as NSString)
        context.evaluateScript("var S1lentGram = { log: function(message) { silentGramHostLog(String(message)); }, settings: {} };")
        let settingsData = try JSONSerialization.data(withJSONObject: settings, options: [.sortedKeys])
        guard let settingsJSON = String(data: settingsData, encoding: .utf8) else {
            throw PluginError.invalidManifest
        }
        context.evaluateScript("S1lentGram.settings = \(settingsJSON);")
        context.evaluateScript(source)

        if let exception = context.exception {
            throw PluginError.scriptFailed(exception.toString())
        }
        guard let plugin = context.objectForKeyedSubscript("S1lentGramPlugin"),
              !plugin.isUndefined, !plugin.isNull else {
            throw PluginError.scriptFailed("Плагин должен объявить глобальный объект S1lentGramPlugin.")
        }

        contexts[pluginID] = context
    }

    public func start(pluginID: String) throws {
        guard let context = contexts[pluginID] else { return }
        guard let api = context.objectForKeyedSubscript("S1lentGram") else {
            throw PluginError.scriptFailed("Не удалось создать API плагина.")
        }
        try invokeLifecycle(pluginID: pluginID, method: "onStart", arguments: [api])
    }

    public func stop(pluginID: String) throws {
        try invokeLifecycle(pluginID: pluginID, method: "onStop", arguments: [])
    }

    public func updateSettings(pluginID: String, settings: [String: String]) throws {
        guard let context = contexts[pluginID] else { return }
        let data = try JSONSerialization.data(withJSONObject: settings, options: [.sortedKeys])
        guard let json = String(data: data, encoding: .utf8) else {
            throw PluginError.invalidManifest
        }
        context.exception = nil
        context.evaluateScript("S1lentGram.settings = \(json);")
        if let exception = context.exception {
            throw PluginError.scriptFailed(exception.toString())
        }
        guard let api = context.objectForKeyedSubscript("S1lentGram") else { return }
        try invokeLifecycle(pluginID: pluginID, method: "onSettingsChanged", arguments: [api])
    }

    private func invokeLifecycle(pluginID: String, method: String, arguments: [Any]) throws {
        guard let context = contexts[pluginID],
              let plugin = context.objectForKeyedSubscript("S1lentGramPlugin"),
              let callback = plugin.forProperty(method),
              callback.isObject else {
            return
        }

        context.exception = nil
        callback.call(withArguments: arguments)
        if let exception = context.exception {
            throw PluginError.scriptFailed(exception.toString())
        }
    }

    public func unload(pluginID: String) {
        contexts.removeValue(forKey: pluginID)
    }
    #else
    public func load(pluginID: String, source: String, settings: [String: String] = [:]) throws { throw PluginError.javascriptUnavailable }
    public func start(pluginID: String) throws { throw PluginError.javascriptUnavailable }
    public func stop(pluginID: String) throws { throw PluginError.javascriptUnavailable }
    public func updateSettings(pluginID: String, settings: [String: String]) throws { throw PluginError.javascriptUnavailable }
    public func unload(pluginID: String) {}
    #endif
}
