import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWForestGeneratorOptions)
@MainActor
public final class TSWForestGeneratorOptions: NSObject {
    var value = ForestGenerator.Options()
    public override init() { super.init() }
    @objc public var seed: CGFloat {
        get { value.seed }
        set { value.seed = newValue }
    }
    @objc public var count: Int {
        get { value.count }
        set { value.count = newValue }
    }
    @objc public var detail: Int {
        get { value.detail }
        set { value.detail = newValue }
    }
    @objc public var radius: CGFloat {
        get { value.radius }
        set { value.radius = newValue }
    }
    @objc public var height: CGFloat {
        get { value.height }
        set { value.height = newValue }
    }
    @objc public var altitudeMin: CGFloat {
        get { value.altitudeMin }
        set { value.altitudeMin = newValue }
    }
    @objc public var altitudeMax: CGFloat {
        get { value.altitudeMax }
        set { value.altitudeMax = newValue }
    }
    @objc public var minSlope: CGFloat {
        get { value.minSlope }
        set { value.minSlope = newValue }
    }
    @objc public var from: CGFloat {
        get { value.from }
        set { value.from = newValue }
    }
    @objc public var to: CGFloat {
        get { value.to }
        set { value.to = newValue }
    }
}

@objc(TSWForestGenerator)
@MainActor
public final class TSWForestGenerator: NSObject {
    let value: ForestGenerator
    public override init() {
        value = ForestGenerator()
        super.init()
    }
    @objc(initWithOptions:) public init(options: TSWForestGeneratorOptions) {
        value = ForestGenerator(parameters: options.value)
        super.init()
    }
    @objc(buildWithTerrain:) public func build(terrain: TSWTerrainGenerator) -> TSWGroup {
        TSWGroup(group: value.build(terrain: terrain.value))
    }
    @objc(setCameraPosition:) public func setCameraPosition(_ position: TSWVector3) {
        value.setCameraPosition(position.value)
    }
    @objc public func dispose() { value.dispose() }
}
