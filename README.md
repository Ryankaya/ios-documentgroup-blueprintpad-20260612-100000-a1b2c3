# BlueprintPad

A production-level iOS technical diagramming app that showcases **SwiftUI's FileDocument + DocumentGroup** architecture — the native document-based app model for iOS and iPadOS.

## Feature Demonstrated: FileDocument & DocumentGroup

BlueprintPad uses a custom `.blueprint` file format stored as structured JSON and managed entirely by SwiftUI's document infrastructure. This enables automatic iCloud Drive sync, Files.app integration, document sharing, and OS-level file management — with zero UIDocument boilerplate.

### Key APIs

| API | Role |
|-----|------|
| `FileDocument` protocol | Defines read/write for custom `.blueprint` files |
| `DocumentGroup` scene | OS manages new/open/save lifecycle; replaces `WindowGroup` |
| `UTType(exportedAs:)` | Declares `com.ryankaya.blueprint` as an owned content type |
| `UTExportedTypeDeclarations` | Info.plist registration of the custom UTType |
| `WriteConfiguration` / `ReadConfiguration` | Typed wrappers for FileWrapper-based I/O |
| `FileWrapper(regularFileWithContents:)` | Wraps JSON data as a single-file document |
| SwiftUI Canvas | GPU-accelerated 2D rendering for shapes and grid |
| UIGraphicsPDFRenderer | Vector PDF export of the blueprint canvas |
| UIGraphicsImageRenderer | PNG raster export |

### Why FileDocument over UIDocument?

`FileDocument` is a **value-type** protocol designed for SwiftUI-first apps. Unlike `UIDocument`, it:
- Requires no subclassing
- Integrates directly with `@Binding` in SwiftUI views
- Works automatically with the `DocumentGroup` scene type
- Uses Swift Concurrency-friendly async I/O in Xcode 15+

## Architecture (MVVM)

```
BlueprintPadApp (DocumentGroup scene)
└── ContentView (@Binding<BlueprintDocument>, 4 tabs)
    ├── CanvasTabView      ← CanvasViewModel (@StateObject)
    │   ├── ToolPaletteView   — 9 drawing tools
    │   ├── CanvasView        — SwiftUI Canvas, gestures
    │   └── StylePanelView    — stroke/fill/width controls
    ├── LayersView         ← element stack, reorder
    ├── InspectorView      ← element property editor
    └── ExportView         ← PDF / PNG / JSON export via ExportViewModel
```

**Models (value types, Codable)**
- `BlueprintDocument: FileDocument` — document root
- `BlueprintCanvas: Codable` — canvas content + metadata
- `CanvasElement: Codable, Identifiable` — individual shape
- `ElementType: String, Codable` — 8 shape categories
- `DrawingTool` — current tool enum

**ViewModels (@MainActor ObservableObject)**
- `CanvasViewModel` — drawing state, undo/redo stack (depth 50), hit testing, snap-to-grid
- `ExportViewModel` — async PDF/PNG/JSON export pipeline

## App Features

- **8 shape types**: Rectangle, Rounded Rect, Circle, Triangle, Diamond, Line, Arrow, Text
- **Blueprint grid**: Scalable dot grid with major/minor lines and snap-to-grid
- **Undo/Redo**: 50-step in-memory history stack
- **Layer management**: reorder elements in the Layers tab
- **Element inspector**: edit position, size, colors, opacity, line width, label
- **3 export formats**: PDF (vector), PNG (raster), JSON (raw canvas data)
- **Document browser**: OS-native file picker via DocumentGroup (Files.app, iCloud Drive)
- **Dark blueprint theme**: `#0A2659` background, white strokes, cyan accent

## Apple Documentation Links

- [FileDocument — Apple Developer](https://developer.apple.com/documentation/swiftui/filedocument)
- [DocumentGroup — Apple Developer](https://developer.apple.com/documentation/swiftui/documentgroup)
- [UTType — Uniform Type Identifiers](https://developer.apple.com/documentation/uniformtypeidentifiers/uttype)
- [Setting Up a Document-Based App](https://developer.apple.com/documentation/uikit/view_controllers/adding_a_document_browser_to_your_app)

## Requirements

- iOS 16.2+
- Xcode 15+
- Swift 5.9

## Build

```bash
xcodegen generate
xcodebuild -scheme BlueprintPad -destination 'generic/platform=iOS Simulator' build
```
