import Foundation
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

    private var manager: TDLibClientManager?
    private var client: TDLibClient?
    private var didSendParameters = false

    public init() {}

    public func start() async {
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
                guard case .updateAuthorizationState(let authorizationUpdate) = update else { return }
                let authorizationState = authorizationUpdate.authorizationState
                Task { @MainActor [weak self] in
                    await self?.handle(authorizationState, client: client, apiID: apiID, apiHash: apiHash, paths: paths, key: key)
                }
            }
            client = newClient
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
            step = .failed("Введи номер телефона в международном формате, начиная с +.")
            return
        }
        do {
            try await client.setAuthenticationPhoneNumber(phoneNumber: value, settings: nil)
        } catch {
            step = .failed(error.localizedDescription)
        }
    }

    public func submitCode() async {
        guard let client else { return }
        let value = code.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return }
        do {
            try await client.checkAuthenticationCode(code: value)
            code = ""
        } catch {
            step = .failed(error.localizedDescription)
        }
    }

    public func submitPassword() async {
        guard let client else { return }
        guard !password.isEmpty else { return }
        do {
            try await client.checkAuthenticationPassword(password: password)
            password = ""
        } catch {
            step = .failed(error.localizedDescription)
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
                step = .failed(error.localizedDescription)
            }
        case .authorizationStateWaitPhoneNumber:
            step = .waitingForPhone
        case .authorizationStateWaitCode:
            step = .waitingForCode
        case .authorizationStateWaitPassword:
            step = .waitingForPassword
        case .authorizationStateReady:
            step = .ready
        case .authorizationStateWaitEmailAddress:
            step = .unsupported("Telegram запрашивает адрес электронной почты. Этот вариант авторизации пока не реализован.")
        case .authorizationStateWaitEmailCode:
            step = .unsupported("Telegram отправил код на почту. Ввод почтового кода пока не реализован.")
        case .authorizationStateWaitRegistration:
            step = .unsupported("Для этого номера требуется регистрация нового аккаунта. Этот шаг пока не реализован.")
        case .authorizationStateWaitOtherDeviceConfirmation:
            step = .unsupported("Telegram ожидает подтверждение входа на другом устройстве.")
        case .authorizationStateWaitPremiumPurchase:
            step = .unsupported("Telegram требует подтверждение Premium для продолжения входа.")
        case .authorizationStateLoggingOut, .authorizationStateClosing, .authorizationStateClosed:
            step = .notStarted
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
