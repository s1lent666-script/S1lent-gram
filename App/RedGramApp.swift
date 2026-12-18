import SwiftUI

@main
struct SilentGramApp: App {
    private let sampleChats = [
        SilentGramChat(id: "saved", title: "Избранное", lastMessage: "Заметки и сохранённые сообщения", unreadCount: 0, isPinned: true),
        SilentGramChat(id: "silentgram", title: "SilentGram", lastMessage: "Добро пожаловать в SilentGram", unreadCount: 1)
    ]

    var body: some Scene {
        WindowGroup {
            SilentGramRootView(chats: sampleChats)
        }
    }
}
