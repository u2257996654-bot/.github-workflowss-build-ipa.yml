import Foundation
import SwiftUI

struct ArchivedMessage: Codable, Identifiable {
    var id = UUID()
    var chatName: String
    var text: String
    var date: Date = .now
}

@MainActor
final class ZetGramStore: ObservableObject {
    @AppStorage("zetgram.demoBalance") var demoBalance: Double = 1250
    @AppStorage("zetgram.ghostOnline") var hideOnline: Bool = true
    @AppStorage("zetgram.ghostRead") var hideReadStatus: Bool = false
    @AppStorage("zetgram.localArchive") var archiveEnabled: Bool = true
    @AppStorage("zetgram.visualPremium") var visualPremium: Bool = true

    @Published var messages: [ArchivedMessage] = [] {
        didSet { saveArchive() }
    }

    private let archiveURL: URL = {
        let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ZetGram", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appendingPathComponent("archive.json")
    }()

    init() { loadArchive() }

    func addDemoMessage() {
        guard archiveEnabled else { return }
        messages.insert(ArchivedMessage(chatName: "Избранное", text: "Тестовое сообщение для локального архива"), at: 0)
    }

    func saveArchive() {
        guard archiveEnabled, let data = try? JSONEncoder().encode(messages) else { return }
        try? data.write(to: archiveURL, options: .atomic)
    }

    func loadArchive() {
        guard let data = try? Data(contentsOf: archiveURL),
              let decoded = try? JSONDecoder().decode([ArchivedMessage].self, from: data) else { return }
        messages = decoded
    }

    func backupURL() -> URL? {
        guard let data = try? JSONEncoder().encode(messages) else { return nil }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("ZetGram-Backup.json")
        do { try data.write(to: url, options: .atomic); return url } catch { return nil }
    }
}
