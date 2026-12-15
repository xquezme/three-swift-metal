import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWAxesHelper)
@MainActor
public final class TSWAxesHelper: TSWObject3D {
    public override init() { super.init(object: AxesHelper()) }
    @objc(initWithSize:) public convenience init(size: CGFloat) {
        self.init()
        object = AxesHelper(size)
    }
}

@objc(TSWGridHelper)
@MainActor
public final class TSWGridHelper: TSWObject3D {
    @objc(initWithSize:divisions:color1Hex:color2Hex:)
    public init(size: CGFloat, divisions: CGFloat, color1Hex: UInt32, color2Hex: UInt32) {
        super.init(object: GridHelper(size, divisions, Color(Int(color1Hex)), Color(Int(color2Hex))))
    }
    @objc public convenience init(size: CGFloat, divisions: CGFloat) {
        self.init(size: size, divisions: divisions, color1Hex: 0x444444, color2Hex: 0x888888)
    }
}

@objc(TSWArrowHelper)
@MainActor
public final class TSWArrowHelper: TSWObject3D {
    @objc(initWithDirection:origin:length:colorHex:headLength:headWidth:)
    public init(
        direction: TSWVector3,
        origin: TSWVector3,
        length: CGFloat,
        colorHex: UInt32,
        headLength: CGFloat,
        headWidth: CGFloat,
    ) {
        super.init(
            object: ArrowHelper(direction.value, origin.value, length, Color(Int(colorHex)), headLength, headWidth)
        )
    }
    @objc public convenience init(direction: TSWVector3, origin: TSWVector3, length: CGFloat) {
        self.init(
            direction: direction,
            origin: origin,
            length: length,
            colorHex: 0xffff00,
            headLength: 0.2 * length,
            headWidth: 0.2 * 0.4 * length,
        )
    }
}

@objc(TSWBoxHelper)
@MainActor
public final class TSWBoxHelper: TSWObject3D {
    @objc(initWithObject:colorHex:)
    public init(object: TSWObject3D?, colorHex: UInt32) {
        super.init(object: BoxHelper(object?.object, Color(Int(colorHex))))
    }
    @objc public func update() { (object as! BoxHelper).update() }
}

@objc(TSWBox3Helper)
@MainActor
public final class TSWBox3Helper: TSWObject3D {
    @objc(initWithBox:colorHex:)
    public init(box: TSWBox3, colorHex: UInt32) {
        super.init(object: Box3Helper(box.value, Color(Int(colorHex))))
    }
}

@objc(TSWCameraHelper)
@MainActor
public final class TSWCameraHelper: TSWObject3D {
    @objc(initWithCamera:)
    public init(camera: TSWPerspectiveCamera) {
        super.init(object: CameraHelper(camera.camera))
    }
    @objc public func update() { (object as! CameraHelper).update() }
}

@objc(TSWPlaneHelper)
@MainActor
public final class TSWPlaneHelper: TSWObject3D {
    @objc(initWithPlane:size:colorHex:)
    public init(plane: TSWPlane, size: CGFloat, colorHex: UInt32) {
        super.init(object: PlaneHelper(plane.value, size, Color(Int(colorHex))))
    }
}

@objc(TSWPolarGridHelper)
@MainActor
public final class TSWPolarGridHelper: TSWObject3D {
    @objc(initWithRadius:sectors:rings:divisions:color1Hex:color2Hex:)
    public init(
        radius: CGFloat,
        sectors: CGFloat,
        rings: CGFloat,
        divisions: CGFloat,
        color1Hex: UInt32,
        color2Hex: UInt32,
    ) {
        super.init(
            object: PolarGridHelper(radius, sectors, rings, divisions, Color(Int(color1Hex)), Color(Int(color2Hex)))
        )
    }
}

@objc(TSWRectAreaLightHelper)
@MainActor
public final class TSWRectAreaLightHelper: TSWObject3D {
    @objc(initWithLight:)
    public init(light: TSWRectAreaLight) {
        super.init(object: RectAreaLightHelper(light.object as! RectAreaLight))
    }
}

@objc(TSWSkeletonHelper)
@MainActor
public final class TSWSkeletonHelper: TSWObject3D {
    @objc(initWithObject:)
    public init(object: TSWObject3D) {
        super.init(object: SkeletonHelper(object.object))
    }
}

@objc(TSWVertexNormalsHelper)
@MainActor
public final class TSWVertexNormalsHelper: TSWObject3D {
    @objc(initWithMesh:size:colorHex:)
    public init(mesh: TSWMesh, size: CGFloat, colorHex: UInt32) {
        super.init(object: VertexNormalsHelper(mesh.object as! Mesh, size, Color(Int(colorHex))))
    }
    @objc public func update() { (object as! VertexNormalsHelper).update() }
}

@objc(TSWVertexTangentsHelper)
@MainActor
public final class TSWVertexTangentsHelper: TSWObject3D {
    @objc(initWithMesh:size:colorHex:)
    public init(mesh: TSWMesh, size: CGFloat, colorHex: UInt32) {
        super.init(object: VertexTangentsHelper(mesh.object as! Mesh, size, Color(Int(colorHex))))
    }
    @objc public func update() { (object as! VertexTangentsHelper).update() }
}

@objc(TSWGyroscope)
@MainActor
public final class TSWGyroscope: TSWObject3D {
    public override init() {
        super.init(object: Gyroscope())
    }
}

@objc(TSWMorphBlendMesh)
@MainActor
public final class TSWMorphBlendMesh: TSWObject3D {
    private var morph: MorphBlendMesh { object as! MorphBlendMesh }

    public override init() {
        super.init(object: MorphBlendMesh())
    }

    @objc public var firstAnimation: String? { morph.firstAnimation }
    @objc(createAnimation:start:end:fps:) public func createAnimation(
        _ name: String,
        start: Int,
        end: Int,
        fps: CGFloat,
    ) {
        morph.createAnimation(name, start: start, end: end, fps: fps)
    }
    @objc(autoCreateAnimations:) public func autoCreateAnimations(_ fps: CGFloat) { morph.autoCreateAnimations(fps) }
    @objc public func setAnimationDirectionForward(_ name: String) { morph.setAnimationDirectionForward(name) }
    @objc public func setAnimationDirectionBackward(_ name: String) { morph.setAnimationDirectionBackward(name) }
    @objc(setAnimationFPS:to:) public func setAnimationFPS(_ name: String, _ fps: CGFloat) {
        morph.setAnimationFPS(name, fps)
    }
    @objc(setAnimationDuration:to:) public func setAnimationDuration(_ name: String, _ duration: CGFloat) {
        morph.setAnimationDuration(name, duration)
    }
    @objc(setAnimationWeight:to:) public func setAnimationWeight(_ name: String, _ weight: CGFloat) {
        morph.setAnimationWeight(name, weight: weight)
    }
    @objc(setAnimationTime:to:) public func setAnimationTime(_ name: String, _ time: CGFloat) {
        morph.setAnimationTime(name, time)
    }
    @objc public func getAnimationTime(_ name: String) -> CGFloat { morph.getAnimationTime(name) }
    @objc public func getAnimationDuration(_ name: String) -> CGFloat { morph.getAnimationDuration(name) }
    @objc public func playAnimation(_ name: String) { morph.playAnimation(name) }
    @objc public func stopAnimation(_ name: String) { morph.stopAnimation(name) }
    @objc public func update(_ delta: CGFloat) { morph.update(delta) }
}

@objc(TSWSelectionBox)
@MainActor
public final class TSWSelectionBox: NSObject {
    private let selection: SelectionBox

    @objc(initWithCamera:scene:)
    public init(camera: TSWObject3D, scene: TSWScene) {
        selection = SelectionBox(camera.object as? Camera ?? PerspectiveCamera(), scene.scene)
        super.init()
    }

    @objc(initWithCamera:scene:deep:)
    public init(camera: TSWObject3D, scene: TSWScene, deep: CGFloat) {
        selection = SelectionBox(camera.object as? Camera ?? PerspectiveCamera(), scene.scene, deep: deep)
        super.init()
    }

    @objc public var startPoint: TSWVector3 {
        get { TSWVector3(value: selection.startPoint) }
        set { selection.startPoint = newValue.value }
    }

    @objc public var endPoint: TSWVector3 {
        get { TSWVector3(value: selection.endPoint) }
        set { selection.endPoint = newValue.value }
    }

    @objc public var deep: CGFloat {
        get { selection.deep }
        set { selection.deep = newValue }
    }

    @objc public var collection: [TSWObject3D] {
        selection.collection.map(TSWObject3D.init(object:))
    }

    @objc public var instances: [String: [Int]] { selection.instances }
    @objc public var batches: [String: [Int]] { selection.batches }

    @objc(select:endPoint:)
    public func select(startPoint: TSWVector3, endPoint: TSWVector3) -> [TSWObject3D] {
        selection.select(startPoint.value, endPoint.value).map(TSWObject3D.init(object:))
    }
}
