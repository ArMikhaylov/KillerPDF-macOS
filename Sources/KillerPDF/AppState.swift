import SwiftUI
import PDFKit
import UniformTypeIdentifiers

enum AnnotationTool: CaseIterable {
    case select, highlight, text

    var icon: String {
        switch self {
        case .select:    return "arrow.up.left"
        case .highlight: return "highlighter"
        case .text:      return "text.bubble"
        }
    }

    var label: String {
        switch self {
        case .select:    return "Select"
        case .highlight: return "Highlight"
        case .text:      return "Add Note"
        }
    }
}

@MainActor
final class AppState: ObservableObject {
    @Published var document: PDFDocument?
    @Published var currentPage: Int = 0
    @Published var pageCount: Int = 0
    @Published var selectedTool: AnnotationTool = .select
    @Published var highlightColor: Color = Color(nsColor: NSColor(red: 1, green: 0.9, blue: 0, alpha: 1))
    @Published var fileName: String = ""
    @Published var targetPage: Int? = nil

    func openFilePicker() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [UTType.pdf]
        panel.allowsMultipleSelection = false
        if panel.runModal() == .OK, let url = panel.url {
            loadPDF(from: url)
        }
    }

    func loadPDF(from url: URL) {
        guard let doc = PDFDocument(url: url) else { return }
        document = doc
        pageCount = doc.pageCount
        currentPage = 0
        fileName = url.lastPathComponent
    }

    func savePDF() {
        guard let document else { return }
        let panel = NSSavePanel()
        panel.allowedContentTypes = [UTType.pdf]
        panel.nameFieldStringValue = fileName.isEmpty ? "document.pdf" : fileName
        if panel.runModal() == .OK, let url = panel.url {
            document.write(to: url)
        }
    }

    func goToPage(_ index: Int) {
        targetPage = index
    }
}
