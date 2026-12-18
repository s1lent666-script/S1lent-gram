import SwiftUI

public struct S1lentGramChatListView: View {
    private let chats: [S1lentGramChat]
    private let accentColor: Color
    private let onSelect: (S1lentGramChat) -> Void

    public init(chats: [S1lentGramChat], accentColor: Color = .red, onSelect: @escaping (S1lentGramChat) -> Void = { _ in }) {
        self.chats = chats
        self.accentColor = accentColor
        self.onSelect = onSelect
    }

    public var body: some View {
        NavigationStack {
            List(chats) { chat in
                Button { onSelect(chat) } label: {
                    HStack(spacing: 12) {
                        Circle()
                            .fill(accentColor.gradient)
                            .frame(width: 48, height: 48)
                            .overlay(Text(String(chat.title.prefix(1)).uppercased()).font(.headline).foregroundStyle(.white))
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(chat.title).font(.headline).foregroundStyle(.primary)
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
            .navigationTitle("S1lentGram")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {}) { Image(systemName: "square.and.pencil") }
                        .tint(accentColor)
                }
            }
        }
        .tint(accentColor)
    }
}
