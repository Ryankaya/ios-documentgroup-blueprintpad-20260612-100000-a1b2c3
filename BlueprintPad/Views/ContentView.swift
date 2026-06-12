import SwiftUI

struct ContentView: View {
    @Binding var document: BlueprintDocument
    @StateObject private var canvasVM: CanvasViewModel
    @StateObject private var exportVM = ExportViewModel()
    @State private var selectedTab = 0

    init(document: Binding<BlueprintDocument>) {
        self._document = document
        let vm = CanvasViewModel()
        vm.load(from: document.wrappedValue.canvas)
        self._canvasVM = StateObject(wrappedValue: vm)
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            CanvasTabView(document: $document, canvasVM: canvasVM)
                .tabItem { Label("Canvas", systemImage: "pencil.and.ruler") }
                .tag(0)

            LayersView(canvasVM: canvasVM)
                .tabItem { Label("Layers", systemImage: "square.3.layers.3d") }
                .tag(1)

            InspectorView(canvasVM: canvasVM)
                .tabItem { Label("Inspector", systemImage: "slider.horizontal.3") }
                .tag(2)

            ExportView(canvasVM: canvasVM, exportVM: exportVM, document: $document)
                .tabItem { Label("Export", systemImage: "square.and.arrow.up") }
                .tag(3)
        }
        .onChange(of: canvasVM.elements) { _ in syncToDocument() }
        .onChange(of: canvasVM.gridSize) { _ in syncToDocument() }
        .preferredColorScheme(.dark)
    }

    private func syncToDocument() {
        document.canvas = canvasVM.currentCanvas(template: document.canvas)
    }
}
