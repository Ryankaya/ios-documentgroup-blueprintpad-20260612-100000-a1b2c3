import SwiftUI
import UniformTypeIdentifiers

struct BlueprintDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.blueprint] }
    static var writableContentTypes: [UTType] { [.blueprint] }

    var canvas: BlueprintCanvas

    init(canvas: BlueprintCanvas = .empty) {
        self.canvas = canvas
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        do {
            canvas = try JSONDecoder().decode(BlueprintCanvas.self, from: data)
        } catch {
            throw CocoaError(.fileReadCorruptFile)
        }
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(canvas)
        return FileWrapper(regularFileWithContents: data)
    }
}
