import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWSVGElement)
@MainActor
public final class TSWSVGElement: NSObject {
    let element: SVGElement

    init(element: SVGElement) {
        self.element = element
        super.init()
    }

    @objc(initWithTagName:) public convenience init(tagName: String) {
        self.init(element: SVGElement(tagName: tagName))
    }

    @objc public override init() {
        self.element = SVGElement()
        super.init()
    }

    @objc public var tagName: String { element.tagName }
    @objc public var childCount: Int { element.children.count }
    @objc public var outerHTML: String { element.outerHTML }

    @objc(setAttributeValue:value:) public func setAttribute(_ name: String, _ value: String) {
        element.setAttribute(name, value)
    }

    @objc(attributeNamed:) public func getAttribute(_ name: String) -> String? {
        element.getAttribute(name)
    }

    @objc(appendChild:) public func appendChild(_ child: TSWSVGElement) {
        element.appendChild(child.element)
    }

    @objc(removeChild:) public func removeChild(_ child: TSWSVGElement) {
        element.removeChild(child.element)
    }
}

@objc(TSWSVGObject)
@MainActor
public final class TSWSVGObject: TSWObject3D {
    var svgObject: SVGObject { object as! SVGObject }

    public override init() { super.init(object: SVGObject()) }

    @objc(initWithNode:) public convenience init(node: TSWSVGElement) {
        self.init(svgObject: SVGObject(node: node.element))
    }

    private init(svgObject: SVGObject) {
        super.init(object: svgObject)
    }

    @objc public var node: TSWSVGElement { TSWSVGElement(element: svgObject.node) }
}

@objc(TSWSVGRenderer)
@MainActor
public final class TSWSVGRenderer: NSObject {
    private let renderer = SVGRenderer()
    @objc public override init() { super.init() }
    @objc public var domElement: TSWSVGElement { TSWSVGElement(element: renderer.domElement) }
    @objc public var autoClear: Bool {
        get { renderer.autoClear }
        set { renderer.autoClear = newValue }
    }
    @objc(setSizeWidth:height:) public func setSize(width: CGFloat, height: CGFloat) {
        renderer.setSize(width: width, height: height)
    }
    @objc public var width: CGFloat { renderer.getSize().width }
    @objc public var height: CGFloat { renderer.getSize().height }
    @objc public var overdraw: CGFloat {
        get { renderer.overdraw }
        set { renderer.overdraw = newValue }
    }
    @objc public var vertices: Int { renderer.info["render"]?["vertices"] ?? 0 }
    @objc public var faces: Int { renderer.info["render"]?["faces"] ?? 0 }
    @objc public func clear() { renderer.clear() }
    @objc(renderScene:camera:) public func render(_ scene: TSWScene, _ camera: TSWPerspectiveCamera) {
        renderer.render(scene.scene, camera.camera)
    }
}
