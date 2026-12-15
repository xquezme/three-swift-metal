import Foundation
import ThreeCore
import ThreeObjects

/// A lightweight native node produced by lighting strategies.
@MainActor
public final class LightingNode {
    public let kind: String
    public var lights: [Object3D]
    public init(kind: String, lights: [Object3D] = []) {
        self.kind = kind
        self.lights = lights
    }
    @discardableResult public func setLights(_ lights: [Object3D]) -> LightingNode {
        self.lights = lights
        return self
    }
}

/// Base class for scene lighting strategies.
@MainActor
open class Lighting {
    public init() {}
    open func createNode(_ lights: [Object3D] = []) -> LightingNode { LightingNode(kind: "Lighting", lights: lights) }
    open func getNode(_ scene: Object3D) -> LightingNode? { nil }
    open func beginRender(_ scene: Object3D) {}
    open func finishRender(_ scene: Object3D) {}
    open func dispose() {}
}

/// Dynamic per-scene lighting strategy with configurable light limits.
///
/// ```js
/// const lighting = new DynamicLighting( { maxPointLights: 8 } );
/// ```
///
/// ```swift
/// let lighting = DynamicLighting()
/// ```
@MainActor
public final class DynamicLighting: Lighting {
    public struct Options: Sendable {
        public var maxDirectionalLights = 8
        public var maxPointLights = 16
        public var maxSpotLights = 16
        public var maxHemisphereLights = 4
        public init() {}
    }

    public var options: Options
    public var nodes: [ObjectIdentifier: LightingNode] = [:]

    public init(options: Options = Options()) {
        self.options = options
        super.init()
    }

    public override func createNode(_ lights: [Object3D] = []) -> LightingNode {
        LightingNode(kind: "DynamicLightsNode", lights: lights)
    }

    public override func getNode(_ scene: Object3D) -> LightingNode? {
        let key = ObjectIdentifier(scene)
        if let node = nodes[key] { return node }
        let node = createNode()
        nodes[key] = node
        return node
    }
}

/// Tiled/clustered lighting strategy.
///
/// ```js
/// const lighting = new ClusteredLighting( 1024, 32, 24, 64 );
/// ```
///
/// ```swift
/// let lighting = ClusteredLighting()
/// ```
@MainActor
public final class ClusteredLighting: Lighting {
    public var maxLights: Int
    public var tileSize: Int
    public var zSlices: Int
    public var maxLightsPerCluster: Int
    private var nestedNodes: [ObjectIdentifier: LightingNode] = [:]
    private var activeRenders: [ObjectIdentifier: Int] = [:]

    public init(maxLights: Int = 1024, tileSize: Int = 32, zSlices: Int = 24, maxLightsPerCluster: Int = 64) {
        self.maxLights = maxLights
        self.tileSize = tileSize
        self.zSlices = zSlices
        self.maxLightsPerCluster = maxLightsPerCluster
        super.init()
    }

    public override func createNode(_ lights: [Object3D] = []) -> LightingNode {
        LightingNode(kind: "ClusteredLightsNode", lights: lights)
    }

    public override func getNode(_ scene: Object3D) -> LightingNode? {
        let key = ObjectIdentifier(scene)
        let depth = (activeRenders[key] ?? 0) - 1
        if depth <= 0 { return nil }
        if let node = nestedNodes[key] { return node }
        let node = createNode()
        nestedNodes[key] = node
        return node
    }

    public override func beginRender(_ scene: Object3D) {
        let key = ObjectIdentifier(scene)
        activeRenders[key] = (activeRenders[key] ?? 0) + 1
        _ = getNode(scene)
    }

    public override func finishRender(_ scene: Object3D) {
        let key = ObjectIdentifier(scene)
        if let count = activeRenders[key] {
            activeRenders[key] = count - 1
        }
    }

    public override func dispose() {
        nestedNodes.removeAll()
        activeRenders.removeAll()
    }
}
