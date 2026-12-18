import SwiftUI

public struct S1lentGramRootView: View {
    @StateObject private var pluginStore: PluginStore
    @StateObject private var appearance: S1lentGramAppearance
    @StateObject private var motion = S1lentGramMotionController()
    private let chats: [S1lentGramChat]

    public init(
        chats: [S1lentGramChat] = [],
        pluginStore: PluginStore = PluginStore(),
        appearance: S1lentGramAppearance = S1lentGramAppearance()
    ) {
        self.chats = chats
        _pluginStore = StateObject(wrappedValue: pluginStore)
        _appearance = StateObject(wrappedValue: appearance)
    }

    public var body: some View {
        ZStack {
            Color(uiColor: .systemBackground).ignoresSafeArea()
            if !appearance.gravityEnabled || !motion.isScattered {
                TabView {
                S1lentGramChatListView(chats: chats, accentColor: appearance.accentColor)
                    .tabItem { Label("Чаты", systemImage: "bubble.left.and.bubble.right.fill") }
                S1lentGramPluginManagerView(store: pluginStore, accentColor: appearance.accentColor)
                    .tabItem { Label("Плагины", systemImage: "puzzlepiece.extension") }
                S1lentGramSettingsView(appearance: appearance)
                    .tabItem { Label("Настройки", systemImage: "gearshape.fill") }
                }
                .tint(appearance.accentColor)
            }

            if appearance.gravityEnabled {
                S1lentGramGravityOverlay(motion: motion, accentColor: appearance.accentColor)
            }
        }
        .tint(appearance.accentColor)
        .environment(\.font, appearance.customFontName.map { Font.custom($0, size: 17) } ?? .body)
        .onAppear {
            if appearance.gravityEnabled { motion.start() }
        }
        .onChange(of: appearance.gravityEnabled) { enabled in
            if enabled {
                motion.start()
            } else {
                motion.stop()
                motion.isScattered = false
            }
        }
        .onDisappear { motion.stop() }
    }
}
