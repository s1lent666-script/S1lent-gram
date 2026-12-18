import SwiftUI

@main
struct RedGramApp: App {
    private let sampleChats = [
        RedGramChat(id: "saved", title: "Избранное", lastMessage: "Заметки и сохранённые сообщения", unreadCount: 0, isPinned: true),
        RedGramChat(id: "redgram", title: "RedGram", lastMessage: "Добро пожаловать в RedGram", unreadCount: 1)
    ]

    var body: some Scene {
        WindowGroup {
            RedGramRootView(chats: sampleChats)
        }
    }
}
