import SwiftUI

@main
struct BlueprintPadApp: App {
    var body: some Scene {
        DocumentGroup(newDocument: BlueprintDocument()) { file in
            ContentView(document: file.$document)
        }
    }
}
