import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWLightProbeGridWebGL)
@MainActor
public final class TSWLightProbeGridWebGL: TSWObject3D {
    private var grid: LightProbeGridWebGL { object as! LightProbeGridWebGL }
    public override init() { super.init(object: LightProbeGridWebGL()) }
    @objc(initWithWidth:height:depth:widthProbes:heightProbes:depthProbes:)
    public init(width: CGFloat, height: CGFloat, depth: CGFloat, widthProbes: Int, heightProbes: Int, depthProbes: Int)
    {
        super.init(
            object: LightProbeGridWebGL(
                width: width,
                height: height,
                depth: depth,
                widthProbes: widthProbes,
                heightProbes: heightProbes,
                depthProbes: depthProbes,
            )
        )
    }
    @objc public var isLightProbeGrid: Bool { grid.isLightProbeGrid }
    @objc public var width: CGFloat { grid.width }
    @objc public var height: CGFloat { grid.height }
    @objc public var depth: CGFloat { grid.depth }
    @objc public var priority: Int {
        get { grid.priority }
        set { grid.priority = newValue }
    }
    @objc public var resolutionX: CGFloat { grid.resolution.x }
    @objc public var resolutionY: CGFloat { grid.resolution.y }
    @objc public var resolutionZ: CGFloat { grid.resolution.z }
    @objc(getProbePositionWithIx:iy:iz:) public func getProbePosition(_ ix: Int, _ iy: Int, _ iz: Int) -> TSWVector3 {
        TSWVector3(value: grid.getProbePosition(ix, iy, iz))
    }
    @objc public func updateBoundingBox() { grid.updateBoundingBox() }
    @objc public func bake(renderer: TSWRenderer, scene: TSWScene, options: [String: Any] = [:]) throws {
        try grid.bake(renderer: renderer.renderer, scene: scene.scene, options: options)
    }
    @objc public func dispose() { grid.dispose() }
}
