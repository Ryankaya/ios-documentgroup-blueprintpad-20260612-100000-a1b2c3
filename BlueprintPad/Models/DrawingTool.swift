import Foundation

enum DrawingTool: String, CaseIterable, Identifiable {
    case select
    case rectangle
    case roundedRect
    case circle
    case triangle
    case diamond
    case line
    case arrow
    case text

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .select:      return "arrow.up.left.and.arrow.down.right"
        case .rectangle:   return "rectangle"
        case .roundedRect: return "rectangle.roundedcorner"
        case .circle:      return "circle"
        case .triangle:    return "triangle"
        case .diamond:     return "diamond"
        case .line:        return "line.diagonal"
        case .arrow:       return "arrow.right"
        case .text:        return "textformat"
        }
    }

    var label: String {
        switch self {
        case .select:      return "Select"
        case .rectangle:   return "Rectangle"
        case .roundedRect: return "Rounded"
        case .circle:      return "Circle"
        case .triangle:    return "Triangle"
        case .diamond:     return "Diamond"
        case .line:        return "Line"
        case .arrow:       return "Arrow"
        case .text:        return "Text"
        }
    }

    var createsElement: Bool { self != .select }

    var elementType: ElementType? {
        switch self {
        case .rectangle:   return .rectangle
        case .roundedRect: return .roundedRect
        case .circle:      return .circle
        case .triangle:    return .triangle
        case .diamond:     return .diamond
        case .line:        return .line
        case .arrow:       return .arrow
        case .text:        return .text
        case .select:      return nil
        }
    }
}
