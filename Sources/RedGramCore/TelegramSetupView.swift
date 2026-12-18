import SwiftUI

public struct S1lentGramTelegramSetupView: View {
    @State private var apiID = ""
    @State private var apiHash = ""
    @State private var message: String?
    @State private var isSaved = false

    public init() {}

    public var body: some View {
        Form {
            Section("Данные приложения Telegram") {
                TextField("API ID", text: $apiID)
                    .keyboardType(.numberPad)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                SecureField("API Hash", text: $apiHash)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                Button("Сохранить данные") {
                    saveCredentials()
                }
                .disabled(!isValid)
            }

            Section("Где получить данные") {
                Text("Создай собственные API credentials на официальном сайте Telegram. Для этого потребуется войти в свой Telegram-аккаунт.")
                Link(destination: URL(string: "https://my.telegram.org/apps")!) {
                    Label("Открыть my.telegram.org/apps", systemImage: "safari")
                }
            }

            Section("Безопасность") {
                Label("API ID и API Hash сохраняются в Keychain iOS.", systemImage: "lock.shield")
                Text("Не отправляй эти значения в чат и не добавляй их в GitHub. Код входа и пароль двухэтапной проверки будут вводиться только в самом S1lentGram на следующих этапах.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            if isSaved {
                Section {
                    Label("Данные приложения сохранены на этом устройстве.", systemImage: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                }
            }
        }
        .navigationTitle("Подключение Telegram")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: loadCredentials)
        .alert("Telegram", isPresented: Binding(
            get: { message != nil },
            set: { if !$0 { message = nil } }
        )) {
            Button("ОК", role: .cancel) { message = nil }
        } message: {
            Text(message ?? "")
        }
    }

    private var isValid: Bool {
        let trimmedID = apiID.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedHash = apiHash.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmedID.isEmpty &&
            trimmedID.allSatisfy(\.isNumber) &&
            Int32(trimmedID) != nil &&
            trimmedHash.count == 32 &&
            trimmedHash.allSatisfy(\.isHexDigit)
    }

    private func loadCredentials() {
        apiID = S1lentGramCredentialStore.read(account: "telegram.api_id") ?? ""
        apiHash = S1lentGramCredentialStore.read(account: "telegram.api_hash") ?? ""
        isSaved = isValid
    }

    private func saveCredentials() {
        do {
            try S1lentGramCredentialStore.save(
                apiID.trimmingCharacters(in: .whitespacesAndNewlines),
                account: "telegram.api_id"
            )
            try S1lentGramCredentialStore.save(
                apiHash.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
                account: "telegram.api_hash"
            )
            isSaved = true
            message = "Данные приложения сохранены в Keychain."
        } catch {
            isSaved = false
            message = error.localizedDescription
        }
    }
}
