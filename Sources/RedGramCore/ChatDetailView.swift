import SwiftUI

/// A truthful placeholder until the Telegram client transport is integrated.
public struct S1lentGramChatDetailView: View {
    public let chat: S1lentGramChat
    private let accentColor: Color

    public init(chat: S1lentGramChat, accentColor: Color = .red) {
        self.chat = chat
        self.accentColor = accentColor
    }

    public var body: some View {
        VStack(spacing: 14) {
            Spacer()
            Image(systemName: "bubble.left.and.bubble.right")
                .font(.system(size: 46, weight: .light))
                .foregroundStyle(accentColor)
                .padding(.bottom, 4)

            Text(chat.title)
                .font(.title3.weight(.semibold))

            Text("Переписка пока не загружена")
                .font(.headline)

            Text("Этот экран готов как часть интерфейса. История сообщений и отправка появятся после подключения Telegram.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 300)

            Label("Telegram ещё не подключён", systemImage: "link")
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(.secondary.opacity(0.10), in: Capsule())

            Spacer()
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
        .background(Color(uiColor: .systemBackground))
        .navigationTitle(chat.title)
        .navigationBarTitleDisplayMode(.inline)
        .tint(accentColor)
    }
}
