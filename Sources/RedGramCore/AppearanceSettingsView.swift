import SwiftUI
import UniformTypeIdentifiers

public struct S1lentGramSettingsView: View {
    @ObservedObject private var appearance: S1lentGramAppearance
    @ObservedObject private var telegramSession: S1lentGramTelegramSession
    @State private var isFontImporterPresented = false
    @State private var message: String?

    public init(appearance: S1lentGramAppearance, telegramSession: S1lentGramTelegramSession) {
        self.appearance = appearance
        self.telegramSession = telegramSession
    }

    private var accentBinding: Binding<Color> {
        Binding(
            get: { appearance.accentColor },
            set: { appearance.accentHex = Self.hex(from: $0) }
        )
    }

    public var body: some View {
        NavigationStack {
            Form {
                Section("Аккаунт") {
                    NavigationLink {
                        S1lentGramTelegramSetupView()
                    } label: {
                        Label("API credentials", systemImage: "key.horizontal")
                    }
                    NavigationLink {
                        S1lentGramTelegramLoginView(session: telegramSession)
                    } label: {
                        Label("Войти в Telegram", systemImage: "paperplane")
                    }
                    Text("Сначала сохрани API credentials, затем начни вход в свой Telegram-аккаунт.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Цвет интерфейса") {
                    ColorPicker("Основной цвет S1lentGram", selection: accentBinding, supportsOpacity: false)
                    HStack {
                        Text("Предпросмотр")
                        Spacer()
                        Circle().fill(appearance.accentColor).frame(width: 28, height: 28)
                        Text(appearance.accentHex.uppercased())
                            .font(.system(.caption, design: .monospaced))
                            .foregroundStyle(.secondary)
                    }
                    Button("Вернуть стандартный красный") {
                        appearance.accentHex = "#E53935"
                    }
                    .foregroundStyle(appearance.accentColor)
                }

                Section("Физика интерфейса") {
                    Toggle("Gravitation", isOn: $appearance.gravityEnabled)
                        .tint(appearance.accentColor)
                    Text("Встряхни iPhone — элементы разлетятся. Наклоняй телефон, чтобы менять направление падения. Встряхни ещё раз, чтобы вернуть интерфейс.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Шрифт") {
                    Button {
                        isFontImporterPresented = true
                    } label: {
                        Label("Установить шрифт из файла", systemImage: "textformat")
                    }
                    .foregroundStyle(appearance.accentColor)

                    if let fontName = appearance.customFontName {
                        LabeledContent("Активный шрифт", value: fontName)
                        Button("Сбросить шрифт") {
                            appearance.customFontName = nil
                        }
                        .foregroundStyle(appearance.accentColor)
                    } else {
                        Text("Используется системный шрифт.")
                            .foregroundStyle(.secondary)
                    }
                    Text("Поддерживаются .ttf и .otf. Шрифт применяется ко всему интерфейсу.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Настройки")
        }
        .fileImporter(
            isPresented: $isFontImporterPresented,
            allowedContentTypes: [.font, UTType(filenameExtension: "ttf") ?? .data,
                                  UTType(filenameExtension: "otf") ?? .data],
            allowsMultipleSelection: false
        ) { result in
            do {
                guard let url = try result.get().first else { return }
                try appearance.installFont(from: url)
                message = "Шрифт установлен."
            } catch {
                message = error.localizedDescription
            }
        }
        .alert("Шрифты", isPresented: Binding(
            get: { message != nil },
            set: { if !$0 { message = nil } }
        )) {
            Button("ОК", role: .cancel) { message = nil }
        } message: {
            Text(message ?? "")
        }
        .tint(appearance.accentColor)
    }

    private static func hex(from color: Color) -> String {
        let uiColor = UIColor(color)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        uiColor.getRed(&red, green: &green, blue: &blue, alpha: nil)
        return String(format: "#%02X%02X%02X",
                      Int(red * 255), Int(green * 255), Int(blue * 255))
    }
}
