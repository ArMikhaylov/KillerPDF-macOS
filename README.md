# MVP-PDFSource

A native macOS PDF editor built with SwiftUI and PDFKit. Inspired by [KillerPDF](https://github.com/SteveTheKiller/KillerPDF) (Windows/WPF), rewritten from scratch for macOS using Apple's native frameworks.

No subscriptions. No accounts. No telemetry.

## Features

- Open PDF via file picker or drag & drop
- Continuous scroll with page thumbnails sidebar
- Highlight selected text with a custom color
- Add text notes anywhere on the page
- Delete annotations (click + Backspace)
- Save PDF with all annotations embedded

## Requirements

- macOS 13 Ventura or later
- Xcode 15+ or Swift 5.9+ CLI tools

## Build & Run

**From the terminal:**
```bash
git clone https://github.com/ArMikhaylov/MVP-PDFSource
cd MVP-PDFSource
swift run
```

**In Xcode:**
```bash
open Package.swift
```
Press ▶ Run (⌘R).

## Project Structure

```
Sources/MVP-PDFSource/
├── MVPPDFSourceApp.swift    # App entry point, menu commands
├── AppState.swift           # Central state + PDF open/save logic
├── ContentView.swift        # Main window layout + drag & drop
├── PDFKitView.swift         # PDF renderer + annotation tools
├── SidebarView.swift        # Page thumbnails sidebar
└── AnnotationToolbar.swift  # Tool selection toolbar
```

## Tech Stack

| Layer | Technology |
|---|---|
| UI | SwiftUI (macOS 13+) |
| PDF rendering | PDFKit (Apple) |
| State | ObservableObject / @Published |
| No external dependencies | Swift Package Manager |

## License

MIT
