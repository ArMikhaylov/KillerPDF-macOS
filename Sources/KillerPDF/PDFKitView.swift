import SwiftUI
import PDFKit

struct PDFKitView: NSViewRepresentable {
    @EnvironmentObject var appState: AppState

    func makeCoordinator() -> Coordinator { Coordinator(appState: appState) }

    func makeNSView(context: Context) -> InteractivePDFView {
        let pdfView = InteractivePDFView()
        pdfView.displayMode = .singlePageContinuous
        pdfView.autoScales = true
        pdfView.displayDirection = .vertical
        pdfView.displaysPageBreaks = true
        pdfView.delegate = context.coordinator

        NotificationCenter.default.addObserver(
            context.coordinator,
            selector: #selector(Coordinator.pageChanged(_:)),
            name: .PDFViewPageChanged,
            object: pdfView
        )

        context.coordinator.pdfView = pdfView
        return pdfView
    }

    func updateNSView(_ pdfView: InteractivePDFView, context: Context) {
        if pdfView.document !== appState.document {
            pdfView.document = appState.document
        }

        pdfView.currentTool = appState.selectedTool
        pdfView.highlightNSColor = NSColor(appState.highlightColor)

        // Navigate to a requested page
        if let target = appState.targetPage,
           let doc = pdfView.document,
           let page = doc.page(at: target) {
            pdfView.go(to: page)
            DispatchQueue.main.async { appState.targetPage = nil }
        }
    }

    // MARK: - Coordinator

    final class Coordinator: NSObject, PDFViewDelegate {
        let appState: AppState
        weak var pdfView: InteractivePDFView?

        init(appState: AppState) { self.appState = appState }

        @objc func pageChanged(_ notification: Notification) {
            guard let pdfView = notification.object as? PDFView,
                  let page = pdfView.currentPage,
                  let document = pdfView.document else { return }
            let index = document.index(for: page)
            DispatchQueue.main.async { self.appState.currentPage = index }
        }
    }
}

// MARK: - InteractivePDFView

final class InteractivePDFView: PDFView {
    var currentTool: AnnotationTool = .select
    var highlightNSColor: NSColor = NSColor(red: 1, green: 0.9, blue: 0, alpha: 1)

    private var lastClickedAnnotation: PDFAnnotation?

    override var acceptsFirstResponder: Bool { true }

    override func mouseDown(with event: NSEvent) {
        let viewPoint = convert(event.locationInWindow, from: nil)

        // In select mode, track what annotation was clicked for deletion
        if currentTool == .select,
           let page = page(for: viewPoint, nearest: true) {
            let pagePoint = convert(viewPoint, to: page)
            lastClickedAnnotation = page.annotation(at: pagePoint)
        } else {
            lastClickedAnnotation = nil
        }

        switch currentTool {
        case .select, .highlight:
            super.mouseDown(with: event)
        case .text:
            super.mouseDown(with: event)
            // Only add a note if clicking on empty space
            if lastClickedAnnotation == nil {
                addTextNote(at: event)
            }
        }
    }

    override func mouseUp(with event: NSEvent) {
        super.mouseUp(with: event)

        // Auto-apply highlight after user finishes selecting text
        if currentTool == .highlight {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
                self?.applyHighlightToSelection()
            }
        }
    }

    override func keyDown(with event: NSEvent) {
        // Backspace (51) or Delete (117) removes the last-clicked annotation
        if event.keyCode == 51 || event.keyCode == 117,
           let annotation = lastClickedAnnotation {
            annotation.page?.removeAnnotation(annotation)
            lastClickedAnnotation = nil
            return
        }
        super.keyDown(with: event)
    }

    // MARK: Private helpers

    private func applyHighlightToSelection() {
        guard let selection = currentSelection else { return }
        let pages = selection.pages
        guard !pages.isEmpty else { return }

        for page in pages {
            let bounds = selection.bounds(for: page)
            guard bounds.width > 2 else { continue }
            let annotation = PDFAnnotation(bounds: bounds, forType: .highlight, withProperties: nil)
            annotation.color = highlightNSColor.withAlphaComponent(0.4)
            page.addAnnotation(annotation)
        }
        clearSelection()
    }

    private func addTextNote(at event: NSEvent) {
        let viewPoint = convert(event.locationInWindow, from: nil)
        guard let page = page(for: viewPoint, nearest: true) else { return }
        let pagePoint = convert(viewPoint, to: page)

        // Build a simple input dialog
        let alert = NSAlert()
        alert.messageText = "Add Text Note"
        alert.informativeText = "Enter the note text:"
        alert.addButton(withTitle: "Add")
        alert.addButton(withTitle: "Cancel")

        let scrollView = NSScrollView(frame: NSRect(x: 0, y: 0, width: 300, height: 80))
        scrollView.borderType = .bezelBorder
        let textView = NSTextView(frame: scrollView.bounds)
        textView.isEditable = true
        textView.isRichText = false
        textView.font = NSFont.systemFont(ofSize: 13)
        scrollView.documentView = textView
        scrollView.hasVerticalScroller = true
        alert.accessoryView = scrollView

        // Focus the text field automatically
        alert.window.initialFirstResponder = textView

        guard alert.runModal() == .alertFirstButtonReturn else { return }
        let text = textView.string.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }

        let lineCount = max(1, text.components(separatedBy: "\n").count)
        let height = CGFloat(lineCount) * 16 + 12
        let noteBounds = CGRect(x: pagePoint.x, y: pagePoint.y - height, width: 200, height: height)

        let annotation = PDFAnnotation(bounds: noteBounds, forType: .freeText, withProperties: nil)
        annotation.font = NSFont.systemFont(ofSize: 11)
        annotation.fontColor = .black
        annotation.color = NSColor(red: 1.0, green: 0.97, blue: 0.55, alpha: 0.95)
        annotation.contents = text
        page.addAnnotation(annotation)
    }
}
