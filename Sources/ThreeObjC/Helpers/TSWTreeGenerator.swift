import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWTreeGenerator)
@MainActor
public final class TSWTreeGenerator: NSObject {
    let value: TreeGenerator
    public override init() {
        value = TreeGenerator()
        super.init()
    }
    @objc(initWithMaterial:) public init(material: TSWMaterial) {
        value = TreeGenerator(material: material.material)
        super.init()
    }
    @objc public var seed: CGFloat {
        get { value.parameters.seed }
        set { value.setSeed(newValue) }
    }
    @objc public var levels: Int {
        get { value.parameters.levels }
        set { value.setLevels(newValue) }
    }
    @objc public var trunkLength: CGFloat {
        get { value.parameters.trunkLength }
        set { value.setTrunkLength(newValue) }
    }
    @objc public var trunkRadius: CGFloat {
        get { value.parameters.trunkRadius }
        set { value.setTrunkRadius(newValue) }
    }
    @objc public var radialSegments: Int {
        get { value.parameters.radialSegments }
        set { value.setRadialSegments(newValue) }
    }
    @objc public var minLength: CGFloat {
        get { value.parameters.minLength }
        set { value.setMinLength(newValue) }
    }
    @objc public func build() -> TSWMesh { TSWMesh(mesh: value.build()) }
}
