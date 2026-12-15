import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWCSS2DObject)
@MainActor
public final class TSWCSS2DObject: NSObject {
    let value: CSS2DObject
    init(value: CSS2DObject) {
        self.value = value
        super.init()
    }
    @objc(initWithElement:) public convenience init(element: AnyObject) {
        self.init(value: CSS2DObject(element: element))
    }
    @objc public override init() {
        self.value = CSS2DObject()
        super.init()
    }
    @objc public var object: TSWObject3D { TSWObject3D(object: value) }
    @objc public var rotation2D: CGFloat {
        get { value.rotation2D }
        set { value.rotation2D = newValue }
    }
    @objc public var centerX: CGFloat {
        get { value.center.x }
        set { value.center.set(newValue, value.center.y) }
    }
    @objc public var centerY: CGFloat {
        get { value.center.y }
        set { value.center.set(value.center.x, newValue) }
    }
}

@objc(TSWCSS2DRenderer)
@MainActor
public final class TSWCSS2DRenderer: NSObject {
    let value: CSS2DRenderer
    init(value: CSS2DRenderer) {
        self.value = value
        super.init()
    }
    @objc(initWithElement:) public convenience init(element: AnyObject?) {
        self.init(value: CSS2DRenderer(element: element))
    }
    @objc override public init() {
        self.value = CSS2DRenderer()
        super.init()
    }
    @objc public var sortObjects: Bool {
        get { value.sortObjects }
        set { value.sortObjects = newValue }
    }
    @objc(setSizeWidth:height:) public func setSize(width: CGFloat, height: CGFloat) {
        value.setSize(width: width, height: height)
    }
    @objc public var width: CGFloat { value.getSize().width }
    @objc public var height: CGFloat { value.getSize().height }
    @objc(renderScene:camera:) public func render(_ scene: TSWScene, _ camera: TSWPerspectiveCamera) {
        value.render(scene.scene, camera.camera)
    }
}
