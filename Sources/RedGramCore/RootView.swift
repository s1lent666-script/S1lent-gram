import SwiftUI

public struct RedGramRootView: View {
    @StateObject private var pluginStore: PluginStore
    private let chats: [RedGramChat]

    public init(chats: [RedGramChat] = [], pluginStore: PluginStore = PluginStore()) {
        self.chats = chats
        _pluginStore = StateObject(wrappedValue: pluginStore)
    }

    public var body: some View {
        TabView {
            RedGramChatListView(chats: chats)
                .tabItem { Label("Чаты", systemImage: "bubble.left.and.bubble.right.fill") }
            RedGramPluginManagerView(store: pluginStore)
                .tabItem { Label("Плагины", systemImage: "puzzlepiece.extension") }
            NavigationStack {
                Form {
                    Section("RedGram") {
                        LabeledContent("Версия", value: "0.1.0")
                        LabeledContent("Состояние", value: "Ранняя разработка")
                    }
                }
                .navigationTitle("Настройки")
            }
            .tabItem { Label("Настройки", systemImage: "gearshape.fill") }
        }
        .tint(.red)
    }
}
