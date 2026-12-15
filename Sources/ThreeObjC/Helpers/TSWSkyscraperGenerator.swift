import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWSkyscraperGeneratorOptions)
@MainActor
public final class TSWSkyscraperGeneratorOptions: NSObject {
    var value = SkyscraperGenerator.Options()
    public override init() { super.init() }
    @objc public var seed: CGFloat {
        get { value.seed }
        set { value.seed = newValue }
    }
    @objc public var totalHeight: CGFloat {
        get { value.totalHeight }
        set { value.totalHeight = newValue }
    }
    @objc public var floorHeight: CGFloat {
        get { value.floorHeight }
        set { value.floorHeight = newValue }
    }
    @objc public var bayWidth: CGFloat {
        get { value.bayWidth }
        set { value.bayWidth = newValue }
    }
    @objc public var width: CGFloat {
        get { value.width }
        set { value.width = newValue }
    }
    @objc public var depth: CGFloat {
        get { value.depth }
        set { value.depth = newValue }
    }
}

@objc(TSWSkyscraperGenerator)
@MainActor
public final class TSWSkyscraperGenerator: NSObject {
    let value: SkyscraperGenerator
    public override init() {
        value = SkyscraperGenerator()
        super.init()
    }
    @objc(initWithOptions:material:) public init(options: TSWSkyscraperGeneratorOptions, material: TSWMaterial?) {
        value = SkyscraperGenerator(parameters: options.value, material: material?.material)
        super.init()
    }
    @objc public func build() -> TSWMesh { TSWMesh(mesh: value.build()) }
    @objc public func rebuild() -> TSWMesh { TSWMesh(mesh: value.rebuild()) }
    @objc public func dispose() { value.dispose() }
    @objc(pickBuildingColorWithSeed:) public static func pickBuildingColor(_ seed: CGFloat) -> Int {
        ThreeHelpers.pickBuildingColor(seed)
    }
    @objc public static var buildingPalette: [NSNumber] { ThreeHelpers.buildingPalette.map { NSNumber(value: $0) } }
}
