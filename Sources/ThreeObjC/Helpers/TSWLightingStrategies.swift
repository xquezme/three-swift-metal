import Foundation
import ThreeSwift

@objc(TSWLighting)
@MainActor
public class TSWLighting: NSObject {
    let value: Lighting
    public override init() {
        value = Lighting()
        super.init()
    }
    init(value: Lighting) {
        self.value = value
        super.init()
    }
    @objc(createNodeWithLights:) public func createNode(_ lights: [TSWObject3D]) -> TSWLightingNode {
        TSWLightingNode(value: value.createNode(lights.map(\.object)))
    }
    @objc public func beginRender(_ scene: TSWObject3D) { value.beginRender(scene.object) }
    @objc public func finishRender(_ scene: TSWObject3D) { value.finishRender(scene.object) }
    @objc public func dispose() { value.dispose() }
}

@objc(TSWLightingNode)
@MainActor
public final class TSWLightingNode: NSObject {
    let value: LightingNode
    init(value: LightingNode) {
        self.value = value
        super.init()
    }
    @objc public var kind: String { value.kind }
    @objc public var lightCount: Int { value.lights.count }
    @objc(setLights:) public func setLights(_ lights: [TSWObject3D]) -> TSWLightingNode {
        value.setLights(lights.map(\.object))
        return self
    }
}

@objc(TSWDynamicLighting)
@MainActor
public final class TSWDynamicLighting: TSWLighting {
    private var dynamic: DynamicLighting { value as! DynamicLighting }
    public override init() { super.init(value: DynamicLighting()) }
    @objc public var maxDirectionalLights: Int {
        get { dynamic.options.maxDirectionalLights }
        set { dynamic.options.maxDirectionalLights = newValue }
    }
    @objc public var maxPointLights: Int {
        get { dynamic.options.maxPointLights }
        set { dynamic.options.maxPointLights = newValue }
    }
    @objc public var maxSpotLights: Int {
        get { dynamic.options.maxSpotLights }
        set { dynamic.options.maxSpotLights = newValue }
    }
    @objc public var maxHemisphereLights: Int {
        get { dynamic.options.maxHemisphereLights }
        set { dynamic.options.maxHemisphereLights = newValue }
    }
}

@objc(TSWClusteredLighting)
@MainActor
public final class TSWClusteredLighting: TSWLighting {
    private var clustered: ClusteredLighting { value as! ClusteredLighting }
    @objc public override init() { super.init(value: ClusteredLighting()) }
    @objc(initWithMaxLights:tileSize:zSlices:maxLightsPerCluster:) public init(
        maxLights: Int,
        tileSize: Int,
        zSlices: Int,
        maxLightsPerCluster: Int,
    ) {
        super.init(
            value: ClusteredLighting(
                maxLights: maxLights,
                tileSize: tileSize,
                zSlices: zSlices,
                maxLightsPerCluster: maxLightsPerCluster,
            )
        )
    }
    @objc public var maxLights: Int { clustered.maxLights }
    @objc public var tileSize: Int { clustered.tileSize }
    @objc public var zSlices: Int { clustered.zSlices }
    @objc public var maxLightsPerCluster: Int { clustered.maxLightsPerCluster }
}
