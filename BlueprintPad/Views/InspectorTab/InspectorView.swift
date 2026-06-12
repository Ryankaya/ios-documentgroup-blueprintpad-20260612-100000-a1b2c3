import SwiftUI

struct InspectorView: View {
    @ObservedObject var canvasVM: CanvasViewModel

    var body: some View {
        NavigationStack {
            Group {
                if let element = canvasVM.selectedElement {
                    ElementInspector(element: element, canvasVM: canvasVM)
                } else {
                    CanvasInspector(canvasVM: canvasVM)
                }
            }
            .navigationTitle(canvasVM.selectedElement != nil ? "Element" : "Canvas")
            .navigationBarTitleDisplayMode(.large)
        }
        .background(Color(white: 0.07))
    }
}

// MARK: - Element Inspector

struct ElementInspector: View {
    let element: CanvasElement
    @ObservedObject var canvasVM: CanvasViewModel

    @State private var xField: String = ""
    @State private var yField: String = ""
    @State private var wField: String = ""
    @State private var hField: String = ""
    @State private var textField: String = ""

    var body: some View {
        Form {
            Section("Identity") {
                LabeledContent("Type", value: element.type.displayName)
                LabeledContent("ID", value: element.id.uuidString.prefix(8) + "...")
                HStack {
                    Text("Label")
                    Spacer()
                    TextField("text", text: $textField)
                        .multilineTextAlignment(.trailing)
                        .submitLabel(.done)
                        .onSubmit { canvasVM.updateSelectedText(textField) }
                }
            }
            Section("Position & Size") {
                Grid(alignment: .leading, horizontalSpacing: 8, verticalSpacing: 8) {
                    GridRow {
                        Text("X").foregroundColor(.secondary)
                        TextField("X", text: $xField)
                            .keyboardType(.decimalPad)
                        Text("Y").foregroundColor(.secondary)
                        TextField("Y", text: $yField)
                            .keyboardType(.decimalPad)
                    }
                    GridRow {
                        Text("W").foregroundColor(.secondary)
                        TextField("W", text: $wField)
                            .keyboardType(.decimalPad)
                        Text("H").foregroundColor(.secondary)
                        TextField("H", text: $hField)
                            .keyboardType(.decimalPad)
                    }
                }
                Button("Apply") { applyFrame() }
                    .buttonStyle(.borderedProminent)
                    .tint(Color(red: 0.0, green: 0.58, blue: 0.88))
            }
            Section("Appearance") {
                ColorPickerRow(label: "Stroke", hex: element.strokeHex) { color in
                    canvasVM.updateSelectedStroke(color)
                }
                ColorPickerRow(label: "Fill", hex: element.fillHex) { color in
                    canvasVM.updateSelectedFill(color)
                }
                HStack {
                    Text("Line Width")
                    Spacer()
                    Text(String(format: "%.1f pt", element.lineWidth))
                        .foregroundColor(.secondary)
                }
                Slider(value: Binding(
                    get: { element.lineWidth },
                    set: { canvasVM.updateSelectedLineWidth($0) }
                ), in: 0.5...12, step: 0.5)
                .tint(Color(red: 0.0, green: 0.58, blue: 0.88))

                HStack {
                    Text("Opacity")
                    Spacer()
                    Text(String(format: "%.0f%%", element.opacity * 100))
                        .foregroundColor(.secondary)
                }
                Slider(value: Binding(
                    get: { element.opacity },
                    set: { canvasVM.updateSelectedOpacity($0) }
                ), in: 0...1)
                .tint(Color(red: 0.0, green: 0.58, blue: 0.88))
            }
            Section("Actions") {
                Button { canvasVM.duplicateSelected() } label: {
                    Label("Duplicate", systemImage: "plus.square.on.square")
                }
                Button(role: .destructive) { canvasVM.deleteSelected() } label: {
                    Label("Delete Element", systemImage: "trash")
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color(white: 0.07))
        .onAppear { loadFields() }
        .onChange(of: element.id) { _ in loadFields() }
    }

    private func loadFields() {
        xField = String(format: "%.0f", element.x)
        yField = String(format: "%.0f", element.y)
        wField = String(format: "%.0f", element.width)
        hField = String(format: "%.0f", element.height)
        textField = element.text
    }

    private func applyFrame() {
        canvasVM.updateSelectedFrame(
            x: Double(xField) ?? element.x,
            y: Double(yField) ?? element.y,
            w: Double(wField) ?? element.width,
            h: Double(hField) ?? element.height
        )
    }
}

// MARK: - Canvas Inspector

struct CanvasInspector: View {
    @ObservedObject var canvasVM: CanvasViewModel

    var body: some View {
        Form {
            Section("Grid") {
                Toggle("Show Grid", isOn: $canvasVM.showGrid)
                Toggle("Snap to Grid", isOn: $canvasVM.snapToGrid)
                HStack {
                    Text("Grid Size")
                    Spacer()
                    Text(String(format: "%.0f pt", canvasVM.gridSize))
                        .foregroundColor(.secondary)
                }
                Slider(value: $canvasVM.gridSize, in: 10...50, step: 5)
                    .tint(Color(red: 0.0, green: 0.58, blue: 0.88))
            }
            Section("Document Defaults") {
                ColorPickerRow(label: "Default Stroke", hex: canvasVM.strokeColor.hexString) {
                    canvasVM.strokeColor = $0
                }
                ColorPickerRow(label: "Default Fill", hex: canvasVM.fillColor.hexString) {
                    canvasVM.fillColor = $0
                }
            }
            Section("Stats") {
                LabeledContent("Elements", value: "\(canvasVM.elements.count)")
                LabeledContent("Undo steps", value: "\(canvasVM.canUndo ? "available" : "none")")
            }
            Section("Info") {
                Text("Select an element on the Canvas tab to inspect and edit its properties here.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color(white: 0.07))
    }
}

// MARK: - Color Picker Row

struct ColorPickerRow: View {
    let label: String
    let hex: String
    let onChange: (Color) -> Void

    @State private var color: Color = .white

    var body: some View {
        HStack {
            Text(label)
            Spacer()
            ColorPicker("", selection: $color, supportsOpacity: true)
                .labelsHidden()
                .onChange(of: color) { onChange($0) }
        }
        .onAppear {
            color = Color(hex: hex) ?? .white
        }
        .onChange(of: hex) {
            color = Color(hex: $0) ?? .white
        }
    }
}
