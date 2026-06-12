import SwiftUI
import UniformTypeIdentifiers

// MARK: - UTType

extension UTType {
    static var blueprint: UTType {
        UTType(exportedAs: "com.ryankaya.blueprint")
    }
}

// MARK: - Element Type

enum ElementType: String, Codable, CaseIterable, Identifiable {
    case rectangle, roundedRect, circle, triangle, diamond, line, arrow, text

    var id: String { rawValue }

    var icon: String {
        switch self {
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

    var displayName: String {
        switch self {
        case .rectangle:   return "Rectangle"
        case .roundedRect: return "Rounded Rect"
        case .circle:      return "Circle"
        case .triangle:    return "Triangle"
        case .diamond:     return "Diamond"
        case .line:        return "Line"
        case .arrow:       return "Arrow"
        case .text:        return "Text"
        }
    }
}

// MARK: - Canvas Element

struct CanvasElement: Codable, Identifiable, Equatable {
    var id: UUID
    var type: ElementType
    var x: Double
    var y: Double
    var width: Double
    var height: Double
    var strokeHex: String
    var fillHex: String
    var lineWidth: Double
    var text: String
    var label: String
    var opacity: Double

    var frame: CGRect { CGRect(x: x, y: y, width: width, height: height) }

    static func make(
        type: ElementType,
        origin: CGPoint,
        size: CGSize,
        strokeHex: String = "#FFFFFFFF",
        fillHex: String = "#00000000",
        lineWidth: Double = 2.0,
        text: String = "",
        label: String = ""
    ) -> CanvasElement {
        CanvasElement(
            id: UUID(),
            type: type,
            x: origin.x,
            y: origin.y,
            width: size.width,
            height: size.height,
            strokeHex: strokeHex,
            fillHex: fillHex,
            lineWidth: lineWidth,
            text: text.isEmpty ? type.displayName : text,
            label: label,
            opacity: 1.0
        )
    }
}

// MARK: - Canvas

struct BlueprintCanvas: Codable, Equatable {
    var elements: [CanvasElement]
    var gridSize: Double
    var title: String
    var author: String
    var createdAt: Date
    var version: Int

    static var empty: BlueprintCanvas {
        BlueprintCanvas(
            elements: [],
            gridSize: 20.0,
            title: "Untitled Blueprint",
            author: "",
            createdAt: Date(),
            version: 1
        )
    }
}

// MARK: - Color Hex Helpers

extension Color {
    init?(hex: String) {
        var hex = hex.trimmingCharacters(in: .alphanumerics.inverted)
        if hex.count == 6 { hex += "FF" }
        guard hex.count == 8 else { return nil }
        var value: UInt64 = 0
        guard Scanner(string: hex).scanHexInt64(&value) else { return nil }
        self.init(
            red:   Double((value >> 24) & 0xFF) / 255,
            green: Double((value >> 16) & 0xFF) / 255,
            blue:  Double((value >> 8)  & 0xFF) / 255,
            opacity: Double(value & 0xFF) / 255
        )
    }

    var hexString: String {
        let ui = UIColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        return String(format: "#%02X%02X%02X%02X",
                      Int(r * 255), Int(g * 255), Int(b * 255), Int(a * 255))
    }
}
