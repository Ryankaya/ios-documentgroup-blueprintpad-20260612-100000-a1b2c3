import SwiftUI
import Combine

@MainActor
final class CanvasViewModel: ObservableObject {

    // MARK: - Published State

    @Published var elements: [CanvasElement] = []
    @Published var selectedID: UUID?
    @Published var tool: DrawingTool = .select
    @Published var strokeColor: Color = .white
    @Published var fillColor: Color = Color(red: 0.04, green: 0.15, blue: 0.35)
    @Published var lineWidth: Double = 2.0
    @Published var showGrid: Bool = true
    @Published var gridSize: Double = 20.0
    @Published var snapToGrid: Bool = true
    @Published var zoom: Double = 1.0
    @Published var showTextEditor: Bool = false
    @Published var pendingTextInput: String = ""

    // Drag state (transient, not persisted)
    @Published var dragStartPoint: CGPoint?
    @Published var dragCurrentPoint: CGPoint?
    @Published var moveGestureActive: Bool = false

    // Undo / Redo
    private var undoStack: [[CanvasElement]] = []
    private var redoStack: [[CanvasElement]] = []

    // Move tracking
    private var moveElementID: UUID?
    private var moveOriginalOrigin: CGPoint = .zero
    private var moveDragStart: CGPoint = .zero

    // MARK: - Computed

    var selectedElement: CanvasElement? {
        guard let id = selectedID else { return nil }
        return elements.first { $0.id == id }
    }

    var previewRect: CGRect? {
        guard let start = dragStartPoint, let current = dragCurrentPoint else { return nil }
        return normalizedRect(from: start, to: current)
    }

    // MARK: - Document Sync

    func load(from canvas: BlueprintCanvas) {
        elements = canvas.elements
        gridSize = canvas.gridSize
    }

    func currentCanvas(template: BlueprintCanvas) -> BlueprintCanvas {
        var updated = template
        updated.elements = elements
        updated.gridSize = gridSize
        return updated
    }

    // MARK: - Gesture Handlers

    func handleTap(at point: CGPoint, canvasSize: CGSize) {
        if tool == .text {
            let snapped = snapToGrid ? snap(point) : point
            let element = CanvasElement.make(
                type: .text,
                origin: CGPoint(x: snapped.x - 60, y: snapped.y - 15),
                size: CGSize(width: 120, height: 30),
                strokeHex: strokeColor.hexString,
                fillHex: fillColor.hexString,
                lineWidth: lineWidth,
                text: "Label"
            )
            pushUndo()
            elements.append(element)
            selectedID = element.id
            pendingTextInput = element.text
            showTextEditor = true
            return
        }

        if tool == .select {
            selectedID = hitTest(at: point)
        }
    }

    func handleDragBegan(at point: CGPoint) {
        if tool == .select {
            if let hitID = hitTest(at: point) {
                selectedID = hitID
                moveElementID = hitID
                moveGestureActive = true
                moveDragStart = point
                if let elem = elements.first(where: { $0.id == hitID }) {
                    moveOriginalOrigin = elem.frame.origin
                }
            } else {
                selectedID = nil
                dragStartPoint = point
                dragCurrentPoint = point
            }
        } else if tool.createsElement {
            dragStartPoint = point
            dragCurrentPoint = point
        }
    }

    func handleDragChanged(to point: CGPoint) {
        if tool == .select && moveGestureActive {
            let dx = point.x - moveDragStart.x
            let dy = point.y - moveDragStart.y
            if let id = moveElementID, let idx = elements.firstIndex(where: { $0.id == id }) {
                var snappedOrigin = CGPoint(x: moveOriginalOrigin.x + dx, y: moveOriginalOrigin.y + dy)
                if snapToGrid { snappedOrigin = snap(snappedOrigin) }
                elements[idx].x = snappedOrigin.x
                elements[idx].y = snappedOrigin.y
            }
        } else {
            dragCurrentPoint = snapToGrid ? snap(point) : point
        }
    }

    func handleDragEnded(at point: CGPoint) {
        if tool == .select && moveGestureActive {
            pushUndoBefore()
            moveGestureActive = false
            moveElementID = nil
            return
        }

        if tool.createsElement, let start = dragStartPoint, let current = dragCurrentPoint {
            let rect = normalizedRect(from: start, to: current)
            let minSize: Double = 10
            if rect.width > minSize && rect.height > minSize {
                if let type = tool.elementType {
                    let element = CanvasElement.make(
                        type: type,
                        origin: rect.origin,
                        size: rect.size,
                        strokeHex: strokeColor.hexString,
                        fillHex: fillColor.hexString,
                        lineWidth: lineWidth
                    )
                    pushUndo()
                    elements.append(element)
                    selectedID = element.id
                }
            }
        }
        dragStartPoint = nil
        dragCurrentPoint = nil
    }

    // MARK: - Selection / Edit

    func deleteSelected() {
        guard let id = selectedID else { return }
        pushUndo()
        elements.removeAll { $0.id == id }
        selectedID = nil
    }

    func updateSelectedStroke(_ color: Color) {
        guard let id = selectedID, let idx = elements.firstIndex(where: { $0.id == id }) else { return }
        elements[idx].strokeHex = color.hexString
    }

    func updateSelectedFill(_ color: Color) {
        guard let id = selectedID, let idx = elements.firstIndex(where: { $0.id == id }) else { return }
        elements[idx].fillHex = color.hexString
    }

    func updateSelectedLineWidth(_ width: Double) {
        guard let id = selectedID, let idx = elements.firstIndex(where: { $0.id == id }) else { return }
        elements[idx].lineWidth = width
    }

    func updateSelectedOpacity(_ opacity: Double) {
        guard let id = selectedID, let idx = elements.firstIndex(where: { $0.id == id }) else { return }
        elements[idx].opacity = opacity
    }

    func updateSelectedText(_ text: String) {
        guard let id = selectedID, let idx = elements.firstIndex(where: { $0.id == id }) else { return }
        elements[idx].text = text
    }

    func updateSelectedFrame(x: Double, y: Double, w: Double, h: Double) {
        guard let id = selectedID, let idx = elements.firstIndex(where: { $0.id == id }) else { return }
        elements[idx].x = x
        elements[idx].y = y
        elements[idx].width = max(10, w)
        elements[idx].height = max(10, h)
    }

    func moveElement(id: UUID, up: Bool) {
        guard let idx = elements.firstIndex(where: { $0.id == id }) else { return }
        let target = up ? idx + 1 : idx - 1
        guard target >= 0 && target < elements.count else { return }
        pushUndo()
        elements.swapAt(idx, target)
    }

    func duplicateSelected() {
        guard let elem = selectedElement else { return }
        var copy = elem
        copy.id = UUID()
        copy.x += 20
        copy.y += 20
        pushUndo()
        elements.append(copy)
        selectedID = copy.id
    }

    // MARK: - Undo / Redo

    func undo() {
        guard !undoStack.isEmpty else { return }
        redoStack.append(elements)
        elements = undoStack.removeLast()
        if let id = selectedID, !elements.contains(where: { $0.id == id }) {
            selectedID = nil
        }
    }

    func redo() {
        guard !redoStack.isEmpty else { return }
        undoStack.append(elements)
        elements = redoStack.removeLast()
    }

    var canUndo: Bool { !undoStack.isEmpty }
    var canRedo: Bool { !redoStack.isEmpty }

    // MARK: - Private Helpers

    private func pushUndo() {
        undoStack.append(elements)
        if undoStack.count > 50 { undoStack.removeFirst() }
        redoStack.removeAll()
    }

    private func pushUndoBefore() {
        // Called after move ends — snapshot before the move
        if undoStack.last != elements {
            undoStack.append(elements)
            if undoStack.count > 50 { undoStack.removeFirst() }
            redoStack.removeAll()
        }
    }

    private func hitTest(at point: CGPoint) -> UUID? {
        for element in elements.reversed() {
            let expanded = element.frame.insetBy(dx: -8, dy: -8)
            if expanded.contains(point) { return element.id }
        }
        return nil
    }

    private func normalizedRect(from a: CGPoint, to b: CGPoint) -> CGRect {
        CGRect(
            x: min(a.x, b.x),
            y: min(a.y, b.y),
            width: abs(b.x - a.x),
            height: abs(b.y - a.y)
        )
    }

    private func snap(_ point: CGPoint) -> CGPoint {
        let g = gridSize
        return CGPoint(x: (point.x / g).rounded() * g, y: (point.y / g).rounded() * g)
    }
}
