import SwiftUI

struct AnnotationToolbar: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        HStack(spacing: 6) {
            // Tool buttons
            HStack(spacing: 2) {
                ForEach(AnnotationTool.allCases, id: \.label) { tool in
                    ToolButton(tool: tool)
                }
            }

            Divider().frame(height: 18)

            // Color picker — visible only for highlight tool
            if appState.selectedTool == .highlight {
                ColorPicker("", selection: $appState.highlightColor, supportsOpacity: false)
                    .labelsHidden()
                    .frame(width: 28)
                    .help("Highlight Color")

                Text("Select text to highlight")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if appState.selectedTool == .text {
                Text("Click on the page to add a note")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if appState.selectedTool == .select {
                Text("Click an annotation, then ⌫ to delete it")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            // Page indicator
            if appState.document != nil {
                Text("Page \(appState.currentPage + 1) / \(appState.pageCount)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
        }
    }
}

private struct ToolButton: View {
    let tool: AnnotationTool
    @EnvironmentObject var appState: AppState

    private var isActive: Bool { appState.selectedTool == tool }

    var body: some View {
        Button {
            appState.selectedTool = tool
        } label: {
            Image(systemName: tool.icon)
                .frame(width: 26, height: 26)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .background(
            RoundedRectangle(cornerRadius: 5)
                .fill(isActive ? Color.accentColor.opacity(0.18) : Color.clear)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 5)
                .stroke(isActive ? Color.accentColor : Color.clear, lineWidth: 1)
        )
        .help(tool.label)
        .disabled(appState.document == nil)
    }
}
