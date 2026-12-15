import CoreGraphics
import Foundation
import ThreeSwift

@MainActor
private func cityParameters(_ values: [String: NSNumber]?) -> [String: Any] {
    guard let values else { return [:] }
    var result: [String: Any] = [:]
    for (key, value) in values { result[key] = CGFloat(value.doubleValue) }
    return result
}

@MainActor
private func cityDefaults(_ values: [String: CGFloat]) -> [String: NSNumber] {
    var result: [String: NSNumber] = [:]
    for (key, value) in values { result[key] = NSNumber(value: value) }
    return result
}

@MainActor
private func cityPlacements(_ placements: [TSWMatrix4]) -> [Matrix4] {
    placements.map(\.value)
}

@objc(TSWCityGeneratorUtils)
@MainActor
public final class TSWCityGeneratorUtils: NSObject {
    @objc(part:partId:)
    public static func part(_ geometry: TSWGeometry, partId: Int) -> TSWBufferGeometry {
        TSWBufferGeometry(bufferGeometry: CityGeneratorUtils.part(geometry.geometry, partId))
    }
}

@objc(TSWBenchGenerator)
@MainActor
public final class TSWBenchGenerator: NSObject {
    private let generator: BenchGenerator

    public override init() {
        generator = BenchGenerator()
        super.init()
    }

    @objc(initWithParameters:)
    public init(parameters: [String: NSNumber]?) {
        generator = BenchGenerator(parameters: cityParameters(parameters))
        super.init()
    }

    @objc public static func defaults() -> [String: NSNumber] { cityDefaults(BenchGenerator.defaults) }

    @objc(buildWithPlacements:)
    public func build(_ placements: [TSWMatrix4]) -> TSWObject3D {
        TSWObject3D(object: generator.build(cityPlacements(placements)))
    }

    @objc public func dispose() { generator.dispose() }
}

@objc(TSWHydrantGenerator)
@MainActor
public final class TSWHydrantGenerator: NSObject {
    private let generator: HydrantGenerator

    public override init() {
        generator = HydrantGenerator()
        super.init()
    }

    @objc(initWithParameters:)
    public init(parameters: [String: NSNumber]?) {
        generator = HydrantGenerator(parameters: cityParameters(parameters))
        super.init()
    }

    @objc public static func defaults() -> [String: NSNumber] { cityDefaults(HydrantGenerator.defaults) }

    @objc(buildWithPlacements:)
    public func build(_ placements: [TSWMatrix4]) -> TSWObject3D {
        TSWObject3D(object: generator.build(cityPlacements(placements)))
    }

    @objc public func dispose() { generator.dispose() }
}

@objc(TSWStreetlightGenerator)
@MainActor
public final class TSWStreetlightGenerator: NSObject {
    private let generator: StreetlightGenerator

    public override init() {
        generator = StreetlightGenerator()
        super.init()
    }

    @objc(initWithParameters:)
    public init(parameters: [String: NSNumber]?) {
        generator = StreetlightGenerator(parameters: cityParameters(parameters))
        super.init()
    }

    @objc public static func defaults() -> [String: NSNumber] { cityDefaults(StreetlightGenerator.defaults) }

    @objc(buildWithPlacements:)
    public func build(_ placements: [TSWMatrix4]) -> TSWObject3D {
        TSWObject3D(object: generator.build(cityPlacements(placements)))
    }

    @objc public func dispose() { generator.dispose() }
}

@objc(TSWTrafficlightGenerator)
@MainActor
public final class TSWTrafficlightGenerator: NSObject {
    private let generator: TrafficlightGenerator

    public override init() {
        generator = TrafficlightGenerator()
        super.init()
    }

    @objc(initWithParameters:)
    public init(parameters: [String: NSNumber]?) {
        generator = TrafficlightGenerator(parameters: cityParameters(parameters))
        super.init()
    }

    @objc public static func defaults() -> [String: NSNumber] { cityDefaults(TrafficlightGenerator.defaults) }

    @objc(buildWithPlacements:)
    public func build(_ placements: [TSWMatrix4]) -> TSWObject3D {
        TSWObject3D(object: generator.build(cityPlacements(placements)))
    }

    @objc public func dispose() { generator.dispose() }
}

@objc(TSWTrashcanGenerator)
@MainActor
public final class TSWTrashcanGenerator: NSObject {
    private let generator: TrashcanGenerator

    public override init() {
        generator = TrashcanGenerator()
        super.init()
    }

    @objc(initWithParameters:)
    public init(parameters: [String: NSNumber]?) {
        generator = TrashcanGenerator(parameters: cityParameters(parameters))
        super.init()
    }

    @objc public static func defaults() -> [String: NSNumber] { cityDefaults(TrashcanGenerator.defaults) }

    @objc(buildWithPlacements:)
    public func build(_ placements: [TSWMatrix4]) -> TSWObject3D {
        TSWObject3D(object: generator.build(cityPlacements(placements)))
    }

    @objc public func dispose() { generator.dispose() }
}
