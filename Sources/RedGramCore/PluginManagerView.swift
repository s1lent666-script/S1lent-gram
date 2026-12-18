import SwiftUI

public struct RedGramPluginManagerView: View {
    @ObservedObject private var store: PluginStore

    public init(store: PluginStore) { self.store = store }

    public var body: some View {
        NavigationStack {
            List {
                if store.plugins.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "puzzlepiece.extension")
                            .font(.system(size: 34)).foregroundStyle(.secondary)
                        Text("Нет плагинов").font(.headline)
                        Text("Добавленные плагины появятся здесь.")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 28)
                    .listRowSeparator(.hidden)
                } else {
                    ForEach(store.plugins) { plugin in
                        HStack(spacing: 12) {
                            Image(systemName: "puzzlepiece.extension.fill")
                                .font(.title2).foregroundStyle(.red)
                                .frame(width: 36)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(plugin.name).font(.headline)
                                Text("Версия \(plugin.version) · \(plugin.description)")
                                    .font(.caption).foregroundStyle(.secondary).lineLimit(2)
                            }
                            Spacer()
                            Toggle(plugin.name, isOn: Binding(
                                get: { plugin.isEnabled },
                                set: { store.setEnabled($0, for: plugin.id) }
                            ))
                            .labelsHidden()
                            .tint(.red)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("Управление плагинами")
        }
        .tint(.red)
    }
}
