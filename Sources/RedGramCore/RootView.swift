import SwiftUI

public struct RedGramRootView: View {
    @StateObject private var pluginStore: PluginStore
    @StateObject private var appearance: RedGramAppearance
    @StateObject private var motion = RedGramMotionController()
    private let chats: [RedGramChat]

    public init(
        chats: [RedGramChat] = [],
        pluginStore: PluginStore = PluginStore(),
        appearance: RedGramAppearance = RedGramAppearance()
    ) {
        self.chats = chats
        _pluginStore = StateObject(wrappedValue: pluginStore)
        _appearance = StateObject(wrappedValue: appearance)
    }

    public var body: some View {
        ZStack {
            TabView {
                RedGramChatListView(chats: chats, accentColor: appearance.accentColor)
                    .tabItem { Label("Чаты", systemImage: "bubble.left.and.bubble.right.fill") }
                RedGramPluginManagerView(store: pluginStore, accentColor: appearance.accentColor)
                    .tabItem { Label("Плагины", systemImage: "puzzlepiece.extension") }
                RedGramSettingsView(appearance: appearance)
                    .tabItem { Label("Настройки", systemImage: "gearshape.fill") }
            }
            .tint(appearance.accentColor)

            if appearance.gravityEnabled {
                RedGramGravityOverlay(motion: motion)
            }
        }
        .tint(appearance.accentColor)
        .environment(\.font, appearance.customFontName.map { Font.custom($0, size: 17) } ?? .body)
        .onAppear { motion.start() }
        .onDisappear { motion.stop() }
    }
}
