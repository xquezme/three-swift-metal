import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWCSMOptions)
@MainActor
public final class TSWCSMOptions: NSObject {
    var camera: TSWPerspectiveCamera?
    var parent: TSWObject3D?
    @objc public var cascades: Int = 3
    @objc public var maxFar: CGFloat = 100000
    @objc public var mode: String = "practical"
    @objc public var shadowMapSize: Int = 2048
    @objc public var shadowBias: CGFloat = 0.000001
    @objc public var lightDirection = TSWVector3()
    @objc public var lightIntensity: CGFloat = 3
    @objc public var lightNear: CGFloat = 1
    @objc public var lightFar: CGFloat = 2000
    @objc public var lightMargin: CGFloat = 200
    @objc public override init() { super.init() }
    @objc(initWithCamera:parent:) public init(camera: TSWPerspectiveCamera, parent: TSWObject3D) {
        self.camera = camera
        self.parent = parent
        super.init()
    }
}

@objc(TSWCSM)
@MainActor
public final class TSWCSM: NSObject {
    let csm: CSM
    @objc(initWithOptions:) public init(options: TSWCSMOptions) {
        var value = CSM.Options(
            camera: options.camera?.camera ?? PerspectiveCamera(),
            parent: options.parent?.object ?? Object3D(),
        )
        value.cascades = options.cascades
        value.maxFar = options.maxFar
        value.mode = options.mode
        value.shadowMapSize = options.shadowMapSize
        value.shadowBias = options.shadowBias
        value.lightDirection = options.lightDirection.value
        value.lightIntensity = options.lightIntensity
        value.lightNear = options.lightNear
        value.lightFar = options.lightFar
        value.lightMargin = options.lightMargin
        csm = CSM(parameters: value)
        super.init()
    }
    @objc public var cascades: Int { csm.cascades }
    @objc public var breaks: [CGFloat] { csm.breaks }
    @objc public var lightCount: Int { csm.lights.count }
    @objc public var fade: Bool {
        get { csm.fade }
        set { csm.fade = newValue }
    }
    @objc public func update() { csm.update() }
    @objc(setupMaterial:) public func setupMaterial(_ material: TSWMaterial) { csm.setupMaterial(material.material) }
    @objc public func remove() { csm.remove() }
    @objc public func dispose() { csm.dispose() }
}
