import SwiftUI

public struct RedGramPluginSettingsView: View {
    @ObservedObject private var store: PluginStore
    private let plugin: RedGramPlugin

    public init(plugin: RedGramPlugin, store: PluginStore) {
        self.plugin = plugin
        self.store = store
    }

    public var body: some View {
        Form {
            if plugin.settings.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 30))
                        .foregroundStyle(.secondary)
                    Text("Нет настроек").font(.headline)
                    Text("Разработчик этого плагина пока не добавил параметры.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 30)
            } else {
                ForEach(plugin.settings) { setting in
                    settingRow(setting)
                }
            }
        }
        .navigationTitle(plugin.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func settingRow(_ setting: RedGramPluginSetting) -> some View {
        switch setting.kind {
        case .text:
            VStack(alignment: .leading, spacing: 6) {
                Text(setting.title)
                TextField(setting.title, text: binding(for: setting))
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }
        case .toggle:
            Toggle(setting.title, isOn: Binding(
                get: { store.settingValue(for: plugin.id, key: setting.id) == "true" },
                set: { store.setSettingValue($0 ? "true" : "false", for: plugin.id, key: setting.id) }
            ))
        case .select:
            Picker(setting.title, selection: binding(for: setting)) {
                ForEach(setting.options, id: \.self) { option in
                    Text(option).tag(option)
                }
            }
        }
    }

    private func binding(for setting: RedGramPluginSetting) -> Binding<String> {
        Binding(
            get: {
                let current = store.settingValue(for: plugin.id, key: setting.id)
                return current.isEmpty ? setting.defaultValue : current
            },
            set: { store.setSettingValue($0, for: plugin.id, key: setting.id) }
        )
    }
}
