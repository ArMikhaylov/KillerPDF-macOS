import SwiftUI
import PDFKit

struct SidebarView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        Group {
            if let document = appState.document {
                ScrollViewReader { proxy in
                    List(0..<appState.pageCount, id: \.self) { index in
                        PageThumbnailRow(
                            document: document,
                            index: index,
                            isSelected: appState.currentPage == index
                        )
                        .id(index)
                        .listRowInsets(EdgeInsets(top: 4, leading: 6, bottom: 4, trailing: 6))
                        .onTapGesture { appState.goToPage(index) }
                    }
                    .listStyle(.sidebar)
                    .onChange(of: appState.currentPage) { newPage in
                        withAnimation(.easeInOut(duration: 0.2)) {
                            proxy.scrollTo(newPage, anchor: .center)
                        }
                    }
                }
            } else {
                VStack {
                    Text("No PDF open")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle("Pages")
    }
}

struct PageThumbnailRow: View {
    let document: PDFDocument
    let index: Int
    let isSelected: Bool

    @State private var thumbnail: NSImage?

    var body: some View {
        VStack(spacing: 4) {
            Group {
                if let thumbnail {
                    Image(nsImage: thumbnail)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                } else {
                    Rectangle()
                        .fill(Color.secondary.opacity(0.15))
                        .aspectRatio(0.77, contentMode: .fit)
                        .overlay(
                            ProgressView()
                                .scaleEffect(0.6)
                        )
                }
            }
            .frame(maxWidth: .infinity)
            .cornerRadius(3)
            .shadow(color: .black.opacity(0.12), radius: 2, x: 0, y: 1)
            .overlay(
                RoundedRectangle(cornerRadius: 3)
                    .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
            )

            Text("\(index + 1)")
                .font(.caption2)
                .monospacedDigit()
                .foregroundStyle(isSelected ? Color.accentColor : .secondary)
        }
        .task(id: index) {
            guard thumbnail == nil else { return }
            thumbnail = await withCheckedContinuation { continuation in
                DispatchQueue.global(qos: .utility).async {
                    let img = document.page(at: self.index)?.thumbnail(
                        of: CGSize(width: 120, height: 160),
                        for: .cropBox
                    )
                    continuation.resume(returning: img)
                }
            }
        }
    }
}
