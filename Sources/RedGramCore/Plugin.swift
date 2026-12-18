import Foundation

public struct RedGramPlugin: Identifiable, Codable, Equatable {
    public let id: String
    public let name: String
    public let version: String
    public let description: String
    public var isEnabled: Bool

    public init(id: String, name: String, version: String, description: String, isEnabled: Bool = true) {
        self.id = id
        self.name = name
        self.version = version
        self.description = description
        self.isEnabled = isEnabled
    }
}

public enum PluginError: Error, LocalizedError {
    case invalidManifest
    case javascriptUnavailable
    case scriptFailed(String)

    public var errorDescription: String? {
        switch self {
        case .invalidManifest: return "The plugin manifest is invalid."
        case .javascriptUnavailable: return "JavaScriptCore is unavailable on this platform."
        case .scriptFailed(let message): return message
        }
    }
}
