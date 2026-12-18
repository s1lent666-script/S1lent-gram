import SwiftUI
import UniformTypeIdentifiers
import CoreText
import UIKit

@MainActor
public final class S1lentGramAppearance: ObservableObject {
    @Published public var accentHex: String {
        didSet { UserDefaults.standard.set(accentHex, forKey: "s1lentgram.accentHex") }
    }
    @Published public var customFontName: String? {
        didSet { UserDefaults.standard.set(customFontName, forKey: "s1lentgram.customFontName") }
    }
    @Published public var gravityEnabled: Bool {
        didSet { UserDefaults.standard.set(gravityEnabled, forKey: "s1lentgram.gravityEnabled") }
    }

    public init() {
        accentHex = UserDefaults.standard.string(forKey: "s1lentgram.accentHex") ?? "#E53935"
        customFontName = UserDefaults.standard.string(forKey: "s1lentgram.customFontName")
        gravityEnabled = UserDefaults.standard.object(forKey: "s1lentgram.gravityEnabled") as? Bool ?? true
        registerSavedFonts()
    }

    private func registerSavedFonts() {
        guard customFontName != nil,
              let root = try? FileManager.default.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: false
              ) else { return }
        let directory = root.appendingPathComponent("S1lentGram/Fonts", isDirectory: true)
        guard let files = try? FileManager.default.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: nil
        ) else { return }
        for file in files where ["ttf", "otf"].contains(file.pathExtension.lowercased()) {
            var error: Unmanaged<CFError>?
            _ = CTFontManagerRegisterFontsForURL(file as CFURL, .process, &error)
        }
    }

    public var accentColor: Color {
        let value = accentHex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        guard value.count == 6, let number = UInt64(value, radix: 16) else { return .red }
        return Color(
            red: Double((number >> 16) & 0xFF) / 255,
            green: Double((number >> 8) & 0xFF) / 255,
            blue: Double(number & 0xFF) / 255
        )
    }

    public func installFont(from sourceURL: URL) throws {
        let access = sourceURL.startAccessingSecurityScopedResource()
        defer { if access { sourceURL.stopAccessingSecurityScopedResource() } }

        let ext = sourceURL.pathExtension.lowercased()
        guard ext == "ttf" || ext == "otf" else {
            throw FontInstallError.unsupportedFormat
        }

        let root = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let directory = root.appendingPathComponent("S1lentGram/Fonts", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let destination = directory.appendingPathComponent(sourceURL.lastPathComponent)
        if FileManager.default.fileExists(atPath: destination.path) {
            try FileManager.default.removeItem(at: destination)
        }
        try FileManager.default.copyItem(at: sourceURL, to: destination)

        var error: Unmanaged<CFError>?
        guard CTFontManagerRegisterFontsForURL(destination as CFURL, .process, &error) else {
            if let error { throw error.takeRetainedValue() as Error }
            throw FontInstallError.registrationFailed
        }
        let descriptor = CTFontManagerCreateFontDescriptorsFromURL(destination as CFURL) as? [CTFontDescriptor]
        guard let descriptor = descriptor?.first,
              let name = CTFontDescriptorCopyAttribute(descriptor, kCTFontNameAttribute) as? String else {
            throw FontInstallError.registrationFailed
        }
        customFontName = name
    }

    public enum FontInstallError: LocalizedError {
        case unsupportedFormat
        case registrationFailed
        public var errorDescription: String? {
            switch self {
            case .unsupportedFormat: return "Поддерживаются только файлы .ttf и .otf."
            case .registrationFailed: return "Не удалось зарегистрировать этот шрифт."
            }
        }
    }
}
