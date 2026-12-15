import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWSunLightNode)
@MainActor
public final class TSWSunLightNode: NSObject {
    let value: SunLightNode
    @objc(initWithLight:) public init(light: TSWObject3D) {
        let sunLight = light.object as! SunLight
        value = SunLightNode(light: sunLight)
        super.init()
    }
    @objc public var colorR: CGFloat { value.colorNode.r }
    @objc public var colorG: CGFloat { value.colorNode.g }
    @objc public var colorB: CGFloat { value.colorNode.b }
    @objc public func setupShadowNode() -> TSWSunShadowNode { TSWSunShadowNode(value: value.setupShadowNode()) }
    @objc public func setupDirectDirection() -> TSWVector3 { TSWVector3(value: value.setupDirect().lightDirection) }
}

@objc(TSWSunShadowNode)
@MainActor
public final class TSWSunShadowNode: NSObject {
    let value: SunShadowNode
    init(value: SunShadowNode) {
        self.value = value
        super.init()
    }
    @objc public var cascadeCount: Int { value.cascadeCount }
    @objc public var maxFar: CGFloat { value.maxFar }
    @objc public func setup(_ scene: TSWScene) { value.setup(scene.scene) }
    @objc public func vsmPass() { value.vsmPass() }
}

@objc(TSWSunShadowFunction)
@MainActor
public final class TSWSunShadowFunction: NSObject {
    @objc(sunShadowWithLight:) public static func sunShadow(light: TSWObject3D) -> TSWSunShadowNode {
        TSWSunShadowNode(value: ThreeHelpers.sunShadow(light: light.object as! SunLight))
    }
}
