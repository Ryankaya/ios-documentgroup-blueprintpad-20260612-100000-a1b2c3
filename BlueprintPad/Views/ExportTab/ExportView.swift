import SwiftUI

struct ExportView: View {
    @ObservedObject var canvasVM: CanvasViewModel
    @ObservedObject var exportVM: ExportViewModel
    @Binding var document: BlueprintDocument
    @State private var canvasSize: CGSize = CGSize(width: 390, height: 600)

    var body: some View {
        NavigationStack {
            List {
                Section("Export Formats") {
                    ExportFormatRow(
                        icon: "doc.richtext",
                        title: "PDF Document",
                        subtitle: "Vector-quality • print-ready",
                        color: Color.red
                    ) {
                        exportVM.exportAsPDF(
                            elements: canvasVM.elements,
                            canvasSize: canvasSize,
                            title: document.canvas.title
                        )
                    }

                    ExportFormatRow(
                        icon: "photo",
                        title: "PNG Image",
                        subtitle: "Raster • 1× resolution",
                        color: Color.green
                    ) {
                        exportVM.exportAsPNG(
                            elements: canvasVM.elements,
                            canvasSize: canvasSize
                        )
                    }

                    ExportFormatRow(
                        icon: "curlybraces",
                        title: "JSON Data",
                        subtitle: "Raw canvas data • importable",
                        color: Color.orange
                    ) {
                        exportVM.exportAsJSON(canvas: document.canvas)
                    }
                }

                Section("Document Info") {
                    LabeledContent("Title", value: document.canvas.title)
                    LabeledContent("Elements", value: "\(document.canvas.elements.count)")
                    LabeledContent("Format Version", value: "\(document.canvas.version)")
                    LabeledContent("Created", value: document.canvas.createdAt.formatted(date: .abbreviated, time: .shortened))
                    LabeledContent("File Type", value: "com.ryankaya.blueprint (.blueprint)")
                }

                Section("About FileDocument") {
                    InfoRow(icon: "doc.badge.gearshape",
                            text: "BlueprintPad uses SwiftUI's FileDocument protocol to enable automatic iCloud save, Files.app access, and document-based undo/redo — all with zero UIDocument boilerplate.")
                    InfoRow(icon: "arrow.triangle.2.circlepath",
                            text: "DocumentGroup wraps the entire app, letting iOS manage new/open/save lifecycles. readableContentTypes declares .blueprint (com.ryankaya.blueprint), a custom UTType exported in Info.plist.")
                    InfoRow(icon: "externaldrive.connected.to.line.below",
                            text: "Files are stored as pretty-printed JSON. Any app that declares the UTI as a readable type can open them, enabling a cross-app document ecosystem.")
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Color(white: 0.07))
            .navigationTitle("Export")
            .navigationBarTitleDisplayMode(.large)
            .overlay {
                if exportVM.isExporting {
                    ProgressView("Exporting…")
                        .padding(24)
                        .background(RoundedRectangle(cornerRadius: 16).fill(Color(white: 0.15)))
                }
            }
        }
        .background(Color(white: 0.07))
        .sheet(item: $exportVM.shareItem) { item in
            ShareSheet(url: item.url)
                .ignoresSafeArea()
        }
    }
}

// MARK: - Sub-views

struct ExportFormatRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(color)
                    .frame(width: 36)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.system(size: 15, weight: .medium))
                    Text(subtitle).font(.caption).foregroundColor(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(.plain)
    }
}

struct InfoRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(Color(red: 0.0, green: 0.58, blue: 0.88))
                .frame(width: 20)
            Text(text)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }
    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}
