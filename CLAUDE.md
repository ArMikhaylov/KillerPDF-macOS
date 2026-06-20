# MVP-PDFSource — Claude Code Context

## What this project is

Native macOS PDF editor (SwiftUI + PDFKit). MVP port of KillerPDF (originally Windows/WPF/C#).
No external Swift dependencies — only Apple system frameworks.

## Build & run

```bash
swift build          # compile
swift run            # compile + launch GUI
swift build -c release  # optimized build
```

Binary location after build: `.build/debug/MVP-PDFSource`

## Architecture

### State flow
`AppState` (ObservableObject) is the single source of truth, injected via `.environmentObject()` at the root. Views read and write through it; they do not talk to each other directly.

### PDF operations
All PDF work goes through `PDFKit` (Apple framework, no import needed beyond `import PDFKit`):
- `PDFDocument` — load, save, page count
- `PDFPage` — per-page content, annotation add/remove, thumbnail generation
- `PDFView` (`InteractivePDFView` subclass) — rendering, zoom, scroll, text selection
- `PDFAnnotation` — highlights (`.highlight`), text notes (`.freeText`)

### Key files

| File | Responsibility |
|---|---|
| `AppState.swift` | Document state, open/save via NSOpenPanel/NSSavePanel, page navigation target |
| `PDFKitView.swift` | NSViewRepresentable wrapper + `InteractivePDFView` subclass handling mouse events and annotation creation |
| `SidebarView.swift` | Lazy async thumbnail generation via DispatchQueue.global, scrolls to current page |
| `AnnotationToolbar.swift` | Tool buttons (Select / Highlight / Add Note) + ColorPicker |
| `ContentView.swift` | NavigationSplitView layout + drag & drop from Finder |

### Annotation tools

- **Select** — default; click annotation + ⌫ to delete it
- **Highlight** — select text, release mouse → annotation auto-applied; ColorPicker changes color
- **Add Note** — click empty space on page → NSAlert dialog → freeText annotation placed at click point

### Platform target

macOS 13+ (Ventura). Uses `NavigationSplitView`, `ColorPicker`, and `onChange(of:)` single-argument form (macOS 13 API).

## What to watch out for

- `onChange(of:)` two-argument closure `{ old, new in }` is macOS 14+ only — use `{ new in }` form
- `.accent` shorthand ShapeStyle is not available in macOS 13 — use `Color.accentColor` explicitly
- `CGWindowListCreateImage` is obsoleted in macOS 15 — use ScreenCaptureKit for screenshots
- `Task.detached` returning `NSImage` produces Sendable warnings on macOS 13; use `DispatchQueue.global().async` + `withCheckedContinuation` instead
- `InteractivePDFView.applyHighlightToSelection()` runs on a `DispatchQueue.main.asyncAfter` delay — PDFView needs a tick to update `currentSelection` after `mouseUp`
