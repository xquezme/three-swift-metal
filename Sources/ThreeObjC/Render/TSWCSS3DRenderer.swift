import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWCSS3DObject)
@MainActor
public final class TSWCSS3DObject: NSObject {
    let value: CSS3DObject
    init(value: CSS3DObject) {
        self.value = value
        super.init()
    }
    @objc public override init() {
        self.value = CSS3DObject()
        super.init()
    }
    @objc(initWithElement:) public convenience init(element: AnyObject) {
        self.init(value: CSS3DObject(element: element))
    }
    @objc public var object: TSWObject3D { TSWObject3D(object: value) }
}

@objc(TSWCSS3DSprite)
@MainActor
public final class TSWCSS3DSprite: NSObject {
    let value: CSS3DSprite
    init(value: CSS3DSprite) {
        self.value = value
        super.init()
    }
    @objc public override init() {
        self.value = CSS3DSprite()
        super.init()
    }
    @objc public var rotation2D: CGFloat {
        get { value.rotation2D }
        set { value.rotation2D = newValue }
    }
    @objc public var object: TSWObject3D { TSWObject3D(object: value) }
}

@objc(TSWCSS3DRenderer)
@MainActor
public final class TSWCSS3DRenderer: NSObject {
    let value: CSS3DRenderer
    init(value: CSS3DRenderer) {
        self.value = value
        super.init()
    }
    @objc public override init() {
        self.value = CSS3DRenderer()
        super.init()
    }
    @objc(initWithElement:) public convenience init(element: AnyObject?) {
        self.init(value: CSS3DRenderer(element: element))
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
