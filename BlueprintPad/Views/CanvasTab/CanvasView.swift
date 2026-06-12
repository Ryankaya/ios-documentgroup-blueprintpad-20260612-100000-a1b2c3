import SwiftUI

struct CanvasView: View {
    @ObservedObject var canvasVM: CanvasViewModel
    let canvasSize: CGSize

    var body: some View {
        Canvas { context, size in
            drawBackground(context: context, size: size)
            if canvasVM.showGrid { drawGrid(context: context, size: size) }
            for element in canvasVM.elements {
                drawElement(context: context, element: element)
            }
            drawPreview(context: context)
        }
        .background(Color(red: 0.04, green: 0.15, blue: 0.35))
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 1)
                .onChanged { value in
                    if !canvasVM.moveGestureActive && canvasVM.dragStartPoint == nil {
                        canvasVM.handleDragBegan(at: value.startLocation)
                    }
                    canvasVM.handleDragChanged(to: value.location)
                }
                .onEnded { value in
                    canvasVM.handleDragEnded(at: value.location)
                }
        )
        .simultaneousGesture(
            TapGesture()
                .onEnded { }
        )
        .onTapGesture { location in
            canvasVM.handleTap(at: location, canvasSize: canvasSize)
        }
    }

    // MARK: - Drawing Primitives

    private func drawBackground(context: GraphicsContext, size: CGSize) {
        context.fill(Path(CGRect(origin: .zero, size: size)),
                     with: .color(Color(red: 0.04, green: 0.15, blue: 0.35)))
    }

    private func drawGrid(context: GraphicsContext, size: CGSize) {
        let step = canvasVM.gridSize
        let major = step * 5

        var x = 0.0
        while x <= size.width {
            let isMajor = x.truncatingRemainder(dividingBy: major) < 0.5
            var path = Path()
            path.move(to: CGPoint(x: x, y: 0))
            path.addLine(to: CGPoint(x: x, y: size.height))
            context.stroke(path,
                           with: .color(Color.white.opacity(isMajor ? 0.18 : 0.07)),
                           lineWidth: isMajor ? 0.5 : 0.25)
            x += step
        }
        var y = 0.0
        while y <= size.height {
            let isMajor = y.truncatingRemainder(dividingBy: major) < 0.5
            var path = Path()
            path.move(to: CGPoint(x: 0, y: y))
            path.addLine(to: CGPoint(x: size.width, y: y))
            context.stroke(path,
                           with: .color(Color.white.opacity(isMajor ? 0.18 : 0.07)),
                           lineWidth: isMajor ? 0.5 : 0.25)
            y += step
        }
    }

    private func drawElement(context: GraphicsContext, element: CanvasElement) {
        let rect = element.frame
        let strokeColor = Color(hex: element.strokeHex) ?? .white
        let fillColor = Color(hex: element.fillHex) ?? .clear
        let isSelected = element.id == canvasVM.selectedID

        var ctx = context
        ctx.opacity = element.opacity

        let path = makePath(type: element.type, in: rect)

        if element.type != .line && element.type != .arrow && element.type != .text {
            ctx.fill(path, with: .color(fillColor))
        }
        if element.type != .text {
            ctx.stroke(path, with: .color(strokeColor),
                       style: StrokeStyle(lineWidth: element.lineWidth, lineCap: .round, lineJoin: .round))
        }

        // Label
        let label = element.text
        if !label.isEmpty {
            let center = CGPoint(x: rect.midX, y: rect.midY)
            let resolved = ctx.resolve(Text(label)
                .font(.system(size: max(10, min(14, rect.height * 0.25)), weight: .medium, design: .monospaced))
                .foregroundColor(strokeColor))
            ctx.draw(resolved, at: center, anchor: .center)
        }

        // Selection indicator
        if isSelected {
            let selRect = rect.insetBy(dx: -5, dy: -5)
            var selPath = Path(selRect)
            context.stroke(selPath, with: .color(.yellow),
                           style: StrokeStyle(lineWidth: 1.5, dash: [6, 3]))
            // Corner handles
            let handleSize: CGFloat = 8
            for corner in corners(of: selRect) {
                let hr = CGRect(x: corner.x - handleSize/2, y: corner.y - handleSize/2,
                                width: handleSize, height: handleSize)
                context.fill(Path(ellipseIn: hr), with: .color(.yellow))
                context.stroke(Path(ellipseIn: hr), with: .color(.black), lineWidth: 1)
            }
        }
    }

    private func drawPreview(context: GraphicsContext) {
        guard let rect = canvasVM.previewRect, canvasVM.tool.createsElement else { return }
        let strokeColor = canvasVM.strokeColor
        let fillColor = canvasVM.fillColor
        var path: Path
        if let type = canvasVM.tool.elementType {
            path = makePath(type: type, in: rect)
        } else {
            path = Path(rect)
        }
        context.fill(path, with: .color(fillColor.opacity(0.3)))
        context.stroke(path, with: .color(strokeColor.opacity(0.7)),
                       style: StrokeStyle(lineWidth: canvasVM.lineWidth, dash: [6, 3]))
    }

    // MARK: - Path Factory

    private func makePath(type: ElementType, in rect: CGRect) -> Path {
        switch type {
        case .rectangle:
            return Path(rect)
        case .roundedRect:
            return Path(roundedRect: rect, cornerRadius: 10)
        case .circle:
            return Path(ellipseIn: rect)
        case .triangle:
            return Path { p in
                p.move(to: CGPoint(x: rect.midX, y: rect.minY))
                p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
                p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
                p.closeSubpath()
            }
        case .diamond:
            return Path { p in
                p.move(to: CGPoint(x: rect.midX, y: rect.minY))
                p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
                p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
                p.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
                p.closeSubpath()
            }
        case .line:
            return Path { p in
                p.move(to: rect.origin)
                p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            }
        case .arrow:
            return arrowPath(from: rect.origin, to: CGPoint(x: rect.maxX, y: rect.maxY))
        case .text:
            return Path(rect.insetBy(dx: 2, dy: 2))
        }
    }

    private func arrowPath(from start: CGPoint, to end: CGPoint) -> Path {
        let angle = atan2(end.y - start.y, end.x - start.x)
        let arrowLen: Double = 14
        let wing: Double = 0.45
        return Path { p in
            p.move(to: start)
            p.addLine(to: end)
            p.move(to: end)
            p.addLine(to: CGPoint(x: end.x - arrowLen * cos(angle - wing),
                                  y: end.y - arrowLen * sin(angle - wing)))
            p.move(to: end)
            p.addLine(to: CGPoint(x: end.x - arrowLen * cos(angle + wing),
                                  y: end.y - arrowLen * sin(angle + wing)))
        }
    }

    private func corners(of rect: CGRect) -> [CGPoint] {
        [rect.origin,
         CGPoint(x: rect.maxX, y: rect.minY),
         CGPoint(x: rect.minX, y: rect.maxY),
         CGPoint(x: rect.maxX, y: rect.maxY)]
    }
}
