import SwiftUI

struct StylePanelView: View {
    @ObservedObject var canvasVM: CanvasViewModel

    var body: some View {
        HStack(spacing: 16) {
            // Stroke color
            VStack(spacing: 2) {
                ColorPicker("", selection: $canvasVM.strokeColor, supportsOpacity: true)
                    .labelsHidden()
                    .frame(width: 36, height: 36)
                    .onChange(of: canvasVM.strokeColor) { canvasVM.updateSelectedStroke($0) }
                Text("Stroke")
                    .font(.system(size: 9))
                    .foregroundColor(.white.opacity(0.6))
            }

            // Fill color
            VStack(spacing: 2) {
                ColorPicker("", selection: $canvasVM.fillColor, supportsOpacity: true)
                    .labelsHidden()
                    .frame(width: 36, height: 36)
                    .onChange(of: canvasVM.fillColor) { canvasVM.updateSelectedFill($0) }
                Text("Fill")
                    .font(.system(size: 9))
                    .foregroundColor(.white.opacity(0.6))
            }

            Divider().background(Color.white.opacity(0.2)).frame(height: 40)

            // Line width
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text("Width").font(.system(size: 9)).foregroundColor(.white.opacity(0.6))
                    Spacer()
                    Text(String(format: "%.0f", canvasVM.lineWidth))
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundColor(.white.opacity(0.6))
                }
                Slider(value: $canvasVM.lineWidth, in: 1...10, step: 0.5)
                    .tint(Color(red: 0.0, green: 0.58, blue: 0.88))
                    .onChange(of: canvasVM.lineWidth) { canvasVM.updateSelectedLineWidth($0) }
            }
            .frame(maxWidth: 120)

            Spacer()

            // Element count
            Text("\(canvasVM.elements.count) element\(canvasVM.elements.count == 1 ? "" : "s")")
                .font(.system(size: 10, design: .monospaced))
                .foregroundColor(.white.opacity(0.4))
                .padding(.trailing, 8)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
    }
}
