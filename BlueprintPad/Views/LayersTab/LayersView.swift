import SwiftUI

struct LayersView: View {
    @ObservedObject var canvasVM: CanvasViewModel

    var body: some View {
        NavigationStack {
            Group {
                if canvasVM.elements.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(canvasVM.elements.reversed()) { element in
                            LayerRow(element: element,
                                     isSelected: canvasVM.selectedID == element.id,
                                     canvasVM: canvasVM)
                            .listRowBackground(
                                canvasVM.selectedID == element.id
                                ? Color(red: 0.0, green: 0.58, blue: 0.88).opacity(0.25)
                                : Color(white: 0.1)
                            )
                            .onTapGesture {
                                canvasVM.selectedID = element.id
                            }
                        }
                        .onDelete { indexSet in
                            let reversed = canvasVM.elements.reversed().map { $0 }
                            for i in indexSet {
                                let target = reversed[i]
                                canvasVM.elements.removeAll { $0.id == target.id }
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .background(Color(white: 0.07))
                }
            }
            .navigationTitle("Layers")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if !canvasVM.elements.isEmpty {
                        Button("Clear All", role: .destructive) {
                            canvasVM.elements.removeAll()
                            canvasVM.selectedID = nil
                        }
                        .font(.caption)
                    }
                }
            }
        }
        .background(Color(white: 0.07))
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "square.3.layers.3d")
                .font(.system(size: 48))
                .foregroundColor(.white.opacity(0.3))
            Text("No Elements")
                .font(.title3.bold())
                .foregroundColor(.white.opacity(0.5))
            Text("Draw shapes on the Canvas tab\nto see them listed here.")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.35))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(white: 0.07))
    }
}

struct LayerRow: View {
    let element: CanvasElement
    let isSelected: Bool
    @ObservedObject var canvasVM: CanvasViewModel

    var body: some View {
        HStack(spacing: 12) {
            // Type icon with stroke color preview
            ZStack {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(hex: element.fillHex) ?? .clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color(hex: element.strokeHex) ?? .white, lineWidth: 1.5)
                    )
                Image(systemName: element.type.icon)
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: element.strokeHex) ?? .white)
            }
            .frame(width: 36, height: 36)

            VStack(alignment: .leading, spacing: 2) {
                Text(element.text.isEmpty ? element.type.displayName : element.text)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                    .lineLimit(1)
                Text(String(format: "%.0f×%.0f  @(%.0f, %.0f)",
                            element.width, element.height, element.x, element.y))
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(.white.opacity(0.45))
            }

            Spacer()

            // Opacity badge
            Text(String(format: "%.0f%%", element.opacity * 100))
                .font(.system(size: 10, design: .monospaced))
                .foregroundColor(.white.opacity(0.4))

            // Reorder arrows
            VStack(spacing: 2) {
                Button { canvasVM.moveElement(id: element.id, up: true) } label: {
                    Image(systemName: "chevron.up")
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.5))
                }
                Button { canvasVM.moveElement(id: element.id, up: false) } label: {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.5))
                }
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 4)
    }
}
