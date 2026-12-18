import Foundation

public struct S1lentGramPluginSetting: Identifiable, Codable, Equatable {
    public enum Kind: String, Codable {
        case text
        case toggle
        case select
    }

    public let id: String
    public let title: String
    public let kind: Kind
    public let defaultValue: String
    public let options: [String]

    public init(id: String, title: String, kind: Kind, defaultValue: String = "", options: [String] = []) {
        self.id = id
        self.title = title
        self.kind = kind
        self.defaultValue = defaultValue
        self.options = options
    }

    private enum CodingKeys: String, CodingKey {
        case id, title, kind, defaultValue, options
    }

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decode(String.self, forKey: .id)
        title = try values.decode(String.self, forKey: .title)
        kind = try values.decode(Kind.self, forKey: .kind)
        options = try values.decodeIfPresent([String].self, forKey: .options) ?? []
        let fallback = kind == .toggle ? "false" : (kind == .select ? (options.first ?? "") : "")
        defaultValue = try values.decodeIfPresent(String.self, forKey: .defaultValue) ?? fallback
    }
}

public struct S1lentGramPlugin: Identifiable, Codable, Equatable {
    public let id: String
    public let name: String
    public let version: String
    public let description: String
    public var isEnabled: Bool
    public var settings: [S1lentGramPluginSetting]
    public var settingValues: [String: String]

    public init(
        id: String,
        name: String,
        version: String,
        description: String,
        isEnabled: Bool = true,
        settings: [S1lentGramPluginSetting] = [],
        settingValues: [String: String] = [:]
    ) {
        self.id = id
        self.name = name
        self.version = version
        self.description = description
        self.isEnabled = isEnabled
        self.settings = settings
        self.settingValues = settingValues
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, version, description, isEnabled, settings, settingValues
    }

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decode(String.self, forKey: .id)
        name = try values.decode(String.self, forKey: .name)
        version = try values.decode(String.self, forKey: .version)
        description = try values.decodeIfPresent(String.self, forKey: .description) ?? ""
        isEnabled = try values.decodeIfPresent(Bool.self, forKey: .isEnabled) ?? true
        settings = try values.decodeIfPresent([S1lentGramPluginSetting].self, forKey: .settings) ?? []
        settingValues = try values.decodeIfPresent([String: String].self, forKey: .settingValues) ?? [:]
    }
}

public struct S1lentGramPluginPackage: Codable {
    public let manifest: S1lentGramPlugin
    public let source: String

    public init(manifest: S1lentGramPlugin, source: String) {
        self.manifest = manifest
        self.source = source
    }

    public static func decode(_ data: Data) throws -> S1lentGramPluginPackage {
        let package: S1lentGramPluginPackage
        do {
            package = try JSONDecoder().decode(S1lentGramPluginPackage.self, from: data)
        } catch {
            throw PluginError.invalidManifest
        }
        let allowedIDCharacters = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._-")
        let idIsValid = !package.manifest.id.isEmpty &&
            package.manifest.id != "." &&
            package.manifest.id != ".." &&
            package.manifest.id.rangeOfCharacter(from: allowedIDCharacters.inverted) == nil
        let settingIDs = package.manifest.settings.map(\.id)
        let settingsAreValid = settingIDs.allSatisfy {
            !$0.isEmpty && $0.rangeOfCharacter(from: .whitespacesAndNewlines) == nil
        } && Set(settingIDs).count == settingIDs.count &&
            package.manifest.settings.allSatisfy { setting in
                !setting.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
                (setting.kind != .select || (!setting.options.isEmpty && setting.options.contains(setting.defaultValue))) &&
                (setting.kind != .toggle || ["true", "false"].contains(setting.defaultValue))
            }
        guard idIsValid,
              settingsAreValid,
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
    case invalidSettingValue(String)
    case couldNotSave

    public var errorDescription: String? {
        switch self {
        case .invalidManifest: return "Файл .plugin имеет неверный формат."
        case .duplicatePlugin: return "Плагин с таким идентификатором уже установлен."
        case .javascriptUnavailable: return "JavaScriptCore недоступен на этой платформе."
        case .scriptFailed(let message): return message
        case .invalidSettingValue(let name): return "Недопустимое значение настройки «\(name)»."
        case .couldNotSave: return "Не удалось сохранить файл плагина."
        }
    }
}
