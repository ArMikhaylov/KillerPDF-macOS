import SwiftUI

@main
struct MVPPDFSourceApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .frame(minWidth: 860, minHeight: 600)
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified(showsTitle: true))
        .commands {
            CommandGroup(replacing: .newItem) { }
            CommandGroup(after: .newItem) {
                Button("Open PDF…") { appState.openFilePicker() }
                    .keyboardShortcut("o", modifiers: .command)

                Divider()

                Button("Save PDF") { appState.savePDF() }
                    .keyboardShortcut("s", modifiers: .command)
                    .disabled(appState.document == nil)
            }
        }
    }
}
