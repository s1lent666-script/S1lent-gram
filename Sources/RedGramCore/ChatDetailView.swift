import SwiftUI

public struct S1lentGramChatDetailView: View {
    public let chat: S1lentGramChat
    @ObservedObject private var session: S1lentGramTelegramSession
    private let accentColor: Color
    @State private var draft = ""

    public init(chat: S1lentGramChat, accentColor: Color = .red, session: S1lentGramTelegramSession) {
        self.chat = chat
        self.accentColor = accentColor
        self.session = session
    }

    private var chatMessages: [S1lentGramMessage] {
        guard let id = Int64(chat.id) else { return [] }
        return session.messagesByChat[id] ?? []
    }

    public var body: some View {
        VStack(spacing: 0) {
            if chatMessages.isEmpty {
                Spacer()
                Text("Загружаем переписку…").foregroundStyle(.secondary)
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 9) {
                        ForEach(chatMessages) { message in
                            HStack {
                                if message.isOutgoing { Spacer(minLength: 45) }
                                Text(message.text)
                                    .padding(.horizontal, 12).padding(.vertical, 9)
                                    .background(message.isOutgoing ? accentColor.opacity(0.18) : Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
                                if !message.isOutgoing { Spacer(minLength: 45) }
                            }
                            .padding(.horizontal, 12)
                        }
                    }
                    .padding(.vertical, 12)
                }
            }
            HStack(spacing: 10) {
                TextField("Сообщение", text: $draft, axis: .vertical)
                    .textFieldStyle(.roundedBorder).lineLimit(1...4)
                Button {
                    let outgoing = draft
                    draft = ""
                    Task { await session.sendMessage(outgoing, to: chat) }
                } label: {
                    Image(systemName: "arrow.up.circle.fill").font(.system(size: 30)).foregroundStyle(accentColor)
                }
                .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding()
        }
        .background(Color(uiColor: .systemBackground))
        .navigationTitle(chat.title)
        .navigationBarTitleDisplayMode(.inline)
        .tint(accentColor)
        .task { await session.loadMessages(for: chat) }
    }
}
