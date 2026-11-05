import SwiftUI

@main
struct GhiChuMauApp: App {
    @StateObject private var store = NotesStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .tint(Color(red: 0.24, green: 0.43, blue: 0.82))
        }
    }
}
