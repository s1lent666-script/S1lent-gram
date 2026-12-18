import XCTest
@testable import S1lentGramCore

final class PluginPackageValidationTests: XCTestCase {
    private func encodedPackage(
        settings: [S1lentGramPluginSetting] = [],
        settingValues: [String: String] = [:],
        source: String = "var S1lentGramPlugin = {};"
    ) throws -> Data {
        let manifest = S1lentGramPlugin(
            id: "sample.plugin",
            name: "Sample",
            version: "1.0.0",
            description: "Test plugin",
            settings: settings,
            settingValues: settingValues
        )
        return try JSONEncoder().encode(
            S1lentGramPluginPackage(manifest: manifest, source: source)
        )
    }

    func testAcceptsValidPackageAndSavedSettings() throws {
        let setting = S1lentGramPluginSetting(
            id: "enabled",
            title: "Enabled",
            kind: .toggle,
            defaultValue: "false"
        )
        let data = try encodedPackage(settings: [setting], settingValues: ["enabled": "true"])
        let decoded = try S1lentGramPluginPackage.decode(data)

        XCTAssertEqual(decoded.manifest.id, "sample.plugin")
        XCTAssertEqual(decoded.manifest.settingValues["enabled"], "true")
    }

    func testRejectsDuplicateSettingIDsWithoutTrapping() throws {
        let first = S1lentGramPluginSetting(id: "same", title: "First", kind: .text)
        let second = S1lentGramPluginSetting(id: "same", title: "Second", kind: .text)
        let data = try encodedPackage(settings: [first, second])

        XCTAssertThrowsError(try S1lentGramPluginPackage.decode(data))
    }

    func testRejectsSavedToggleValueOutsideBooleanDomain() throws {
        let setting = S1lentGramPluginSetting(
            id: "enabled",
            title: "Enabled",
            kind: .toggle,
            defaultValue: "false"
        )
        let data = try encodedPackage(settings: [setting], settingValues: ["enabled": "yes"])

        XCTAssertThrowsError(try S1lentGramPluginPackage.decode(data))
    }

    func testRejectsUnknownSavedSettingKey() throws {
        let data = try encodedPackage(settingValues: ["not-defined": "value"])

        XCTAssertThrowsError(try S1lentGramPluginPackage.decode(data))
    }

    func testRejectsPluginIdentifierWithPathSeparator() throws {
        let manifest = S1lentGramPlugin(
            id: "../outside",
            name: "Invalid",
            version: "1.0.0",
            description: "Invalid test fixture"
        )
        let data = try JSONEncoder().encode(
            S1lentGramPluginPackage(manifest: manifest, source: "var S1lentGramPlugin = {};")
        )

        XCTAssertThrowsError(try S1lentGramPluginPackage.decode(data))
    }

    func testRejectsJavaScriptSourceOverLimit() throws {
        let oversizedSource = String(repeating: "a", count: 262_145)
        let data = try encodedPackage(source: oversizedSource)

        XCTAssertThrowsError(try S1lentGramPluginPackage.decode(data))
    }

    func testRejectsTextSettingDefaultOverLimit() throws {
        let setting = S1lentGramPluginSetting(
            id: "text",
            title: "Text",
            kind: .text,
            defaultValue: String(repeating: "x", count: 4_097)
        )
        let data = try encodedPackage(settings: [setting])

        XCTAssertThrowsError(try S1lentGramPluginPackage.decode(data))
    }

    func testRejectsEmptyJavaScriptSource() throws {
        let data = try encodedPackage(source: "  \n ")

        XCTAssertThrowsError(try S1lentGramPluginPackage.decode(data))
    }
    func testRejectsSettingIdentifierWithUnsafeCharacters() throws {
        let setting = S1lentGramPluginSetting(
            id: "setting/name",
            title: "Invalid ID",
            kind: .text
        )
        let data = try encodedPackage(settings: [setting])

        XCTAssertThrowsError(try S1lentGramPluginPackage.decode(data))
    }

    func testRejectsOptionsOverflowEvenForTextSetting() throws {
        let setting = S1lentGramPluginSetting(
            id: "text",
            title: "Text",
            kind: .text,
            options: (0..<33).map { "option-\($0)" }
        )
        let data = try encodedPackage(settings: [setting])

        XCTAssertThrowsError(try S1lentGramPluginPackage.decode(data))
    }

}
