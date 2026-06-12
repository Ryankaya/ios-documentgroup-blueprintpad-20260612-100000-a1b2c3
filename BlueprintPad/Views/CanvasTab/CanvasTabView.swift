import SwiftUI

struct CanvasTabView: View {
    @Binding var document: BlueprintDocument
    @ObservedObject var canvasVM: CanvasViewModel
    @State private var canvasSize: CGSize = .zero

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ToolPaletteView(canvasVM: canvasVM)
                GeometryReader { geo in
                    ZStack {
                        CanvasView(canvasVM: canvasVM, canvasSize: geo.size)
                    }
                    .onAppear { canvasSize = geo.size }
                    .onChange(of: geo.size) { canvasSize = $0 }
                }
                StylePanelView(canvasVM: canvasVM)
                    .frame(height: 60)
                    .background(Color(white: 0.1))
            }
            .navigationTitle(document.canvas.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarLeading) {
                    Button { canvasVM.undo() } label: {
                        Image(systemName: "arrow.uturn.backward")
                    }
                    .disabled(!canvasVM.canUndo)
                    Button { canvasVM.redo() } label: {
                        Image(systemName: "arrow.uturn.forward")
                    }
                    .disabled(!canvasVM.canRedo)
                }
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Toggle(isOn: $canvasVM.showGrid) {
                        Image(systemName: "grid")
                    }
                    .toggleStyle(.button)
                    Toggle(isOn: $canvasVM.snapToGrid) {
                        Image(systemName: "arrow.triangle.branch")
                    }
                    .toggleStyle(.button)
                    if canvasVM.selectedElement != nil {
                        Button(role: .destructive) { canvasVM.deleteSelected() } label: {
                            Image(systemName: "trash")
                        }
                        Button { canvasVM.duplicateSelected() } label: {
                            Image(systemName: "plus.square.on.square")
                        }
                    }
                }
            }
            .sheet(isPresented: $canvasVM.showTextEditor) {
                TextEditorSheet(canvasVM: canvasVM)
                    .presentationDetents([.height(200)])
            }
        }
        .background(Color(red: 0.04, green: 0.15, blue: 0.35))
    }
}

// MARK: - Text Editor Sheet

struct TextEditorSheet: View {
    @ObservedObject var canvasVM: CanvasViewModel
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 16) {
            Text("Edit Label")
                .font(.headline)
            TextField("Label text", text: $canvasVM.pendingTextInput)
                .textFieldStyle(.roundedBorder)
                .focused($focused)
            Button("Done") {
                canvasVM.updateSelectedText(canvasVM.pendingTextInput)
                canvasVM.showTextEditor = false
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .onAppear { focused = true }
    }
}
