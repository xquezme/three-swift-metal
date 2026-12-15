import Foundation
import Testing
import ThreeCore
import ThreeHelpers
import ThreeMath
import ThreeObjects

#if os(macOS)
    import AppKit

    @MainActor
    @Suite("CSS3DRenderer")
    struct CSS3DRendererTests {
        @Test("Applies world and billboard transforms and hides invisible objects")
        func rendersViews() throws {
            let scene = Scene()
            let camera = PerspectiveCamera(60, 1, 0.1, 100)
            camera.position.set(0, 0, 5)
            try camera.lookAt(Vector3())
            let view = NSView(frame: NSRect(x: 0, y: 0, width: 40, height: 20))
            let object = CSS3DObject(element: view)
            object.position.set(1, 2, 3)
            #expect(object.isCSS3DObject)
            scene.add(object)
            let spriteView = NSView(frame: NSRect(x: 0, y: 0, width: 20, height: 20))
            let sprite = CSS3DSprite(element: spriteView)
            sprite.rotation2D = 0.5
            sprite.position.set(-1, 0, 0)
            #expect(sprite.isCSS3DSprite)
            scene.add(sprite)
            let renderer = CSS3DRenderer()
            renderer.setSize(width: 100, height: 50)
            #expect(renderer.getSize().width == 100)
            renderer.render(scene, camera)
            #expect(!view.isHidden)
            #expect(view.superview != nil)
            #expect(spriteView.superview != nil)
            #expect(view.layer != nil)
            let transform = view.layer?.transform
            #expect(abs(Double((transform?.m41 ?? 0)) - 1) < 1e-4)
            #expect(abs(Double((transform?.m42 ?? 0)) - 2) < 1e-4)
            #expect(abs(Double((transform?.m43 ?? 0)) - 3) < 1e-4)
            #expect(abs(Double((spriteView.layer?.transform.m41 ?? 0)) + 1) < 1e-4)
            object.visible = false
            renderer.render(scene, camera)
            #expect(view.isHidden)
            object.visible = true
            renderer.render(scene, camera)
            #expect(!view.isHidden)
            let copy = CSS3DSprite(element: NSView())
            copy.copy(sprite)
            #expect(copy.rotation2D == 0.5)
            let plane = CSS3DObject(element: NSView())
            plane.copy(object)
            #expect(plane.position.x == 1)
        }
    }
#endif
