import Foundation

#if canImport(JavaScriptCore)
import JavaScriptCore
#endif

/// Small JavaScriptCore host. This is not a security sandbox.
public final class PluginRuntime {
    public init() {}

    #if canImport(JavaScriptCore)
    private var contexts: [String: JSContext] = [:]

    public func load(pluginID: String, source: String) throws {
        let context = JSContext()!
        context.exceptionHandler = { _, exception in
            if let exception { NSLog("RedGram plugin error: %@", exception.toString()) }
        }

        let logBlock: @convention(block) (String) -> Void = { message in
            NSLog("[RedGram plugin] %@", message)
        }
        context.setObject(logBlock, forKeyedSubscript: "redGramHostLog" as NSString)
        context.evaluateScript("var RedGram = { log: function(message) { redGramHostLog(String(message)); } };")
        context.evaluateScript(source)

        if let exception = context.exception {
            throw PluginError.scriptFailed(exception.toString())
        }
        guard let plugin = context.objectForKeyedSubscript("RedGramPlugin"),
              !plugin.isUndefined, !plugin.isNull else {
            throw PluginError.scriptFailed("Plugin must define a global RedGramPlugin object.")
        }
        contexts[pluginID] = context
    }

    public func start(pluginID: String) throws {
        try invokeLifecycle(pluginID: pluginID, method: "onStart", arguments: [
            contexts[pluginID]?.objectForKeyedSubscript("RedGram") ?? NSNull()
        ])
    }

    public func stop(pluginID: String) throws {
        try invokeLifecycle(pluginID: pluginID, method: "onStop", arguments: [])
    }

    private func invokeLifecycle(pluginID: String, method: String, arguments: [Any]) throws {
        guard let context = contexts[pluginID],
              let plugin = context.objectForKeyedSubscript("RedGramPlugin"),
              let callback = plugin.forProperty(method),
              callback.isObject else {
            return
        }
        callback.call(withArguments: arguments)
        if let exception = context.exception {
            throw PluginError.scriptFailed(exception.toString())
        }
    }

    public func unload(pluginID: String) {
        contexts.removeValue(forKey: pluginID)
    }
    #else
    public func load(pluginID: String, source: String) throws { throw PluginError.javascriptUnavailable }
    public func start(pluginID: String) throws { throw PluginError.javascriptUnavailable }
    public func stop(pluginID: String) throws { throw PluginError.javascriptUnavailable }
    public func unload(pluginID: String) {}
    #endif
}
