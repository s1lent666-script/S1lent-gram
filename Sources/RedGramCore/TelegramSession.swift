import Foundation
import Combine
import Security
import TDLibKit

@MainActor
public final class S1lentGramTelegramSession: ObservableObject {
    public enum Step: Equatable {
        case notStarted
        case starting
        case waitingForPhone
        case waitingForCode
        case waitingForPassword
        case ready
        case unsupported(String)
        case failed(String)
    }

    @Published public private(set) var step: Step = .notStarted
    @Published public var phoneNumber = ""
    @Published public var code = ""
    @Published public var password = ""
    @Published public private(set) var chats: [S1lentGramChat] = []
    @Published public private(set) var messagesByChat: [Int64: [S1lentGramMessage]] = [:]
    @Published public private(set) var isLoadingChats = false
    @Published public private(set) var errorMessage: String?

    private var manager: TDLibClientManager?
    private var client: TDLibClient?
    private var didSendParameters = false
    private var authConfiguration: (apiID: Int, apiHash: String, paths: (database: URL, files: URL), key: Data)?

    public init() {}

    public func start() async {
        if let client, let configuration = authConfiguration {
            step = .starting
            do {
                let state = try await client.getAuthorizationState()
                await handle(
                    state,
                    client: client,
                    apiID: configuration.apiID,
                    apiHash: configuration.apiHash,
                    paths: configuration.paths,
                    key: configuration.key
                )
            } catch {
                step = .failed(error.localizedDescription)
            }
            return
        }
        guard client == nil else { return }
        guard let apiIDText = S1lentGramCredentialStore.read(account: "telegram.api_id"),
              let apiID = Int(apiIDText),
              let apiHash = S1lentGramCredentialStore.read(account: "telegram.api_hash"),
              !apiHash.isEmpty else {
            step = .failed("Сначала сохрани API ID и API Hash в настройках.")
            return
        }

        step = .starting
        do {
            let paths = try databasePaths()
            let key = try databaseEncryptionKey()
            let newManager = TDLibClientManager()
            manager = newManager
            let newClient = newManager.createClient { [weak self] data, client in
                guard let update = try? client.decoder.decode(Update.self, from: data) else { return }
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    switch update {
                    case .updateAuthorizationState(let value):
                        await self.handle(value.authorizationState, client: client, apiID: apiID, apiHash: apiHash, paths: paths, key: key)
                    case .updateNewChat(let value):
                        self.upsertChat(value.chat)
                    case .updateChatTitle(let value):
                        self.updateChatTitle(value.chatId, title: value.title)
                    case .updateChatLastMessage(let value):
                        await self.refreshChat(value.chatId, client: client)
                    case .updateNewMessage(let value):
                        self.appendMessage(value.message)
                    default:
                        break
                    }
                }
            }
            client = newClient
            authConfiguration = (apiID: apiID, apiHash: apiHash, paths: paths, key: key)
            let state = try await newClient.getAuthorizationState()
            await handle(state, client: newClient, apiID: apiID, apiHash: apiHash, paths: paths, key: key)
        } catch {
            step = .failed(error.localizedDescription)
        }
    }

    public func submitPhone() async {
        guard let client else { return }
        let value = phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        guard value.hasPrefix("+"), value.filter(\.isNumber).count >= 8 else {
            errorMessage = "Введи номер телефона в международном формате, начиная с +."
            return
        }
        errorMessage = nil
        do {
            try await client.setAuthenticationPhoneNumber(phoneNumber: value, settings: nil)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    public func submitCode() async {
        guard let client else { return }
        let value = code.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return }
        errorMessage = nil
        do {
            try await client.checkAuthenticationCode(code: value)
            code = ""
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    public func submitPassword() async {
        guard let client else { return }
        guard !password.isEmpty else { return }
        errorMessage = nil
        do {
            try await client.checkAuthenticationPassword(password: password)
            password = ""
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func handle(
        _ state: AuthorizationState,
        client: TDLibClient,
        apiID: Int,
        apiHash: String,
        paths: (database: URL, files: URL),
        key: Data
    ) async {
        errorMessage = nil
        switch state {
        case .authorizationStateWaitTdlibParameters:
            guard !didSendParameters else { return }
            didSendParameters = true
            do {
                try await client.setTdlibParameters(
                    apiHash: apiHash,
                    apiId: apiID,
                    applicationVersion: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0",
                    databaseDirectory: paths.database.path,
                    databaseEncryptionKey: key,
                    deviceModel: "iPhone",
                    filesDirectory: paths.files.path,
                    systemLanguageCode: Locale.current.language.languageCode?.identifier ?? "en",
                    systemVersion: ProcessInfo.processInfo.operatingSystemVersionString,
                    useChatInfoDatabase: true,
                    useFileDatabase: true,
                    useMessageDatabase: true,
                    useSecretChats: true,
                    useTestDc: false
                )
            } catch {
                didSendParameters = false
                step = .failed(error.localizedDescription)
            }
        case .authorizationStateWaitPhoneNumber:
            step = .waitingForPhone
        case .authorizationStateWaitCode(_):
            step = .waitingForCode
        case .authorizationStateWaitPassword(_):
            step = .waitingForPassword
        case .authorizationStateReady:
            step = .ready
            await loadChats(using: client)
        case .authorizationStateWaitEmailAddress(_):
            step = .unsupported("Telegram запрашивает адрес электронной почты. Этот вариант авторизации пока не реализован.")
        case .authorizationStateWaitEmailCode(_):
            step = .unsupported("Telegram отправил код на почту. Ввод почтового кода пока не реализован.")
        case .authorizationStateWaitRegistration(_):
            step = .unsupported("Для этого номера требуется регистрация нового аккаунта. Этот шаг пока не реализован.")
        case .authorizationStateWaitOtherDeviceConfirmation(_):
            step = .unsupported("Telegram ожидает подтверждение входа на другом устройстве.")
        case .authorizationStateWaitPremiumPurchase(_):
            step = .unsupported("Telegram требует подтверждение Premium для продолжения входа.")
        case .authorizationStateLoggingOut, .authorizationStateClosing, .authorizationStateClosed:
            step = .notStarted
        }
    }

    public func loadChats() async {
        guard let client else { return }
        await loadChats(using: client)
    }

    private func loadChats(using client: TDLibClient) async {
        guard !isLoadingChats else { return }
        isLoadingChats = true
        defer { isLoadingChats = false }
        do {
            let result = try await client.getChats(chatList: .chatListMain, limit: 100)
            var loaded: [S1lentGramChat] = []
            for chatID in result.chatIds {
                if let chat = try? await client.getChat(chatId: chatID) {
                    loaded.append(Self.makeChat(chat))
                }
            }
            chats = loaded
        } catch {
            errorMessage = "Не удалось загрузить список чатов: \(error.localizedDescription)"
        }
    }

    public func loadMessages(for chat: S1lentGramChat) async {
        guard let client, let chatID = Int64(chat.id) else { return }
        do {
            let result = try await client.getChatHistory(chatId: chatID, fromMessageId: 0, limit: 50, offset: 0, onlyLocal: false)
            messagesByChat[chatID] = (result.messages ?? []).sorted { $0.date < $1.date }.map(Self.makeMessage)
        } catch {
            errorMessage = "Не удалось загрузить сообщения: \(error.localizedDescription)"
        }
    }

    public func sendMessage(_ text: String, to chat: S1lentGramChat) async {
        guard let client, let chatID = Int64(chat.id) else { return }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let content = InputMessageContent.inputMessageText(InputMessageText(
            clearDraft: true,
            linkPreviewOptions: nil,
            text: FormattedText(entities: [], text: trimmed)
        ))
        do {
            let sent = try await client.sendMessage(chatId: chatID, inputMessageContent: content, options: nil, replyMarkup: nil, replyTo: nil, topicId: nil)
            appendMessage(sent)
        } catch {
            errorMessage = "Не удалось отправить сообщение: \(error.localizedDescription)"
        }
    }

    private func refreshChat(_ chatID: Int64, client: TDLibClient) async {
        if let chat = try? await client.getChat(chatId: chatID) { upsertChat(chat) }
    }

    private func updateChatTitle(_ chatID: Int64, title: String) {
        guard let index = chats.firstIndex(where: { $0.id == String(chatID) }) else { return }
        chats[index].title = title
    }

    private func upsertChat(_ chat: TDLibKit.Chat) {
        let value = Self.makeChat(chat)
        if let index = chats.firstIndex(where: { $0.id == value.id }) { chats[index] = value }
        else { chats.append(value) }
        chats.sort { $0.timestamp > $1.timestamp }
    }

    private func appendMessage(_ message: TDLibKit.Message) {
        let value = Self.makeMessage(message)
        var current = messagesByChat[message.chatId] ?? []
        if let index = current.firstIndex(where: { $0.id == value.id }) { current[index] = value }
        else { current.append(value) }
        current.sort { $0.date < $1.date }
        messagesByChat[message.chatId] = current
        if let index = chats.firstIndex(where: { $0.id == String(message.chatId) }) {
            chats[index].lastMessage = Self.messagePreview(message)
            chats[index].timestamp = Date(timeIntervalSince1970: TimeInterval(message.date))
        }
    }

    private static func makeChat(_ chat: TDLibKit.Chat) -> S1lentGramChat {
        S1lentGramChat(
            id: String(chat.id),
            title: chat.title,
            lastMessage: chat.lastMessage.map(messagePreview) ?? "Нет сообщений",
            timestamp: Date(timeIntervalSince1970: TimeInterval(chat.lastMessage?.date ?? 0)),
            unreadCount: chat.unreadCount,
            isPinned: chat.positions.contains { $0.isPinned }
        )
    }

    private static func makeMessage(_ message: TDLibKit.Message) -> S1lentGramMessage {
        S1lentGramMessage(id: message.id, text: messagePreview(message), date: Date(timeIntervalSince1970: TimeInterval(message.date)), isOutgoing: message.isOutgoing)
    }

    private static func messagePreview(_ message: TDLibKit.Message) -> String {
        switch message.content {
        case .messageText(let value): return value.text.text
        case .messagePhoto: return "Фото"
        case .messageVideo: return "Видео"
        case .messageVoiceNote: return "Голосовое сообщение"
        case .messageAudio: return "Аудио"
        case .messageDocument: return "Файл"
        case .messageSticker: return "Стикер"
        case .messageAnimation: return "GIF"
        default: return "Сообщение"
        }
    }

    private func databasePaths() throws -> (database: URL, files: URL) {
        let root = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        ).appendingPathComponent("S1lentGram/Telegram", isDirectory: true)
        let database = root.appendingPathComponent("database", isDirectory: true)
        let files = root.appendingPathComponent("files", isDirectory: true)
        try FileManager.default.createDirectory(at: database, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: files, withIntermediateDirectories: true)
        return (database, files)
    }

    private func databaseEncryptionKey() throws -> Data {
        if let stored = S1lentGramCredentialStore.read(account: "telegram.database_key"),
           let data = Data(base64Encoded: stored), data.count == 32 {
            return data
        }
        var bytes = [UInt8](repeating: 0, count: 32)
        let status = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        guard status == errSecSuccess else {
            throw S1lentGramCredentialStore.CredentialStoreError.keychainFailure(status)
        }
        let data = Data(bytes)
        try S1lentGramCredentialStore.save(data.base64EncodedString(), account: "telegram.database_key")
        return data
    }
}
