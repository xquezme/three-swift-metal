import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("SVGRenderer")
struct SVGRendererTests {
    @Test("Renders faces, lines, sprites, and SVG objects into SVG elements")
    func renderSVG() throws {
        let scene = Scene()
        scene.background = Color(0x000000)
        let camera = PerspectiveCamera(60, 1, 0.1, 100)
        camera.position.set(0, 0, 5)
        try camera.lookAt(Vector3())
        let red = MeshBasicMaterial()
        red.color = Color(0xff0000)
        let box = Mesh(BoxGeometry(1, 1, 1), red)
        scene.add(box)

        let lineGeometry = BufferGeometry()
        lineGeometry.setAttribute("position", Float32BufferAttribute([-1, 1, 0, 1, 1, 0], 3))
        let lineMaterial = LineBasicMaterial()
        lineMaterial.color = Color(0x00ff00)
        let line = LineSegments(lineGeometry, lineMaterial)
        scene.add(line)

        let spriteMaterial = SpriteMaterial()
        spriteMaterial.color = Color(0x0000ff)
        let sprite = Sprite(spriteMaterial)
        sprite.position.set(0, 0, 1)
        scene.add(sprite)

        let svgElement = SVGElement(tagName: "rect")
        svgElement.setAttribute("width", "10")
        svgElement.setAttribute("height", "10")
        let svgObject = SVGObject(node: svgElement)
        svgObject.position.set(0, 0, 0)
        scene.add(svgObject)

        let renderer = SVGRenderer()
        renderer.setSize(width: 100, height: 100)
        #expect(renderer.getSize().width == 100)
        #expect(renderer.domElement.getAttribute("viewBox") == "-50.0 -50.0 100.0 100.0")
        renderer.setClearColor(hex: 0x112233)
        renderer.setQuality("low")
        renderer.setPrecision(2)
        renderer.render(scene, camera)
        #expect(renderer.info["render"]?["faces"] == 12)
        #expect(renderer.info["render"]?["vertices"] == 36)
        let paths = renderer.domElement.children.filter { $0.tagName == "path" }
        #expect(!paths.isEmpty)
        let html = renderer.domElement.outerHTML
        #expect(html.contains("fill:"))
        #expect(html.contains("stroke:"))
        #expect(html.contains("shape-rendering=\"crispEdges\""))
        #expect(html.contains("translate("))
        #expect(html.contains("<rect "))
        #expect(svgElement.parent === renderer.domElement)
        let transforms = svgElement.getAttribute("transform") ?? ""
        #expect(transforms.hasPrefix("translate("))

        renderer.render(scene, camera)
        #expect(renderer.info["render"]?["faces"] == 12)
        renderer.clear()
        #expect(renderer.domElement.children.isEmpty)
        #expect(renderer.domElement.getAttribute("style")?.contains("background-color:") == true)

        renderer.setQuality("high")
        renderer.setPrecision(nil)
        renderer.autoClear = false
        renderer.setSize(width: 50, height: 40)
        #expect(renderer.getSize().height == 40)
        renderer.setPixelRatio(2)
        let copy = SVGObject()
        copy.copy(svgObject)
        #expect(copy.isSVGObject)
        #expect(copy.node === svgElement)
        #expect(svgElement.outerHTML.contains("<rect"))
    }
}
