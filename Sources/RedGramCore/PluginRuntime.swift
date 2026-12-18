import Foundation

#if canImport(JavaScriptCore)
import JavaScriptCore
#endif

/// Minimal JavaScript runtime foundation. The host app must provide a sandboxed API
/// and explicit permissions before loading third-party plugins.
public final class PluginRuntime {
    public init() {}

    #if canImport(JavaScriptCore)
    private var contexts: [String: JSContext] = [:]

    public func load(pluginID: String, source: String) throws {
        let context = JSContext()!
        context.exceptionHandler = { _, exception in
            if let exception { NSLog("RedGram plugin error: %@", exception.toString()) }
        }
        context.evaluateScript("var RedGram = { log: function(message) { /* host logging bridge will be injected here */ } };")
        context.evaluateScript(source)
        if let exception = context.exception {
            throw PluginError.scriptFailed(exception.toString())
        }
        contexts[pluginID] = context
    }

    public func call(pluginID: String, function: String) throws {
        guard let context = contexts[pluginID], let callback = context.objectForKeyedSubscript(function), !callback.isUndefined else {
            throw PluginError.scriptFailed("Plugin callback not found: \(function)")
        }
        callback.call(withArguments: [])
        if let exception = context.exception {
            throw PluginError.scriptFailed(exception.toString())
        }
    }

    public func unload(pluginID: String) {
        contexts.removeValue(forKey: pluginID)
    }
    #else
    public func load(pluginID: String, source: String) throws { throw PluginError.javascriptUnavailable }
    public func call(pluginID: String, function: String) throws { throw PluginError.javascriptUnavailable }
    public func unload(pluginID: String) {}
    #endif
}
