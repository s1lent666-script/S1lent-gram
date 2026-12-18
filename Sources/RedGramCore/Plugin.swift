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

    private enum CodingKeys: String, CodingKey {
        case id, name, version, description, isEnabled
    }

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decode(String.self, forKey: .id)
        name = try values.decode(String.self, forKey: .name)
        version = try values.decode(String.self, forKey: .version)
        description = try values.decodeIfPresent(String.self, forKey: .description) ?? ""
        isEnabled = try values.decodeIfPresent(Bool.self, forKey: .isEnabled) ?? true
    }
}

public struct RedGramPluginPackage: Codable {
    public let manifest: RedGramPlugin
    public let source: String

    public init(manifest: RedGramPlugin, source: String) {
        self.manifest = manifest
        self.source = source
    }

    public static func decode(_ data: Data) throws -> RedGramPluginPackage {
        let package: RedGramPluginPackage
        do {
            package = try JSONDecoder().decode(RedGramPluginPackage.self, from: data)
        } catch {
            throw PluginError.invalidManifest
        }
        let idIsValid = !package.manifest.id.isEmpty &&
            package.manifest.id.rangeOfCharacter(from: .whitespacesAndNewlines) == nil
        guard idIsValid,
              !package.manifest.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !package.manifest.version.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !package.source.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw PluginError.invalidManifest
        }
        return package
    }
}

public enum PluginError: Error, LocalizedError {
    case invalidManifest
    case duplicatePlugin
    case javascriptUnavailable
    case scriptFailed(String)
    case couldNotSave

    public var errorDescription: String? {
        switch self {
        case .invalidManifest: return "Файл .plugin имеет неверный формат."
        case .duplicatePlugin: return "Плагин с таким идентификатором уже установлен."
        case .javascriptUnavailable: return "JavaScriptCore недоступен на этой платформе."
        case .scriptFailed(let message): return message
        case .couldNotSave: return "Не удалось сохранить файл плагина."
        }
    }
}
