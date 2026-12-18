import SwiftUI

public struct RedGramChatListView: View {
    private let chats: [RedGramChat]
    private let onSelect: (RedGramChat) -> Void

    public init(chats: [RedGramChat], onSelect: @escaping (RedGramChat) -> Void = { _ in }) {
        self.chats = chats
        self.onSelect = onSelect
    }

    public var body: some View {
        NavigationStack {
            List(chats) { chat in
                Button { onSelect(chat) } label: {
                    HStack(spacing: 12) {
                        Circle()
                            .fill(Color.red.gradient)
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
                                        .background(Color.red, in: Capsule())
                                }
                            }
                        }
                    }
                    .padding(.vertical, 5)
                }
                .buttonStyle(.plain)
            }
            .listStyle(.plain)
            .navigationTitle("RedGram")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {}) { Image(systemName: "square.and.pencil") }
                        .tint(.red)
                }
            }
        }
        .tint(.red)
    }
}
