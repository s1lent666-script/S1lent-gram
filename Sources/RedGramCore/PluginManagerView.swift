import SwiftUI
import UniformTypeIdentifiers

public struct S1lentGramPluginManagerView: View {
    @ObservedObject private var store: PluginStore
    private let accentColor: Color
    @State private var isImporterPresented = false
    @State private var errorMessage: String?
    @State private var storeErrorMessage: String?
    @State private var selectedPlugin: S1lentGramPlugin?
    @State private var pluginPendingRemoval: S1lentGramPlugin?

    public init(store: PluginStore, accentColor: Color = .red) { self.store = store; self.accentColor = accentColor }

    public var body: some View {
        NavigationStack {
            List {
                if store.plugins.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "puzzlepiece.extension")
                            .font(.system(size: 34)).foregroundStyle(.secondary)
                        Text("Нет плагинов").font(.headline)
                        Text("Нажми «Добавить», чтобы установить файл .plugin.")
                            .font(.subheadline).foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 28)
                    .listRowSeparator(.hidden)
                } else {
                    ForEach(store.plugins) { plugin in
                        HStack(spacing: 12) {
                            Image(systemName: "puzzlepiece.extension.fill")
                                .font(.title2).foregroundStyle(accentColor)
                                .frame(width: 36)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(plugin.name).font(.headline)
                                Text("Версия \(plugin.version) · \(plugin.description)")
                                    .font(.caption).foregroundStyle(.secondary).lineLimit(2)
                            }
                            Spacer()
                            if !plugin.settings.isEmpty {
                                Button {
                                    selectedPlugin = plugin
                                } label: {
                                    Image(systemName: "gearshape")
                                        .foregroundStyle(accentColor)
                                }
                                .accessibilityLabel("Настройки плагина \(plugin.name)")
                            }
                            Toggle(plugin.name, isOn: Binding(
                                get: { plugin.isEnabled },
                                set: { store.setEnabled($0, for: plugin.id) }
                            ))
                            .labelsHidden()
                            .tint(accentColor)
                        }
                        .padding(.vertical, 4)
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                pluginPendingRemoval = plugin
                            } label: {
                                Label("Удалить", systemImage: "trash")
                            }
                        }
                    }
                }
            }
            .navigationTitle("Управление плагинами")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        isImporterPresented = true
                    } label: {
                        Label("Добавить", systemImage: "plus")
                    }
                    .tint(accentColor)
                }
            }
        }
        .fileImporter(
            isPresented: $isImporterPresented,
            allowedContentTypes: [UTType(filenameExtension: "plugin") ?? .json],
            allowsMultipleSelection: false,
            onCompletion: handleImport
        )
        .confirmationDialog(
            "Удалить плагин?",
            isPresented: Binding(
                get: { pluginPendingRemoval != nil },
                set: { if !$0 { pluginPendingRemoval = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Удалить", role: .destructive) {
                guard let plugin = pluginPendingRemoval else { return }
                do {
                    try store.removePlugin(with: plugin.id)
                } catch {
                    errorMessage = error.localizedDescription
                }
                pluginPendingRemoval = nil
            }
            Button("Отмена", role: .cancel) {
                pluginPendingRemoval = nil
            }
        } message: {
            Text("«\(pluginPendingRemoval?.name ?? "Плагин")» будет удалён с устройства вместе с его настройками.")
        }
        .sheet(item: $selectedPlugin) { plugin in
            NavigationStack {
                S1lentGramPluginSettingsView(plugin: plugin, store: store)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button("Готово") { selectedPlugin = nil }
                        }
                    }
            }
        }
        .onChange(of: store.lastError) { newValue in
            if let newValue { storeErrorMessage = newValue }
        }
        .alert("Ошибка плагина", isPresented: Binding(
            get: { errorMessage != nil || storeErrorMessage != nil },
            set: { if !$0 { errorMessage = nil; storeErrorMessage = nil } }
        )) {
            Button("ОК", role: .cancel) { errorMessage = nil; storeErrorMessage = nil }
        } message: {
            Text(errorMessage ?? storeErrorMessage ?? "Неизвестная ошибка")
        }
        .tint(accentColor)
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        do {
            let urls = try result.get()
            guard let url = urls.first else { return }
            let hasAccess = url.startAccessingSecurityScopedResource()
            defer {
                if hasAccess { url.stopAccessingSecurityScopedResource() }
            }
            let data = try Data(contentsOf: url)
            try store.install(data: data)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
