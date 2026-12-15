import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

#if os(macOS)
    import AppKit

    @MainActor
    final class HTMLTestView: NSView {
        var downs = 0
        override var isFlipped: Bool { true }
        override func draw(_ dirtyRect: NSRect) {
            NSColor.red.setFill()
            bounds.fill()
        }
        override func mouseDown(with event: NSEvent) {
            downs += 1
        }
    }

    @MainActor
    @Suite("HTMLMesh")
    struct HTMLMeshTests {
        @Test("Snapshots a platform view, sizes the plane, and forwards events")
        func mesh() {
            let view = HTMLTestView(frame: NSRect(x: 0, y: 0, width: 100, height: 50))
            let mesh = HTMLMesh(dom: view)
            #expect(mesh.type == "HTMLMesh")
            let material = mesh.material as? MeshBasicMaterial
            #expect(material?.transparent == true)
            #expect(material?.toneMapped == false)
            let texture = material?.map
            #expect(texture != nil)
            #expect(texture?.colorSpace == SRGBColorSpace)
            #expect(texture?.anisotropy == 16)
            #expect(texture?.minFilter == LinearFilter)
            #expect(texture?.magFilter == LinearFilter)
            #expect(texture?.generateMipmaps == false)
            if case .cgImage(let image)? = texture?.image {
                #expect(image.width > 0)
                #expect(image.height > 0)
                #expect(abs(image.width * 50 - image.height * 100) <= 100)
            } else {
                Issue.record("Expected a CGImage snapshot")
            }
            let snapshot = texture?.image?.size
            let geometry = mesh.geometry as? PlaneGeometry
            #expect(abs((geometry?.parameters.width ?? 0) - CGFloat(snapshot?.width ?? 0) * 0.001) < 1e-5)
            #expect(abs((geometry?.parameters.height ?? 0) - CGFloat(snapshot?.height ?? 0) * 0.001) < 1e-5)
            mesh.dispatchEvent(Event("mousedown", details: ["x": CGFloat(10), "y": CGFloat(10)]))
            #expect(view.downs == 1)
            view.frame.size = CGSize(width: 80, height: 40)
            mesh.update()
            let updatedGeometry = mesh.geometry as? PlaneGeometry
            let updatedSnapshot = (mesh.material as? MeshBasicMaterial)?.map?.image?.size
            #expect(abs((updatedGeometry?.parameters.width ?? 0) - CGFloat(updatedSnapshot?.width ?? 0) * 0.001) < 1e-5)
            #expect(
                abs((updatedGeometry?.parameters.height ?? 0) - CGFloat(updatedSnapshot?.height ?? 0) * 0.001) < 1e-5
            )
            mesh.dispose()
            let empty = HTMLMesh()
            #expect(empty.type == "HTMLMesh")
            empty.dispose()
        }
    }
#endif
