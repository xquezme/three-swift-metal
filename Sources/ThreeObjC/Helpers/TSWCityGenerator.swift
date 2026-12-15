import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWCityGeneratorOptions)
@MainActor
public final class TSWCityGeneratorOptions: NSObject {
    var value = CityGenerator.Options()
    public override init() { super.init() }
    @objc public var seed: CGFloat {
        get { value.seed }
        set { value.seed = newValue }
    }
    @objc public var street: CGFloat {
        get { value.street }
        set { value.street = newValue }
    }
    @objc public var lot: CGFloat {
        get { value.lot }
        set { value.lot = newValue }
    }
    @objc public var lotsX: Int {
        get { value.lotsX }
        set { value.lotsX = newValue }
    }
    @objc public var lotsZ: Int {
        get { value.lotsZ }
        set { value.lotsZ = newValue }
    }
    @objc public var blocksX: Int {
        get { value.blocksX }
        set { value.blocksX = newValue }
    }
    @objc public var blocksZ: Int {
        get { value.blocksZ }
        set { value.blocksZ = newValue }
    }
    @objc public var curbHeight: CGFloat {
        get { value.curbHeight }
        set { value.curbHeight = newValue }
    }
    @objc public var sidewalkWidth: CGFloat {
        get { value.sidewalkWidth }
        set { value.sidewalkWidth = newValue }
    }
}

@objc(TSWCityGenerator)
@MainActor
public final class TSWCityGenerator: NSObject {
    let value: CityGenerator
    public override init() {
        value = CityGenerator()
        super.init()
    }
    @objc(initWithOptions:) public init(options: TSWCityGeneratorOptions) {
        value = CityGenerator(parameters: options.value)
        super.init()
    }
    @objc public var towerCount: Int { value.towers.count }
    @objc public var blockWidth: CGFloat { value.layout.blockW }
    @objc public var blockDepth: CGFloat { value.layout.blockD }
    @objc public var cityWidth: CGFloat { value.layout.cityW }
    @objc public var cityDepth: CGFloat { value.layout.cityD }
    @objc public func build() -> TSWGroup { TSWGroup(group: value.build()) }
    @objc public func buildProxy() -> TSWObject3D { TSWObject3D(object: value.buildProxy()) }
    @objc public func dispose() { value.dispose() }
}
