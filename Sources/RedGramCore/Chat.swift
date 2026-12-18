import Foundation

public struct SilentGramChat: Identifiable, Equatable {
    public let id: String
    public var title: String
    public var lastMessage: String
    public var timestamp: Date
    public var unreadCount: Int
    public var isPinned: Bool

    public init(id: String, title: String, lastMessage: String, timestamp: Date = .now, unreadCount: Int = 0, isPinned: Bool = false) {
        self.id = id
        self.title = title
        self.lastMessage = lastMessage
        self.timestamp = timestamp
        self.unreadCount = unreadCount
        self.isPinned = isPinned
    }
}
