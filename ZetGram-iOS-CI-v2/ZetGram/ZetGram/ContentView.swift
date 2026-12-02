import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject private var store: ZetGramStore
    @State private var selectedTab = 0
    @State private var showBackup = false
    @State private var backupURL: URL?
    @State private var showBackupError = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color.black, Color(red: 0.08, green: 0.09, blue: 0.11), .black],
                           startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
            VStack(spacing: 0) {
                header
                TabView(selection: $selectedTab) {
                    home.tag(0)
                    archive.tag(1)
                    settings.tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                bottomBar
            }
        }
        .tint(Color(white: 0.88))
        .fileExporter(isPresented: $showBackup, document: BackupDocument(url: backupURL),
                      contentType: .json, defaultFilename: "ZetGram-Backup") { result in
            if case .failure = result { showBackupError = true }
        }
        .alert("Не удалось создать резервную копию", isPresented: $showBackupError) {
            Button("OK", role: .cancel) {}
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(LinearGradient(colors: [.white.opacity(0.35), .black], startPoint: .topLeading, endPoint: .bottomTrailing))
                Image(systemName: "sparkle").font(.title2).foregroundStyle(.white)
            }.frame(width: 42, height: 42).overlay(Circle().stroke(.white.opacity(0.5), lineWidth: 1))
            VStack(alignment: .leading, spacing: 1) {
                Text("ZetGram").font(.system(size: 23, weight: .semibold, design: .serif))
                Text("PRIVATE • PERSONAL EDITION").font(.system(size: 9, weight: .medium, design: .rounded)).tracking(2).foregroundStyle(.gray)
            }
            Spacer()
            Image(systemName: "magnifyingglass").font(.title3)
            Image(systemName: "ellipsis").font(.title3).padding(.leading, 8)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 14)
    }

    private var home: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                ZStack(alignment: .bottomLeading) {
                    RoundedRectangle(cornerRadius: 24).fill(LinearGradient(colors: [Color(white: 0.22), .black], startPoint: .topLeading, endPoint: .bottomTrailing))
                    VStack(alignment: .leading, spacing: 8) {
                        Text("ZetGram").font(.system(size: 38, weight: .bold, design: .serif))
                        Text("ТВОЁ ПРОСТРАНСТВО. ТВОИ ПРАВИЛА.").font(.caption2).tracking(2).foregroundStyle(.gray)
                        Text("Личный интерфейс и настройки приватности").font(.subheadline).foregroundStyle(.white.opacity(0.8))
                    }.padding(22)
                    Image(systemName: "moon.stars.fill").font(.system(size: 95)).foregroundStyle(.white.opacity(0.07)).offset(x: 210, y: -30)
                }.frame(height: 190).overlay(RoundedRectangle(cornerRadius: 24).stroke(.white.opacity(0.15)))
                HStack(spacing: 12) {
                    metric("Визуальный баланс", value: "\(Int(store.demoBalance)) Z", icon: "sparkles")
                    metric("Статус", value: store.visualPremium ? "PREMIUM" : "STANDARD", icon: "crown")
                }
                sectionTitle("БЫСТРЫЕ ДЕЙСТВИЯ")
                HStack {
                    action("Архив", icon: "archivebox") { selectedTab = 1 }
                    action("Резервная копия", icon: "externaldrive") { createBackup() }
                    action("Приватность", icon: "eye.slash") { selectedTab = 2 }
                }
                sectionTitle("ДЕМО-ЧАТ")
                VStack(alignment: .leading, spacing: 10) {
                    HStack { Circle().fill(.gray).frame(width: 9, height: 9); Text("Избранное").font(.headline); Spacer(); Text("пример").font(.caption).foregroundStyle(.gray) }
                    Text("Это демонстрационный экран. Для реальных чатов подключается собственный сервер или официальный API.").font(.subheadline).foregroundStyle(.gray)
                    Button { store.addDemoMessage() } label: {
                        Label("Добавить тестовое сообщение в архив", systemImage: "plus")
                            .font(.subheadline.weight(.semibold)).frame(maxWidth: .infinity).padding(12)
                            .background(.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 12))
                    }.buttonStyle(.plain)
                }.padding(16).background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 18))
            }.padding(18)
        }
    }

    private var archive: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                sectionTitle("ЛОКАЛЬНЫЙ АРХИВ")
                Text("Здесь хранятся только сообщения, которые ZetGram получил и сохранил до удаления. Архив не может вернуть сообщения с серверов Telegram или показать их собеседнику.").font(.subheadline).foregroundStyle(.gray)
                if store.messages.isEmpty {
                    ContentUnavailableView("Архив пока пуст", systemImage: "archivebox", description: Text("Добавь тестовое сообщение на главном экране или подключи источник сообщений с явным разрешением."))
                } else {
                    ForEach(store.messages) { item in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack { Text(item.chatName).font(.headline); Spacer(); Text(item.date, style: .date).font(.caption).foregroundStyle(.gray) }
                            Text(item.text).font(.body)
                        }.padding(14).frame(maxWidth: .infinity, alignment: .leading)
                            .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14))
                    }
                }
                Button { createBackup() } label: {
                    Label("Экспортировать резервную копию", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity).padding(14).background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
                }.buttonStyle(.plain)
            }.padding(18)
        }
    }

    private var settings: some View {
        Form {
            Section("GHOST MODE") {
                Toggle("Скрывать мой онлайн-статус в интерфейсе", isOn: $store.hideOnline)
                Toggle("Не показывать локальную отметку прочтения", isOn: $store.hideReadStatus)
                Text("Это настройки интерфейса-прототипа. Они не меняют серверные настройки Telegram и не гарантируют скрытие статуса или прочтения.").font(.caption).foregroundStyle(.secondary)
            }
            Section("PERSONAL PREMIUM") {
                Toggle("Полное визуальное Premium", isOn: $store.visualPremium)
                HStack { Text("Демонстрационный баланс"); Spacer(); Text("\(Int(store.demoBalance)) Z").monospacedDigit() }
                Slider(value: $store.demoBalance, in: 0...10000, step: 50)
                Text("Баланс демонстрационный: он не является деньгами, NFT или реальными активами.").font(.caption).foregroundStyle(.secondary)
            }
            Section("АРХИВ И РЕЗЕРВНАЯ КОПИЯ") {
                Toggle("Сохранять локальный архив", isOn: $store.archiveEnabled)
                Button(action: { createBackup() }) { Label("Создать резервную копию JSON", systemImage: "externaldrive") }
                Button(role: .destructive) { store.messages.removeAll() } label: { Label("Очистить локальный архив", systemImage: "trash") }
            }
            Section("О ПРИЛОЖЕНИИ") {
                LabeledContent("Название", value: "ZetGram")
                LabeledContent("Версия прототипа", value: "0.1")
                LabeledContent("Подключение чатов", value: "Не настроено")
            }
        }
        .scrollContentBackground(.hidden)
    }

    private var bottomBar: some View {
        HStack {
            tab("message.fill", title: "Главная", index: 0)
            tab("archivebox.fill", title: "Архив", index: 1)
            tab("gearshape.fill", title: "Настройки", index: 2)
        }.padding(.top, 10).padding(.bottom, 8).background(.black.opacity(0.85))
    }

    private func tab(_ icon: String, title: String, index: Int) -> some View {
        Button { selectedTab = index } label: {
            VStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 18))
                Text(title).font(.caption2)
            }.foregroundStyle(selectedTab == index ? .white : .gray).frame(maxWidth: .infinity)
        }.buttonStyle(.plain)
    }

    private func metric(_ title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon).foregroundStyle(.white.opacity(0.75))
            Text(value).font(.title3.weight(.bold)).lineLimit(1).minimumScaleFactor(0.7)
            Text(title).font(.caption).foregroundStyle(.gray)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(15)
            .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title).font(.caption.weight(.bold)).tracking(2).foregroundStyle(.gray)
    }

    private func action(_ title: String, icon: String, perform: @escaping () -> Void) -> some View {
        Button(action: perform) {
            VStack(spacing: 8) {
                Image(systemName: icon).font(.title3)
                Text(title).font(.caption2).multilineTextAlignment(.center)
            }.foregroundStyle(.white).frame(maxWidth: .infinity).padding(.vertical, 13)
                .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 14))
        }.buttonStyle(.plain)
    }

    private func createBackup() {
        guard let url = store.backupURL() else { showBackupError = true; return }
        backupURL = url
        showBackup = true
    }
}

struct BackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var url: URL?
    init(url: URL?) { self.url = url }
    init(configuration: ReadConfiguration) throws { url = nil }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        guard let url, let data = try? Data(contentsOf: url) else {
            throw CocoaError(.fileReadNoSuchFile)
        }
        return FileWrapper(regularFileWithContents: data)
    }
}
