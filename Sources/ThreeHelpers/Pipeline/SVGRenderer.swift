import CoreGraphics
import Foundation
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// A lightweight SVG element tree produced by ``SVGRenderer`` and used by ``SVGObject``.
@MainActor
public final class SVGElement {
    /// The SVG tag name.
    public let tagName: String
    /// The element attributes.
    public var attributes: [String: String] = [:]
    /// The child elements in document order.
    public var children: [SVGElement] = []
    /// The text content for text-like elements.
    public var textContent: String = ""
    /// The parent element when attached to an SVG tree.
    public weak var parent: SVGElement?

    /// Creates an SVG element with the given tag name.
    public init(tagName: String = "g") {
        self.tagName = tagName
    }

    /// Sets an attribute value.
    public func setAttribute(_ name: String, _ value: String) {
        attributes[name] = value
    }

    /// Returns an attribute value.
    public func getAttribute(_ name: String) -> String? {
        attributes[name]
    }

    /// Returns the child elements.
    public var childNodes: [SVGElement] { children }

    /// Appends a child element, detaching it from its previous parent.
    public func appendChild(_ child: SVGElement) {
        child.remove()
        child.parent = self
        children.append(child)
    }

    /// Removes a child element.
    public func removeChild(_ child: SVGElement) {
        if let index = children.firstIndex(where: { $0 === child }) {
            children.remove(at: index)
            child.parent = nil
        }
    }

    /// Removes this element from its parent.
    public func remove() {
        parent?.removeChild(self)
    }

    /// Serializes the element and its descendants as XML.
    public var outerHTML: String {
        var result = "<\(tagName)"
        for key in attributes.keys.sorted() {
            let escaped = (attributes[key] ?? "")
                .replacingOccurrences(of: "&", with: "&amp;")
                .replacingOccurrences(of: "\"", with: "&quot;")
            result += " \(key)=\"\(escaped)\""
        }
        if children.isEmpty && textContent.isEmpty {
            return result + "/>"
        }
        result += ">"
        result += textContent
        for child in children { result += child.outerHTML }
        result += "</\(tagName)>"
        return result
    }
}

/// A scene object whose custom SVG node is inserted by ``SVGRenderer``.
@MainActor
open class SVGObject: Object3D {
    /// Whether this object is an SVG object.
    public let isSVGObject = true
    /// The SVG node rendered at the object's projected position.
    public var node: SVGElement

    /// Creates an SVG object with the given node.
    public init(node: SVGElement = SVGElement()) {
        self.node = node
        super.init()
    }

    /// Creates an SVG object with a group node.
    public required init() {
        self.node = SVGElement()
        super.init()
    }

    /// Copies properties from another SVG object.
    @discardableResult
    public override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        if let source = source as? SVGObject {
            node = source.node
        }
        return self
    }
}

/// Renders a scene to an SVG element tree.
///
/// Native Swift equivalent: geometry is projected with ``Projector`` and emitted
/// as `path` elements inside a retained ``SVGElement`` tree.
@MainActor
public final class SVGRenderer {
    /// The root SVG element.
    public let domElement = SVGElement(tagName: "svg")
    /// Whether rendering clears previous child elements first.
    public var autoClear = true
    /// Whether projected objects are sorted by render order and depth.
    public var sortObjects = true
    /// Whether projected elements are sorted by render order and depth.
    public var sortElements = true
    /// Number of pixels used to overdraw triangle edges.
    public var overdraw: CGFloat = 0.5
    /// The output color space.
    public var outputColorSpace: ColorSpace = SRGBColorSpace
    /// Render statistics with `vertices` and `faces` counts under `render`.
    public var info: [String: [String: Int]] = ["render": ["vertices": 0, "faces": 0]]
    private var width: CGFloat = 0
    private var height: CGFloat = 0
    private var widthHalf: CGFloat = 0
    private var heightHalf: CGFloat = 0
    private var quality = 1
    private var precision: Int?
    private var clearColor = Color()
    private var clipBox = Box2()
    private var projector = Projector()
    private var color = Color()
    private var diffuseColor = Color()
    private var ambientLight = Color()
    private var directionalLight = Color()
    private var pointLight = Color()
    private var normalViewMatrix = Matrix3()
    private var currentPath = ""
    private var currentStyle = ""
    private var lights: [Light] = []
    private var viewProjectionMatrix = Matrix4()

    /// Creates an SVG renderer.
    public init() {}

    /// Sets rendering quality to `"high"` or `"low"`.
    public func setQuality(_ value: String) {
        switch value {
        case "high": quality = 1
        case "low": quality = 0
        default: break
        }
    }

    /// Sets the clear color.
    public func setClearColor(_ value: Color) {
        clearColor.set(value)
    }

    /// Sets the clear color from a hex value.
    public func setClearColor(hex: Int) {
        clearColor.set(hex)
    }

    /// Sets the clear color from a CSS style string.
    public func setClearColor(style: String) {
        clearColor.set(style)
    }

    /// Pixel ratio is ignored for vector output.
    public func setPixelRatio(_ value: CGFloat) {}

    /// Resizes the SVG view box.
    public func setSize(width: CGFloat, height: CGFloat) {
        self.width = width
        self.height = height
        widthHalf = width / 2
        heightHalf = height / 2
        domElement.setAttribute("viewBox", "\(-widthHalf) \(-heightHalf) \(width) \(height)")
        domElement.setAttribute("width", "\(width)")
        domElement.setAttribute("height", "\(height)")
        var min = Vector2(-widthHalf, -heightHalf)
        var max = Vector2(widthHalf, heightHalf)
        clipBox.min.copy(min)
        clipBox.max.copy(max)
        min.copy(Vector2())
        max.copy(Vector2())
    }

    /// Returns the current renderer size.
    public func getSize() -> (width: CGFloat, height: CGFloat) {
        (width, height)
    }

    /// Sets the number of fractional digits written to path coordinates.
    public func setPrecision(_ value: Int?) {
        precision = value
    }

    /// Removes all child elements and applies the clear color.
    public func clear() {
        domElement.children.removeAll()
        domElement.setAttribute("style", "background-color:\(clearColor.getStyle(outputColorSpace));")
    }

    /// Renders the scene with the given camera to SVG elements.
    public func render(_ scene: Object3D, _ camera: Camera) {
        guard let scene = scene as? Scene else { return }
        if let background = scene.background as? Color {
            domElement.children.removeAll()
            domElement.setAttribute("style", "background-color:\(background.getStyle(outputColorSpace));")
        } else if autoClear {
            clear()
        }
        info["render"] = ["vertices": 0, "faces": 0]
        scene.updateMatrixWorld()
        if camera.parent == nil { camera.updateMatrixWorld() }
        viewProjectionMatrix.multiplyMatrices(camera.projectionMatrix, camera.matrixWorldInverse)
        let data = projector.projectScene(scene, camera, sortObjects, sortElements)
        lights = data.lights
        normalViewMatrix.getNormalMatrix(camera.matrixWorldInverse)
        calculateLights()

        struct RenderItem {
            var isSVGObject: Bool
            var element: Any?
            var svgObject: SVGObject?
            var material: Material?
            var renderOrder: Int
            var z: CGFloat
        }
        var items: [RenderItem] = []
        for element in data.elements {
            let material: Material?
            if let face = element as? RenderableFace {
                material = face.material
            } else if let line = element as? RenderableLine {
                material = line.material
            } else if let sprite = element as? RenderableSprite {
                material = sprite.material
            } else {
                material = nil
            }
            guard let material, material.opacity != 0 else { continue }
            let z: CGFloat
            if let face = element as? RenderableFace {
                z = face.z
            } else if let line = element as? RenderableLine {
                z = line.z
            } else if let sprite = element as? RenderableSprite {
                z = sprite.z
            } else {
                z = 0
            }
            let order: Int
            if let face = element as? RenderableFace {
                order = face.renderOrder
            } else if let line = element as? RenderableLine {
                order = line.renderOrder
            } else if let sprite = element as? RenderableSprite {
                order = sprite.renderOrder
            } else {
                order = 0
            }
            items.append(
                RenderItem(
                    isSVGObject: false,
                    element: element,
                    svgObject: nil,
                    material: material,
                    renderOrder: order,
                    z: z,
                )
            )
        }
        var projectedObjects: [(SVGObject, CGFloat, CGFloat, CGFloat)] = []
        var projectedPositions: [ObjectIdentifier: (CGFloat, CGFloat)] = [:]
        scene.traverseVisible { object in
            guard let svgObject = object as? SVGObject else { return }
            var position = Vector3()
            position.setFromMatrixPosition(svgObject.matrixWorld)
            position.applyMatrix4(viewProjectionMatrix)
            if position.z < -1 || position.z > 1 { return }
            let x = position.x * widthHalf
            let y = -position.y * heightHalf
            projectedObjects.append((svgObject, x, y, position.z))
            projectedPositions[ObjectIdentifier(svgObject)] = (x, y)
            items.append(
                RenderItem(
                    isSVGObject: true,
                    element: nil,
                    svgObject: svgObject,
                    material: nil,
                    renderOrder: svgObject.renderOrder,
                    z: position.z,
                )
            )
        }
        if sortElements && !projectedObjects.isEmpty {
            items.sort { lhs, rhs in
                if lhs.renderOrder != rhs.renderOrder { return lhs.renderOrder < rhs.renderOrder }
                return lhs.z > rhs.z
            }
        }
        currentPath = ""
        currentStyle = ""
        for item in items {
            if item.isSVGObject, let svgObject = item.svgObject {
                flushPath()
                let projected = projectedPositions[ObjectIdentifier(svgObject)] ?? (0, 0)
                svgObject.node.setAttribute("transform", "translate(\(projected.0),\(projected.1))")
                domElement.appendChild(svgObject.node)
                continue
            }
            guard let element = item.element, let material = item.material else { continue }
            if let sprite = element as? RenderableSprite {
                var x = sprite.x
                var y = sprite.y
                x *= widthHalf
                y *= -heightHalf
                renderSprite(x: x, y: y, element: sprite, material: material)
            } else if let line = element as? RenderableLine {
                var x1 = line.v1.positionScreen.x * widthHalf
                var y1 = -line.v1.positionScreen.y * heightHalf
                var x2 = line.v2.positionScreen.x * widthHalf
                var y2 = -line.v2.positionScreen.y * heightHalf
                var elemBox = Box2()
                elemBox.setFromPoints([Vector2(x1, y1), Vector2(x2, y2)])
                if clipBox.intersectsBox(elemBox) {
                    renderLine(x1: x1, y1: y1, x2: x2, y2: y2, material: material)
                    _ = (x1, y1, x2, y2)
                    x1 = 0
                    y1 = 0
                    x2 = 0
                    y2 = 0
                }
            } else if let face = element as? RenderableFace {
                var x1 = face.v1.positionScreen.x * widthHalf
                var y1 = -face.v1.positionScreen.y * heightHalf
                var x2 = face.v2.positionScreen.x * widthHalf
                var y2 = -face.v2.positionScreen.y * heightHalf
                var x3 = face.v3.positionScreen.x * widthHalf
                var y3 = -face.v3.positionScreen.y * heightHalf
                if overdraw > 0 {
                    expand(&x1, &y1, &x2, &y2, overdraw)
                    expand(&x2, &y2, &x3, &y3, overdraw)
                    expand(&x3, &y3, &x1, &y1, overdraw)
                }
                var elemBox = Box2()
                elemBox.setFromPoints([Vector2(x1, y1), Vector2(x2, y2), Vector2(x3, y3)])
                if clipBox.intersectsBox(elemBox) {
                    renderFace3(
                        x1,
                        y1,
                        x2,
                        y2,
                        x3,
                        y3,
                        element: face,
                        material: material,
                    )
                }
            }
        }
        flushPath()
        _ = projectedObjects
    }

    private func convert(_ value: CGFloat) -> String {
        if let precision {
            return String(format: "%.\(precision)f", Double(value))
        }
        return String(Double(value))
    }

    private func calculateLights() {
        ambientLight.setRGB(0, 0, 0)
        directionalLight.setRGB(0, 0, 0)
        pointLight.setRGB(0, 0, 0)
        for light in lights {
            let color = light.color
            if light is AmbientLight {
                ambientLight.r += color.r
                ambientLight.g += color.g
                ambientLight.b += color.b
            } else if light is DirectionalLight {
                directionalLight.r += color.r
                directionalLight.g += color.g
                directionalLight.b += color.b
            } else if light is PointLight {
                pointLight.r += color.r
                pointLight.g += color.g
                pointLight.b += color.b
            }
        }
    }

    private func calculateLight(position: Vector3, normal: Vector3, color: inout Color) {
        for light in lights {
            let lightColor = light.color
            if let directional = light as? DirectionalLight {
                var lightPosition = Vector3()
                var targetPosition = Vector3()
                lightPosition.setFromMatrixPosition(directional.matrixWorld)
                targetPosition.setFromMatrixPosition(directional.target.matrixWorld)
                var lightDirection = Vector3()
                lightDirection.subVectors(lightPosition, targetPosition)
                lightDirection.normalize()
                var amount = normal.dot(lightDirection)
                if amount <= 0 { continue }
                amount *= directional.intensity
                color.r += lightColor.r * amount
                color.g += lightColor.g * amount
                color.b += lightColor.b * amount
            } else if let point = light as? PointLight {
                var lightPosition = Vector3()
                lightPosition.setFromMatrixPosition(point.matrixWorld)
                var direction = Vector3()
                direction.subVectors(lightPosition, position)
                direction.normalize()
                var amount = normal.dot(direction)
                if amount <= 0 { continue }
                if point.distance != 0 {
                    amount *= 1 - min(position.distanceTo(lightPosition) / point.distance, 1)
                }
                if amount == 0 { continue }
                amount *= point.intensity
                color.r += lightColor.r * amount
                color.g += lightColor.g * amount
                color.b += lightColor.b * amount
            }
        }
    }

    private func renderSprite(x: CGFloat, y: CGFloat, element: RenderableSprite, material: Material) {
        var scaleX = element.scale.x * widthHalf
        var scaleY = element.scale.y * heightHalf
        if let points = material as? PointsMaterial {
            scaleX *= points.size
            scaleY *= points.size
        }
        let path =
            "M\(convert(x - scaleX * 0.5)),\(convert(y - scaleY * 0.5))h\(convert(scaleX))v\(convert(scaleY))h\(convert(-scaleX))z"
        var style = ""
        if let sprite = material as? SpriteMaterial {
            style = "fill:\(sprite.color.getStyle(outputColorSpace));fill-opacity:\(sprite.opacity)"
            addPath(style, path)
        } else if let points = material as? PointsMaterial {
            style = "fill:\(points.color.getStyle(outputColorSpace));fill-opacity:\(points.opacity)"
            addPath(style, path)
        } else {
            addPath(style, path)
        }
    }

    private func renderLine(x1: CGFloat, y1: CGFloat, x2: CGFloat, y2: CGFloat, material: Material) {
        let path = "M\(convert(x1)),\(convert(y1))L\(convert(x2)),\(convert(y2))"
        if let line = material as? LineBasicMaterial {
            var style =
                "fill:none;stroke:\(line.color.getStyle(outputColorSpace));stroke-opacity:\(line.opacity);stroke-width:\(line.linewidth);stroke-linecap:\(line.linecap)"
            if let dashed = line as? LineDashedMaterial {
                style += ";stroke-dasharray:\(dashed.dashSize),\(dashed.gapSize)"
            }
            addPath(style, path)
        }
    }

    private func materialEmissive(_ material: Material) -> Color {
        if let m = material as? MeshBasicMaterial {
            _ = m
            return Color(0x000000)
        }
        if let m = material as? MeshLambertMaterial { return m.emissive }
        if let m = material as? MeshPhongMaterial { return m.emissive }
        if let m = material as? MeshStandardMaterial { return m.emissive }
        return Color(0x000000)
    }

    private func materialWireframe(_ material: Material) -> Bool {
        if let m = material as? MeshBasicMaterial { return m.wireframe }
        if let m = material as? MeshLambertMaterial { return m.wireframe }
        if let m = material as? MeshPhongMaterial { return m.wireframe }
        if let m = material as? MeshStandardMaterial { return m.wireframe }
        if let m = material as? MeshNormalMaterial { return m.wireframe }
        return false
    }

    private func wireframeStyle(_ material: Material, color: Color) -> String {
        var width: CGFloat = 1
        var cap = "round"
        var join = "round"
        if let m = material as? MeshBasicMaterial {
            width = m.wireframeLinewidth
            cap = m.wireframeLinecap
            join = m.wireframeLinejoin
        } else if let m = material as? MeshLambertMaterial {
            width = m.wireframeLinewidth
            cap = m.wireframeLinecap
            join = m.wireframeLinejoin
        } else if let m = material as? MeshPhongMaterial {
            width = m.wireframeLinewidth
            cap = m.wireframeLinecap
            join = m.wireframeLinejoin
        } else if let m = material as? MeshStandardMaterial {
            width = m.wireframeLinewidth
            cap = m.wireframeLinecap
            join = m.wireframeLinejoin
        } else if let m = material as? MeshNormalMaterial {
            width = m.wireframeLinewidth
        }
        return
            "fill:none;stroke:\(color.getStyle(outputColorSpace));stroke-opacity:\(material.opacity);stroke-width:\(width);stroke-linecap:\(cap);stroke-linejoin:\(join)"
    }

    private func renderFace3(
        _ x1: CGFloat,
        _ y1: CGFloat,
        _ x2: CGFloat,
        _ y2: CGFloat,
        _ x3: CGFloat,
        _ y3: CGFloat,
        element: RenderableFace,
        material: Material,
    ) {
        var stats = info["render"] ?? ["vertices": 0, "faces": 0]
        stats["vertices"] = (stats["vertices"] ?? 0) + 3
        stats["faces"] = (stats["faces"] ?? 0) + 1
        info["render"] = stats
        let path = "M\(convert(x1)),\(convert(y1))L\(convert(x2)),\(convert(y2))L\(convert(x3)),\(convert(y3))z"
        var style = ""
        if let basic = material as? MeshBasicMaterial {
            color.copy(basic.color)
            if basic.vertexColors { color.multiply(element.color) }
        } else if let lambert = material as? MeshLambertMaterial {
            diffuseColor.copy(lambert.color)
            if lambert.vertexColors { diffuseColor.multiply(element.color) }
            color.copy(ambientLight)
            var centroid = Vector3()
            centroid.copy(element.v1.positionWorld)
            centroid.add(element.v2.positionWorld)
            centroid.add(element.v3.positionWorld)
            centroid.divideScalar(3)
            var lit = color
            calculateLight(position: centroid, normal: element.normalModel, color: &lit)
            lit.multiply(diffuseColor)
            lit.add(lambert.emissive)
            color = lit
        } else if let phong = material as? MeshPhongMaterial {
            diffuseColor.copy(phong.color)
            if phong.vertexColors { diffuseColor.multiply(element.color) }
            color.copy(ambientLight)
            var centroid = Vector3()
            centroid.copy(element.v1.positionWorld)
            centroid.add(element.v2.positionWorld)
            centroid.add(element.v3.positionWorld)
            centroid.divideScalar(3)
            var lit = color
            calculateLight(position: centroid, normal: element.normalModel, color: &lit)
            lit.multiply(diffuseColor)
            lit.add(phong.emissive)
            color = lit
        } else if let standard = material as? MeshStandardMaterial {
            diffuseColor.copy(standard.color)
            if standard.vertexColors { diffuseColor.multiply(element.color) }
            color.copy(ambientLight)
            var centroid = Vector3()
            centroid.copy(element.v1.positionWorld)
            centroid.add(element.v2.positionWorld)
            centroid.add(element.v3.positionWorld)
            centroid.divideScalar(3)
            var lit = color
            calculateLight(position: centroid, normal: element.normalModel, color: &lit)
            lit.multiply(diffuseColor)
            lit.add(standard.emissive)
            color = lit
        } else if material is MeshNormalMaterial {
            var normal = Vector3()
            normal.copy(element.normalModel)
            normal.applyMatrix3(normalViewMatrix)
            normal.normalize()
            color.setRGB(normal.x, normal.y, normal.z)
            color.multiplyScalar(0.5)
            color.addScalar(0.5)
        }
        if materialWireframe(material) {
            style = wireframeStyle(material, color: color)
        } else {
            style = "fill:\(color.getStyle(outputColorSpace));fill-opacity:\(material.opacity)"
        }
        addPath(style, path)
        _ = materialEmissive(material)
    }

    private func expand(
        _ x1: inout CGFloat,
        _ y1: inout CGFloat,
        _ x2: inout CGFloat,
        _ y2: inout CGFloat,
        _ pixels: CGFloat,
    ) {
        var dx = x2 - x1
        var dy = y2 - y1
        let det = dx * dx + dy * dy
        if det == 0 { return }
        let idet = pixels / sqrt(det)
        dx *= idet
        dy *= idet
        x2 += dx
        y2 += dy
        x1 -= dx
        y1 -= dy
    }

    private func addPath(_ style: String, _ path: String) {
        if currentStyle == style {
            currentPath += path
        } else {
            flushPath()
            currentStyle = style
            currentPath = path
        }
    }

    private func flushPath() {
        if !currentPath.isEmpty {
            let path = SVGElement(tagName: "path")
            if quality == 0 { path.setAttribute("shape-rendering", "crispEdges") }
            path.setAttribute("d", currentPath)
            path.setAttribute("style", currentStyle)
            domElement.appendChild(path)
        }
        currentPath = ""
        currentStyle = ""
    }
}
