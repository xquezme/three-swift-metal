import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWVolumeRenderShader1)
@MainActor
public final class TSWVolumeRenderShader1: NSObject {
    let value = VolumeRenderShader1()
    public override init() { super.init() }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
}

@objc(TSWSidewalkGenerator)
@MainActor
public final class TSWSidewalkGenerator: NSObject {
    private let generator: SidewalkGenerator

    public override init() {
        generator = SidewalkGenerator()
        super.init()
    }

    @objc(initWithParameters:)
    public init(parameters: [String: NSNumber]?) {
        var converted: [String: Any] = [:]
        for (key, value) in parameters ?? [:] { converted[key] = CGFloat(value.doubleValue) }
        generator = SidewalkGenerator(parameters: converted)
        super.init()
    }

    @objc(buildWithPlacements:)
    public func build(_ placements: [TSWMatrix4]) -> TSWObject3D {
        TSWObject3D(object: generator.build(placements.map(\.value)))
    }

    @objc public func dispose() { generator.dispose() }
}

@objc(TSWStreetTreeGenerator)
@MainActor
public final class TSWStreetTreeGenerator: NSObject {
    private let generator: StreetTreeGenerator

    public override init() {
        generator = StreetTreeGenerator()
        super.init()
    }

    @objc(initWithParameters:)
    public init(parameters: [String: NSNumber]?) {
        var converted: [String: Any] = [:]
        for (key, value) in parameters ?? [:] { converted[key] = CGFloat(value.doubleValue) }
        generator = StreetTreeGenerator(parameters: converted)
        super.init()
    }

    @objc(buildWithPlacements:)
    public func build(_ placements: [TSWMatrix4]) -> TSWObject3D {
        TSWObject3D(object: generator.build(placements.map(\.value)))
    }

    @objc public func dispose() { generator.dispose() }
}

@objc(TSWSMAAEdgesShader)
@MainActor
public final class TSWSMAAEdgesShader: NSObject {
    let value = SMAAEdgesShader()
    public override init() { super.init() }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
}

@objc(TSWSMAAWeightsShader)
@MainActor
public final class TSWSMAAWeightsShader: NSObject {
    let value = SMAAWeightsShader()
    public override init() { super.init() }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
}

@objc(TSWSMAABlendShader)
@MainActor
public final class TSWSMAABlendShader: NSObject {
    let value = SMAABlendShader()
    public override init() { super.init() }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
}
