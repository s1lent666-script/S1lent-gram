import SwiftUI

public struct SilentGramRootView: View {
    @StateObject private var pluginStore: PluginStore
    @StateObject private var appearance: SilentGramAppearance
    @StateObject private var motion = SilentGramMotionController()
    private let chats: [SilentGramChat]

    public init(
        chats: [SilentGramChat] = [],
        pluginStore: PluginStore = PluginStore(),
        appearance: SilentGramAppearance = SilentGramAppearance()
    ) {
        self.chats = chats
        _pluginStore = StateObject(wrappedValue: pluginStore)
        _appearance = StateObject(wrappedValue: appearance)
    }

    public var body: some View {
        ZStack {
            TabView {
                SilentGramChatListView(chats: chats, accentColor: appearance.accentColor)
                    .tabItem { Label("Чаты", systemImage: "bubble.left.and.bubble.right.fill") }
                SilentGramPluginManagerView(store: pluginStore, accentColor: appearance.accentColor)
                    .tabItem { Label("Плагины", systemImage: "puzzlepiece.extension") }
                SilentGramSettingsView(appearance: appearance)
                    .tabItem { Label("Настройки", systemImage: "gearshape.fill") }
            }
            .tint(appearance.accentColor)

            if appearance.gravityEnabled {
                SilentGramGravityOverlay(motion: motion)
            }
        }
        .tint(appearance.accentColor)
        .environment(\.font, appearance.customFontName.map { Font.custom($0, size: 17) } ?? .body)
        .onAppear { motion.start() }
        .onDisappear { motion.stop() }
    }
}
