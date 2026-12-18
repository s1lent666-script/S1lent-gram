import Foundation

public struct S1lentGramChat: Identifiable, Equatable {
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

public struct S1lentGramMessage: Identifiable, Equatable {
    public let id: Int64
    public var text: String
    public var date: Date
    public var isOutgoing: Bool

    public init(id: Int64, text: String, date: Date, isOutgoing: Bool) {
        self.id = id
        self.text = text
        self.date = date
        self.isOutgoing = isOutgoing
    }
}
