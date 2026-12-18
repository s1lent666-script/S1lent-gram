import SwiftUI

public struct S1lentGramTelegramLoginView: View {
    @ObservedObject private var session: S1lentGramTelegramSession

    public init(session: S1lentGramTelegramSession) {
        self.session = session
    }

    public var body: some View {
        Form {
            Section("Состояние") {
                HStack(spacing: 10) {
                    if session.step == .starting {
                        ProgressView()
                    } else {
                        Image(systemName: session.step == .ready ? "checkmark.circle.fill" : "paperplane.circle")
                            .foregroundStyle(session.step == .ready ? .green : .secondary)
                    }
                    Text(statusText)
                }
                if case .failed(let error) = session.step {
                    Text(error).font(.footnote).foregroundStyle(.red)
                }
                if let error = session.errorMessage {
                    Text(error).font(.footnote).foregroundStyle(.red)
                }
            }

            switch session.step {
            case .notStarted, .failed:
                Section {
                    Button("Начать подключение") {
                        Task { await session.start() }
                    }
                }
            case .starting:
                Section {
                    Text("Запускаем TDLib и подготавливаем защищённую локальную базу.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            case .waitingForPhone:
                Section("Номер Telegram") {
                    TextField("+358…", text: $session.phoneNumber)
                        .keyboardType(.phonePad)
                    Button("Отправить код") {
                        Task { await session.submitPhone() }
                    }
                }
            case .waitingForCode:
                Section("Код подтверждения") {
                    TextField("Код из Telegram", text: $session.code)
                        .keyboardType(.numberPad)
                    Button("Подтвердить код") {
                        Task { await session.submitCode() }
                    }
                }
            case .waitingForPassword:
                Section("Двухэтапная проверка") {
                    SecureField("Пароль Telegram", text: $session.password)
                    Button("Войти") {
                        Task { await session.submitPassword() }
                    }
                }
            case .ready:
                Section {
                    Label("Telegram авторизован.", systemImage: "checkmark.seal.fill")
                        .foregroundStyle(.green)
                    Text("Список чатов загружен: \(session.chats.count). Перейди во вкладку «Чаты».")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            case .unsupported(let detail):
                Section("Дополнительный шаг") {
                    Text(detail).font(.footnote).foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("Вход в Telegram")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var statusText: String {
        switch session.step {
        case .notStarted: return "Не подключено"
        case .starting: return "Подключаем TDLib…"
        case .waitingForPhone: return "Ожидается номер телефона"
        case .waitingForCode: return "Ожидается код подтверждения"
        case .waitingForPassword: return "Ожидается пароль 2FA"
        case .ready: return "Подключено"
        case .unsupported: return "Требуется дополнительный шаг"
        case .failed: return "Не удалось подключиться"
        }
    }
}
