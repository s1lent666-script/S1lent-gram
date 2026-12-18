import SwiftUI

public struct S1lentGramChatListView: View {
    private let chats: [S1lentGramChat]
    private let accentColor: Color
    private let onSelect: (S1lentGramChat) -> Void
    private let telegramSession: S1lentGramTelegramSession
    @State private var searchText = ""

    public init(chats: [S1lentGramChat], accentColor: Color = .red, onSelect: @escaping (S1lentGramChat) -> Void = { _ in }, telegramSession: S1lentGramTelegramSession) {
        self.chats = chats
        self.accentColor = accentColor
        self.onSelect = onSelect
        self.telegramSession = telegramSession
    }

    private var visibleChats: [S1lentGramChat] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let filtered = query.isEmpty ? chats : chats.filter {
            $0.title.localizedCaseInsensitiveContains(query) ||
            $0.lastMessage.localizedCaseInsensitiveContains(query)
        }
        return filtered.sorted {
            if $0.isPinned != $1.isPinned { return $0.isPinned }
            return $0.timestamp > $1.timestamp
        }
    }

    public var body: some View {
        NavigationStack {
            Group {
                if visibleChats.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: searchText.isEmpty ? "bubble.left.and.bubble.right" : "magnifyingglass")
                            .font(.system(size: 34))
                            .foregroundStyle(.secondary)
                        Text(searchText.isEmpty ? "Пока нет чатов" : "Ничего не найдено")
                            .font(.headline)
                        Text(searchText.isEmpty
                            ? "Когда подключим Telegram, здесь появятся твои переписки."
                            : "Попробуй изменить поисковый запрос.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(24)
                } else {
                    List(visibleChats) { chat in
                        NavigationLink {
                            S1lentGramChatDetailView(chat: chat, accentColor: accentColor, session: telegramSession)
                                .onAppear { onSelect(chat) }
                        } label: {
                            HStack(spacing: 12) {
                                Circle()
                                    .fill(accentColor.gradient)
                                    .frame(width: 48, height: 48)
                                    .overlay(Text(String(chat.title.prefix(1)).uppercased()).font(.headline).foregroundStyle(.white))
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(chat.title).font(.headline).foregroundStyle(.primary)
                                        if chat.isPinned {
                                            Image(systemName: "pin.fill")
                                                .font(.caption2)
                                                .foregroundStyle(.secondary)
                                        }
                                        Spacer()
                                        Text(chat.timestamp, style: .time).font(.caption).foregroundStyle(.secondary)
                                    }
                                    HStack {
                                        Text(chat.lastMessage).font(.subheadline).foregroundStyle(.secondary).lineLimit(1)
                                        Spacer()
                                        if chat.unreadCount > 0 {
                                            Text("\(chat.unreadCount)").font(.caption2.bold()).foregroundStyle(.white)
                                                .padding(.horizontal, 7).padding(.vertical, 4)
                                                .background(accentColor, in: Capsule())
                                        }
                                    }
                                }
                            }
                            .padding(.vertical, 5)
                        }
                        .buttonStyle(.plain)
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("S1lentGram")
            .searchable(text: $searchText, prompt: "Поиск чатов и сообщений")
        }
        .tint(accentColor)
    }
}
