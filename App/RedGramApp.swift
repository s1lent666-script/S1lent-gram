import SwiftUI

@main
struct S1lentGramApp: App {
    private let sampleChats = [
        S1lentGramChat(id: "saved", title: "Избранное", lastMessage: "Заметки и сохранённые сообщения", unreadCount: 0, isPinned: true),
        S1lentGramChat(id: "s1lentgram", title: "S1lentGram", lastMessage: "Добро пожаловать в S1lentGram", unreadCount: 1)
    ]

    var body: some Scene {
        WindowGroup {
            S1lentGramRootView(chats: sampleChats)
        }
    }
}
