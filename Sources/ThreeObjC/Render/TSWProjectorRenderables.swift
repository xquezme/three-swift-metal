import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWRenderableObject)
@MainActor
public final class TSWRenderableObject: NSObject {
    let value: RenderableObject
    public override init() {
        value = RenderableObject()
        super.init()
    }
    init(value: RenderableObject) {
        self.value = value
        super.init()
    }
    @objc public var id: Int {
        get { value.id }
        set { value.id = newValue }
    }
    @objc public var projection: String {
        get { value.projection }
        set { value.projection = newValue }
    }
    @objc public var z: CGFloat {
        get { value.z }
        set { value.z = newValue }
    }
    @objc public var renderOrder: Int {
        get { value.renderOrder }
        set { value.renderOrder = newValue }
    }
}

@objc(TSWRenderableFace)
@MainActor
public final class TSWRenderableFace: NSObject {
    let value = RenderableFace()
    public override init() { super.init() }
    @objc public var id: Int {
        get { value.id }
        set { value.id = newValue }
    }
    @objc public var z: CGFloat {
        get { value.z }
        set { value.z = newValue }
    }
    @objc public var renderOrder: Int {
        get { value.renderOrder }
        set { value.renderOrder = newValue }
    }
    @objc public var color: TSWColor { TSWColor(value: value.color) }
    @objc public var color2: TSWColor { TSWColor(value: value.color2) }
    @objc public var color3: TSWColor { TSWColor(value: value.color3) }
    @objc public var vertexNormalsLength: Int {
        get { value.vertexNormalsLength }
        set { value.vertexNormalsLength = newValue }
    }
}

@objc(TSWRenderableVertex)
@MainActor
public final class TSWRenderableVertex: NSObject {
    let value = RenderableVertex()
    public override init() { super.init() }
    @objc public var position: TSWVector3 { TSWVector3(value: value.position) }
    @objc public var positionWorld: TSWVector3 { TSWVector3(value: value.positionWorld) }
    @objc public var positionScreen: TSWVector4 { TSWVector4(value: value.positionScreen) }
    @objc public var visible: Bool {
        get { value.visible }
        set { value.visible = newValue }
    }
    @objc(copy:) public func copy(_ vertex: TSWRenderableVertex) { value.copy(vertex.value) }
}

@objc(TSWRenderableLine)
@MainActor
public final class TSWRenderableLine: NSObject {
    let value = RenderableLine()
    public override init() { super.init() }
    @objc public var id: Int {
        get { value.id }
        set { value.id = newValue }
    }
    @objc public var z: CGFloat {
        get { value.z }
        set { value.z = newValue }
    }
    @objc public var renderOrder: Int {
        get { value.renderOrder }
        set { value.renderOrder = newValue }
    }
    @objc public var vertexColors: [TSWColor] { value.vertexColors.map { TSWColor(value: $0) } }
}

@objc(TSWRenderableSprite)
@MainActor
public final class TSWRenderableSprite: NSObject {
    let value = RenderableSprite()
    public override init() { super.init() }
    @objc public var id: Int {
        get { value.id }
        set { value.id = newValue }
    }
    @objc public var x: CGFloat {
        get { value.x }
        set { value.x = newValue }
    }
    @objc public var y: CGFloat {
        get { value.y }
        set { value.y = newValue }
    }
    @objc public var z: CGFloat {
        get { value.z }
        set { value.z = newValue }
    }
    @objc public var rotation: CGFloat {
        get { value.rotation }
        set { value.rotation = newValue }
    }
    @objc public var scale: TSWVector2 { TSWVector2(value: value.scale) }
    @objc public var renderOrder: Int {
        get { value.renderOrder }
        set { value.renderOrder = newValue }
    }
}
