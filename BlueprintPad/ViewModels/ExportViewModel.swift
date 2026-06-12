import SwiftUI

@MainActor
final class ExportViewModel: ObservableObject {
    @Published var isExporting: Bool = false
    @Published var exportedURL: URL?
    @Published var errorMessage: String?
    @Published var shareItem: ExportItem?

    struct ExportItem: Identifiable {
        let id = UUID()
        let url: URL
    }

    func exportAsPDF(elements: [CanvasElement], canvasSize: CGSize, title: String) {
        isExporting = true
        errorMessage = nil
        Task {
            let url = await renderPDF(elements: elements, size: canvasSize, title: title)
            self.exportedURL = url
            if let url { self.shareItem = ExportItem(url: url) }
            self.isExporting = false
        }
    }

    func exportAsPNG(elements: [CanvasElement], canvasSize: CGSize) {
        isExporting = true
        errorMessage = nil
        Task {
            let url = await renderPNG(elements: elements, size: canvasSize)
            self.exportedURL = url
            if let url { self.shareItem = ExportItem(url: url) }
            self.isExporting = false
        }
    }

    func exportAsJSON(canvas: BlueprintCanvas) {
        isExporting = true
        Task {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            encoder.dateEncodingStrategy = .iso8601
            guard let data = try? encoder.encode(canvas) else {
                self.errorMessage = "Failed to encode canvas"
                self.isExporting = false
                return
            }
            let url = FileManager.default.temporaryDirectory
                .appendingPathComponent("blueprint-export.json")
            try? data.write(to: url)
            self.exportedURL = url
            self.shareItem = ExportItem(url: url)
            self.isExporting = false
        }
    }

    // MARK: - Render Helpers

    private func renderPDF(elements: [CanvasElement], size: CGSize, title: String) async -> URL? {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(title.isEmpty ? "blueprint" : title).pdf")
        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(origin: .zero, size: size))
        let data = renderer.pdfData { ctx in
            ctx.beginPage()
            let cgCtx = ctx.cgContext
            // Blueprint background
            cgCtx.setFillColor(UIColor(red: 0.04, green: 0.15, blue: 0.35, alpha: 1).cgColor)
            cgCtx.fill(CGRect(origin: .zero, size: size))
            // Draw elements
            for element in elements {
                drawElementCG(element, in: cgCtx)
            }
        }
        try? data.write(to: url)
        return url
    }

    private func renderPNG(elements: [CanvasElement], size: CGSize) async -> URL? {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("blueprint-export.png")
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let cgCtx = ctx.cgContext
            UIColor(red: 0.04, green: 0.15, blue: 0.35, alpha: 1).setFill()
            cgCtx.fill(CGRect(origin: .zero, size: size))
            for element in elements {
                drawElementCG(element, in: cgCtx)
            }
        }
        try? image.pngData()?.write(to: url)
        return url
    }

    private func drawElementCG(_ element: CanvasElement, in ctx: CGContext) {
        let stroke = UIColor(Color(hex: element.strokeHex) ?? .white)
        let fill = UIColor(Color(hex: element.fillHex) ?? .clear)
        let rect = element.frame
        ctx.saveGState()
        ctx.setAlpha(element.opacity)
        ctx.setLineWidth(element.lineWidth)
        let path = makePath(for: element, in: rect)
        if let path {
            ctx.addPath(path)
            fill.setFill(); ctx.fillPath()
            ctx.addPath(path)
            stroke.setStroke(); ctx.strokePath()
        }
        if element.type == .text || !element.text.isEmpty {
            let attrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 13, weight: .medium),
                .foregroundColor: stroke
            ]
            let str = NSAttributedString(string: element.text, attributes: attrs)
            str.draw(at: CGPoint(x: rect.midX - str.size().width / 2, y: rect.midY - str.size().height / 2))
        }
        ctx.restoreGState()
    }

    private func makePath(for element: CanvasElement, in rect: CGRect) -> CGPath? {
        switch element.type {
        case .rectangle:
            return CGPath(rect: rect, transform: nil)
        case .roundedRect:
            return CGPath(roundedRect: rect, cornerWidth: 10, cornerHeight: 10, transform: nil)
        case .circle:
            return CGPath(ellipseIn: rect, transform: nil)
        case .triangle:
            let p = CGMutablePath()
            p.move(to: CGPoint(x: rect.midX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            p.closeSubpath()
            return p
        case .diamond:
            let p = CGMutablePath()
            p.move(to: CGPoint(x: rect.midX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
            p.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
            p.closeSubpath()
            return p
        case .line, .arrow:
            let p = CGMutablePath()
            let start = rect.origin
            let end = CGPoint(x: rect.maxX, y: rect.maxY)
            p.move(to: start)
            p.addLine(to: end)
            if element.type == .arrow {
                let angle = atan2(end.y - start.y, end.x - start.x)
                let len = 12.0
                let wing = 0.45
                p.move(to: end)
                p.addLine(to: CGPoint(x: end.x - len * cos(angle - wing), y: end.y - len * sin(angle - wing)))
                p.move(to: end)
                p.addLine(to: CGPoint(x: end.x - len * cos(angle + wing), y: end.y - len * sin(angle + wing)))
            }
            return p
        case .text:
            return nil
        }
    }
}
