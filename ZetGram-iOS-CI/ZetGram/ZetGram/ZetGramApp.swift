import SwiftUI

@main
struct ZetGramApp: App {
    @StateObject private var store = ZetGramStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }
}
