import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        NavigationSplitView {
            SidebarView()
                .navigationSplitViewColumnWidth(min: 110, ideal: 150, max: 200)
        } detail: {
            VStack(spacing: 0) {
                AnnotationToolbar()
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color(NSColor.windowBackgroundColor))
                Divider()

                if appState.document != nil {
                    PDFKitView()
                } else {
                    DropZoneView()
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    appState.openFilePicker()
                } label: {
                    Label("Open", systemImage: "folder.badge.plus")
                }
                .help("Open PDF (⌘O)")
            }
            ToolbarItem(placement: .primaryAction) {
                Button {
                    appState.savePDF()
                } label: {
                    Label("Save", systemImage: "square.and.arrow.down")
                }
                .help("Save PDF (⌘S)")
                .disabled(appState.document == nil)
            }
        }
        .navigationTitle(appState.document != nil ? appState.fileName : "MVP-PDFSource")
    }
}

struct DropZoneView: View {
    @EnvironmentObject var appState: AppState
    @State private var isTargeted = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(
                    isTargeted ? Color.accentColor : Color.secondary.opacity(0.3),
                    style: StrokeStyle(lineWidth: 2, dash: [8])
                )
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(isTargeted ? Color.accentColor.opacity(0.06) : Color.clear)
                )
                .padding(40)

            VStack(spacing: 16) {
                Image(systemName: "doc.richtext")
                    .font(.system(size: 56))
                    .foregroundStyle(isTargeted ? Color.accentColor : Color.secondary)

                Text("Drop a PDF here")
                    .font(.title2.weight(.medium))
                    .foregroundStyle(.secondary)

                Text("or")
                    .foregroundStyle(.tertiary)

                Button("Open PDF…") { appState.openFilePicker() }
                    .controlSize(.large)
                    .buttonStyle(.borderedProminent)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onDrop(of: [.fileURL], isTargeted: $isTargeted, perform: handleDrop)
    }

    private func handleDrop(_ providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first else { return false }
        provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, _ in
            let url: URL?
            if let u = item as? URL {
                url = u
            } else if let data = item as? Data {
                url = URL(dataRepresentation: data, relativeTo: nil)
            } else {
                url = nil
            }
            guard let url, url.pathExtension.lowercased() == "pdf" else { return }
            DispatchQueue.main.async { appState.loadPDF(from: url) }
        }
        return true
    }
}
