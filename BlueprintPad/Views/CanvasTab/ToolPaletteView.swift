import SwiftUI

struct ToolPaletteView: View {
    @ObservedObject var canvasVM: CanvasViewModel

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(DrawingTool.allCases) { tool in
                    ToolButton(tool: tool, isSelected: canvasVM.tool == tool) {
                        canvasVM.tool = tool
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .background(Color(white: 0.08))
    }
}

struct ToolButton: View {
    let tool: DrawingTool
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: tool.icon)
                    .font(.system(size: 16, weight: .medium))
                    .frame(width: 32, height: 32)
                Text(tool.label)
                    .font(.system(size: 9, weight: .medium))
            }
            .foregroundColor(isSelected ? .black : .white.opacity(0.8))
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected
                          ? Color(red: 0.0, green: 0.58, blue: 0.88)
                          : Color.white.opacity(0.08))
            )
        }
        .buttonStyle(.plain)
    }
}
