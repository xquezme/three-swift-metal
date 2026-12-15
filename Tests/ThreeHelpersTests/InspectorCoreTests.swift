import Foundation
import Testing
import ThreeHelpers

@MainActor
@Suite("InspectorCore")
struct InspectorCoreTests {
    @Test("Creates inspector tabs and tracks renderer frames")
    func inspectorLifecycle() {
        let inspector = Inspector(options: InspectorOptions(nonce: "abc"))
        #expect(inspector.nonce == "abc")
        #expect(inspector.isRendererInspector)
        #expect(inspector.performance.id.isEmpty == false)
        inspector.begin()
        #expect(inspector.currentFrame != nil)
        inspector.finish()
        #expect(inspector.frames.count == 1)
        #expect(inspector.lastFrame != nil)

        let source = InspectorRendererSource()
        #expect(source.hasInitialized())
        let renderer = RendererInspector()
        renderer.setRenderer(source)
        #expect(renderer.getRenderer() === source)
        renderer.dispose()

        let extensionTab = Extension("Custom")
        #expect(extensionTab.isExtension)
        #expect(extensionTab.serialize() == nil || extensionTab.serialize()?.isEmpty == true)
    }
}
