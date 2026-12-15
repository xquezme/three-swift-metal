import Foundation
import Testing
import ThreeCore
import ThreeHelpers
import ThreeMath
import ThreeObjects

#if os(macOS)
    import AppKit

    @MainActor
    @Suite("CSS2DRenderer")
    struct CSS2DRendererTests {
        @Test("Projects views, hides invisible objects, and sorts depth")
        func projectsViews() throws {
            let scene = Scene()
            let camera = PerspectiveCamera(60, 1, 0.1, 100)
            camera.position.set(0, 0, 5)
            try camera.lookAt(Vector3())
            let view = NSView(frame: NSRect(x: 0, y: 0, width: 20, height: 10))
            let object = CSS2DObject(element: view)
            #expect(object.isCSS2DObject)
            #expect(object.center.x == 0.5)
            #expect(object.center.y == 0.5)
            scene.add(object)
            let farView = NSView(frame: NSRect(x: 0, y: 0, width: 10, height: 10))
            let farObject = CSS2DObject(element: farView)
            farObject.position.set(0, 0, -2)
            farObject.renderOrder = 5
            scene.add(farObject)
            let renderer = CSS2DRenderer()
            renderer.setSize(width: 100, height: 100)
            #expect(renderer.getSize().width == 100)
            #expect(renderer.getSize().height == 100)
            renderer.render(scene, camera)
            #expect(!view.isHidden)
            #expect(view.superview === (renderer.domElement as? NSView))
            #expect(abs(view.frame.origin.x - 40) < 0.5)
            #expect(abs(view.frame.origin.y - 45) < 0.5)
            #expect((view.layer?.zPosition ?? 0) > 0)
            #expect((farView.layer?.zPosition ?? 0) > (view.layer?.zPosition ?? 0))
            object.visible = false
            renderer.render(scene, camera)
            #expect(view.isHidden)
            object.visible = true
            object.position.set(0, 0, 10)
            renderer.render(scene, camera)
            #expect(view.isHidden)
            object.rotation2D = CGFloat.pi / 2
            object.center.set(0, 0)
            object.position.set(0, 0, 0)
            renderer.render(scene, camera)
            #expect(!view.isHidden)
            renderer.sortObjects = false
            renderer.render(scene, camera)
            let copy = CSS2DObject(element: NSView())
            copy.copy(object)
            #expect(copy.rotation2D == object.rotation2D)
            #expect(copy.center.x == 0)
        }
    }
#endif
