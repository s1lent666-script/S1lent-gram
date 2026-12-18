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
        // Keep imported packages small enough to avoid excessive memory use during decoding.
        guard data.count <= 1_048_576 else { throw PluginError.invalidManifest }

        let package: S1lentGramPluginPackage
        do {
            package = try JSONDecoder().decode(S1lentGramPluginPackage.self, from: data)
        } catch {
            throw PluginError.invalidManifest
        }

        let manifest = package.manifest
        let allowedIDCharacters = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._-")
        let idIsValid = !manifest.id.isEmpty &&
            manifest.id.count <= 80 &&
            manifest.id != "." &&
            manifest.id != ".." &&
            manifest.id.rangeOfCharacter(from: allowedIDCharacters.inverted) == nil

        let settingIDs = manifest.settings.map(\.id)
        let allowedSettingIDCharacters = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._-")
        let settingsAreValid = manifest.settings.count <= 32 &&
            settingIDs.allSatisfy {
                !$0.isEmpty && $0.count <= 64 &&
                $0.rangeOfCharacter(from: allowedSettingIDCharacters.inverted) == nil
            } &&
            Set(settingIDs).count == settingIDs.count &&
            manifest.settings.allSatisfy { setting in
                let titleIsValid = !setting.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
                    setting.title.count <= 100
                let optionsAreValid = setting.options.count <= 32 &&
                    setting.options.allSatisfy { !$0.isEmpty && $0.count <= 100 } &&
                    Set(setting.options).count == setting.options.count
                let defaultIsValid: Bool
                switch setting.kind {
                case .text:
                    defaultIsValid = setting.defaultValue.count <= 4096
                case .toggle:
                    defaultIsValid = ["true", "false"].contains(setting.defaultValue)
                case .select:
                    defaultIsValid = !setting.options.isEmpty &&
                        optionsAreValid && setting.options.contains(setting.defaultValue)
                }
                return titleIsValid && defaultIsValid && optionsAreValid
            }

        let savedValuesAreValid = manifest.settingValues.allSatisfy { key, value in
            // Use a linear lookup here: constructing a Dictionary before duplicate IDs
            // are rejected could trap on a malicious package with repeated setting IDs.
            guard let setting = manifest.settings.first(where: { $0.id == key }),
                  value.count <= 4096 else { return false }
            switch setting.kind {
            case .text:
                return true
            case .toggle:
                return value == "true" || value == "false"
            case .select:
                return setting.options.contains(value)
            }
        }

        guard idIsValid,
              settingsAreValid,
              savedValuesAreValid,
              !manifest.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              manifest.name.count <= 80,
              !manifest.version.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              manifest.version.count <= 32,
              manifest.description.count <= 3000,
              !package.source.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              package.source.utf8.count <= 262_144 else {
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
