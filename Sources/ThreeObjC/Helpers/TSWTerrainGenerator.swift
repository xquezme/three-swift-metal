import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWTerrainGenerator)
@MainActor
public final class TSWTerrainGenerator: NSObject {
    let value = TerrainGenerator()
    public override init() { super.init() }
    @objc public var seed: CGFloat {
        get { value.parameters.seed }
        set { value.setSeed(newValue) }
    }
    @objc public var size: CGFloat {
        get { value.parameters.size }
        set { value.setSize(newValue) }
    }
    @objc public var segments: Int {
        get { value.parameters.segments }
        set { value.setSegments(newValue) }
    }
    @objc public var heightScale: CGFloat {
        get { value.parameters.heightScale }
        set { value.setHeightScale(newValue) }
    }
    @objc public var octaves: Int {
        get { value.parameters.octaves }
        set { value.setOctaves(newValue) }
    }
    @objc public var talusPasses: Int {
        get { value.parameters.talusPasses }
        set { value.setTalusPasses(newValue) }
    }
    @objc public var minY: CGFloat { value.minY }
    @objc public var maxY: CGFloat { value.maxY }
    @objc public func build() -> TSWGroup { TSWGroup(group: value.build()) }
    @objc(sampleHeightX:z:) public func sampleHeight(_ x: CGFloat, _ z: CGFloat) -> CGFloat {
        value.sampleHeight(x, z)
    }
    @objc(sampleSlopeX:z:) public func sampleSlope(_ x: CGFloat, _ z: CGFloat) -> CGFloat { value.sampleSlope(x, z) }
    @objc public func dispose() { value.dispose() }
}
