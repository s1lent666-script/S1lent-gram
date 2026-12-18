import SwiftUI

public struct S1lentGramRootView: View {
    @StateObject private var pluginStore: PluginStore
    @StateObject private var appearance: S1lentGramAppearance
    @StateObject private var motion = S1lentGramMotionController()
    @StateObject private var telegramSession: S1lentGramTelegramSession
    private let chats: [S1lentGramChat]

    @MainActor
    public init(
        chats: [S1lentGramChat] = [],
        pluginStore: PluginStore? = nil,
        appearance: S1lentGramAppearance? = nil,
        telegramSession: S1lentGramTelegramSession? = nil
    ) {
        self.chats = chats
        _pluginStore = StateObject(wrappedValue: pluginStore ?? PluginStore())
        _appearance = StateObject(wrappedValue: appearance ?? S1lentGramAppearance())
        _telegramSession = StateObject(wrappedValue: telegramSession ?? S1lentGramTelegramSession())
    }

    public var body: some View {
        ZStack {
            Color(uiColor: .systemBackground).ignoresSafeArea()
            if !appearance.gravityEnabled || !motion.isScattered {
                TabView {
                S1lentGramChatListView(chats: telegramSession.step == .ready ? telegramSession.chats : chats, accentColor: appearance.accentColor, telegramSession: telegramSession)
                    .tabItem { Label("Чаты", systemImage: "bubble.left.and.bubble.right.fill") }
                S1lentGramPluginManagerView(store: pluginStore, accentColor: appearance.accentColor)
                    .tabItem { Label("Плагины", systemImage: "puzzlepiece.extension") }
                S1lentGramSettingsView(appearance: appearance, telegramSession: telegramSession)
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
