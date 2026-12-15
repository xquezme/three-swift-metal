import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath
import ThreeNodes
import ThreeObjects

private func dynamicLightsCosine(_ angle: CGFloat) -> CGFloat {
    cos(angle)
}

/// Three.js distance attenuation with optional cutoff.
@MainActor
let dynamicLightDistanceAttenuation = FunctionNode.native(
    "getDistanceAttenuation",
    inputs: [
        ("lightDistance", "float"),
        ("cutoffDistance", "float"),
        ("decayExponent", "float"),
    ],
    returnType: "float",
    code: """
        float {name}(float lightDistance, float cutoffDistance, float decayExponent) {
            float falloff = 1.0 / max(pow(lightDistance, max(decayExponent, 0.0001)), 0.01);
            if (cutoffDistance > 0.0) {
                float ratio = lightDistance / cutoffDistance;
                float ratio4 = ratio * ratio * ratio * ratio;
                float window = saturate(1.0 - ratio4);
                falloff *= window * window;
            }
            return falloff;
        }
        """,
)

/// Batches analytic scene lights into a single node graph.
///
/// The node sums ambient, hemisphere and directional irradiance, then adds point and
/// spot lighting. Unsupported lights, shadow casters and projected spot lights remain
/// available through ``builtinLights``.
///
/// ```js
/// const lights = dynamicLights( { maxPointLights: 8 } );
/// material.colorNode = lights;
/// ```
///
/// ```swift
/// let lights = DynamicLightsNode(options: .init(maxPointLights: 8))
/// lights.setLights([directionalLight, pointLight])
/// material.colorNode = albedo.mul(lights)
/// ```
@MainActor
public final class DynamicLightsNode: Node {
    /// The Three.js node type name.
    public static let type = "DynamicLightsNode"

    /// The coordinate space used for light positions and directions.
    public enum Space: String, Sendable, CaseIterable {
        /// World space.
        case world
        /// Camera view space.
        case view
    }

    /// Limits for batched light slots.
    @ThreeMemberwiseInit
    public struct Options: Sendable {
        /// Maximum batched directional lights.
        @ThreeInit(default: 8)
        public var maxDirectionalLights: Int
        /// Maximum batched point lights.
        @ThreeInit(default: 16)
        public var maxPointLights: Int
        /// Maximum batched spot lights.
        @ThreeInit(default: 16)
        public var maxSpotLights: Int
        /// Maximum batched hemisphere lights.
        @ThreeInit(default: 4)
        public var maxHemisphereLights: Int
    }

    private enum BatchKind {
        case ambient
        case directional
        case point
        case spot
        case hemisphere
    }

    private struct HemisphereSlot {
        let skyColor: UniformNode
        let groundColor: UniformNode
        let direction: UniformNode
    }

    private struct DirectionalSlot {
        let color: UniformNode
        let direction: UniformNode
    }

    private struct PointSlot {
        let colorAndDecay: UniformNode
        let positionAndCutoff: UniformNode
    }

    private struct SpotSlot {
        let colorAndDecay: UniformNode
        let positionAndCutoff: UniformNode
        let direction: UniformNode
        let cone: UniformNode
    }

    /// Maximum batched directional lights.
    public var maxDirectionalLights: Int
    /// Maximum batched point lights.
    public var maxPointLights: Int
    /// Maximum batched spot lights.
    public var maxSpotLights: Int
    /// Maximum batched hemisphere lights.
    public var maxHemisphereLights: Int

    /// The coordinate space for light data.
    public let space: Space
    /// The surface position node.
    public var surfacePosition: Node
    /// The surface normal node.
    public var surfaceNormal: Node
    /// The camera used to update view-space lighting.
    public var camera: Camera?
    /// The configured lights.
    public private(set) var lights: [Light] = []
    /// Lights that stay on the default per-light path.
    public private(set) var builtinLights: [Light] = []

    /// Whether at least one light is configured.
    public var hasLights: Bool { !lights.isEmpty }

    private var ambientColor: UniformNode
    private var hemisphereCount: UniformNode
    private var directionalCount: UniformNode
    private var pointCount: UniformNode
    private var spotCount: UniformNode
    private var hemisphereSlots: [HemisphereSlot] = []
    private var directionalSlots: [DirectionalSlot] = []
    private var pointSlots: [PointSlot] = []
    private var spotSlots: [SpotSlot] = []
    private var builtDirectional = -1
    private var builtPoint = -1
    private var builtSpot = -1
    private var builtHemisphere = -1

    /// Creates a dynamic lights node.
    ///
    /// - Parameters:
    ///   - options: The per-type light limits.
    ///   - surfacePosition: The shaded surface position. Defaults to world or view position.
    ///   - surfaceNormal: The shaded surface normal. Defaults to world or view normal.
    ///   - space: The coordinate space used by the light data.
    public init(
        options: Options = Options(),
        surfacePosition: Node? = nil,
        surfaceNormal: Node? = nil,
        space: Space = .world,
    ) {
        maxDirectionalLights = Swift.max(0, options.maxDirectionalLights)
        maxPointLights = Swift.max(0, options.maxPointLights)
        maxSpotLights = Swift.max(0, options.maxSpotLights)
        maxHemisphereLights = Swift.max(0, options.maxHemisphereLights)
        self.space = space
        self.surfacePosition = surfacePosition ?? (space == .view ? positionView() : positionWorld())
        self.surfaceNormal = surfaceNormal ?? (space == .view ? normalView() : normalWorld())
        let group = renderGroup()
        ambientColor = UniformNode(Vector4(0, 0, 0, 0), nodeType: "vec4", group: group)
            .setName("dynamicAmbientColor")
        hemisphereCount = UniformNode(0, nodeType: "int", group: group)
            .setName("dynamicHemisphereCount")
        directionalCount = UniformNode(0, nodeType: "int", group: group)
            .setName("dynamicDirectionalCount")
        pointCount = UniformNode(0, nodeType: "int", group: group)
            .setName("dynamicPointCount")
        spotCount = UniformNode(0, nodeType: "int", group: group)
            .setName("dynamicSpotCount")
        super.init("vec3")
        rebuildSlotsIfNeeded()
        updateType = .render
    }

    private func makeUniform(_ value: Any, _ type: String, _ name: String) -> UniformNode {
        UniformNode(value, nodeType: type, group: renderGroup()).setName(name)
    }

    private func rebuildSlotsIfNeeded() {
        guard
            builtDirectional != maxDirectionalLights
                || builtPoint != maxPointLights
                || builtSpot != maxSpotLights
                || builtHemisphere != maxHemisphereLights
                || hemisphereSlots.isEmpty && maxHemisphereLights > 0
                || directionalSlots.isEmpty && maxDirectionalLights > 0
                || pointSlots.isEmpty && maxPointLights > 0
                || spotSlots.isEmpty && maxSpotLights > 0
        else { return }

        hemisphereSlots = (0..<maxHemisphereLights).map { index in
            HemisphereSlot(
                skyColor: makeUniform(Vector4(0, 0, 0, 0), "vec4", "dynamicHemisphereSky\(index)"),
                groundColor: makeUniform(Vector4(0, 0, 0, 0), "vec4", "dynamicHemisphereGround\(index)"),
                direction: makeUniform(Vector4(0, 1, 0, 0), "vec4", "dynamicHemisphereDirection\(index)"),
            )
        }
        directionalSlots = (0..<maxDirectionalLights).map { index in
            DirectionalSlot(
                color: makeUniform(Vector4(0, 0, 0, 0), "vec4", "dynamicDirectionalColor\(index)"),
                direction: makeUniform(Vector4(0, 1, 0, 0), "vec4", "dynamicDirectionalDirection\(index)"),
            )
        }
        pointSlots = (0..<maxPointLights).map { index in
            PointSlot(
                colorAndDecay: makeUniform(Vector4(0, 0, 0, 0), "vec4", "dynamicPointColorDecay\(index)"),
                positionAndCutoff: makeUniform(Vector4(0, 0, 0, 0), "vec4", "dynamicPointPositionCutoff\(index)"),
            )
        }
        spotSlots = (0..<maxSpotLights).map { index in
            SpotSlot(
                colorAndDecay: makeUniform(Vector4(0, 0, 0, 0), "vec4", "dynamicSpotColorDecay\(index)"),
                positionAndCutoff: makeUniform(Vector4(0, 0, 0, 0), "vec4", "dynamicSpotPositionCutoff\(index)"),
                direction: makeUniform(Vector4(0, 0, 1, 0), "vec4", "dynamicSpotDirection\(index)"),
                cone: makeUniform(Vector4(0, 0, 0, 0), "vec4", "dynamicSpotCone\(index)"),
            )
        }
        builtDirectional = maxDirectionalLights
        builtPoint = maxPointLights
        builtSpot = maxSpotLights
        builtHemisphere = maxHemisphereLights
    }

    private func batchKind(for light: Light) -> BatchKind? {
        if light.castShadow { return nil }
        if let spot = light as? SpotLight, spot.map != nil { return nil }
        switch String(describing: Swift.type(of: light)) {
        case "AmbientLight": return .ambient
        case "DirectionalLight": return .directional
        case "PointLight": return .point
        case "SpotLight": return .spot
        case "HemisphereLight": return .hemisphere
        default: return nil
        }
    }

    private func targetObject(for light: Light) -> Object3D? {
        if let directional = light as? DirectionalLight { return directional.target }
        if let spot = light as? SpotLight { return spot.target }
        return nil
    }

    private func transformPosition(_ value: Vector3, _ viewMatrix: Matrix4?) -> Vector3 {
        var result = value.clone()
        if let viewMatrix {
            result.applyMatrix4(viewMatrix)
        }
        return result
    }

    private func transformDirection(_ value: Vector3, _ viewMatrix: Matrix4?) -> Vector3 {
        var result = value.clone()
        if let viewMatrix {
            result.transformDirection(viewMatrix)
        }
        return result
    }

    private func lightDirection(light: Light, position: Vector3) -> Vector3 {
        let target = targetObject(for: light)?.getWorldPosition() ?? Vector3()
        var direction = position.clone()
        direction.sub(target)
        if direction.length() < 0.000001 {
            direction.set(0, 0, 1)
        }
        return direction.normalize()
    }

    /// Configures the batch with scene lights.
    ///
    /// ```js
    /// lightsNode.setLights( [ directionalLight, pointLight ] );
    /// ```
    ///
    /// ```swift
    /// lightsNode.setLights([directionalLight, pointLight])
    /// ```
    @discardableResult
    public func setLights(_ lights: [Light]) -> Self {
        self.lights = lights
        builtinLights = lights.filter { batchKind(for: $0) == nil }
        update()
        return self
    }

    /// Returns the lights that stay on the default per-light path.
    ///
    /// ```js
    /// const builtin = lightsNode.getBuiltinLights();
    /// ```
    ///
    /// ```swift
    /// let builtin = lightsNode.getBuiltinLights()
    /// ```
    public func getBuiltinLights() -> [Light] {
        builtinLights
    }

    /// Updates uniform data from the configured lights.
    ///
    /// ```js
    /// lightsNode.updateBefore( frame );
    /// ```
    ///
    /// ```swift
    /// lightsNode.update(camera: camera)
    /// ```
    public func update(camera: Camera? = nil) {
        rebuildSlotsIfNeeded()
        if let camera {
            self.camera = camera
        }
        let resolvedCamera = camera ?? self.camera
        if space == .view, let resolvedCamera {
            resolvedCamera.updateWorldMatrix(true, false)
        }
        let viewMatrix: Matrix4?
        if space == .view, let resolvedCamera {
            viewMatrix = resolvedCamera.matrixWorldInverse
        } else {
            viewMatrix = nil
        }

        var ambient = Vector4(0, 0, 0, 1)
        var hemisphereIndex = 0
        var directionalIndex = 0
        var pointIndex = 0
        var spotIndex = 0

        for slot in hemisphereSlots {
            slot.skyColor.setValue(Vector4(0, 0, 0, 0))
            slot.groundColor.setValue(Vector4(0, 0, 0, 0))
            slot.direction.setValue(Vector4(0, 1, 0, 0))
        }
        for slot in directionalSlots {
            slot.color.setValue(Vector4(0, 0, 0, 0))
            slot.direction.setValue(Vector4(0, 1, 0, 0))
        }
        for slot in pointSlots {
            slot.colorAndDecay.setValue(Vector4(0, 0, 0, 0))
            slot.positionAndCutoff.setValue(Vector4(0, 0, 0, 0))
        }
        for slot in spotSlots {
            slot.colorAndDecay.setValue(Vector4(0, 0, 0, 0))
            slot.positionAndCutoff.setValue(Vector4(0, 0, 0, 0))
            slot.direction.setValue(Vector4(0, 0, 1, 0))
            slot.cone.setValue(Vector4(0, 0, 0, 0))
        }

        for light in lights {
            guard let kind = batchKind(for: light) else { continue }
            let color = light.color
            let intensity = light.intensity
            switch kind {
            case .ambient:
                ambient.x += color.r * intensity
                ambient.y += color.g * intensity
                ambient.z += color.b * intensity
            case .hemisphere:
                guard hemisphereIndex < hemisphereSlots.count else { continue }
                let position = light.getWorldPosition()
                var direction = transformDirection(position, viewMatrix)
                if direction.lengthSq() > 0 {
                    direction.normalize()
                } else {
                    direction.set(0, 1, 0)
                }
                let slot = hemisphereSlots[hemisphereIndex]
                slot.skyColor.setValue(Vector4(color.r * intensity, color.g * intensity, color.b * intensity, 1))
                let ground = (light as? HemisphereLight)?.groundColor ?? Color(0xffffff)
                slot.groundColor.setValue(
                    Vector4(
                        ground.r * intensity,
                        ground.g * intensity,
                        ground.b * intensity,
                        1,
                    )
                )
                slot.direction.setValue(Vector4(direction.x, direction.y, direction.z, 0))
                hemisphereIndex += 1
            case .directional:
                guard directionalIndex < directionalSlots.count else { continue }
                let position = light.getWorldPosition()
                let direction = transformDirection(lightDirection(light: light, position: position), viewMatrix)
                let slot = directionalSlots[directionalIndex]
                slot.color.setValue(Vector4(color.r * intensity, color.g * intensity, color.b * intensity, 1))
                slot.direction.setValue(Vector4(direction.x, direction.y, direction.z, 0))
                directionalIndex += 1
            case .point:
                guard pointIndex < pointSlots.count else { continue }
                let point = light as? PointLight
                let position = transformPosition(light.getWorldPosition(), viewMatrix)
                let slot = pointSlots[pointIndex]
                slot.colorAndDecay.setValue(
                    Vector4(
                        color.r * intensity,
                        color.g * intensity,
                        color.b * intensity,
                        point?.decay ?? 2,
                    )
                )
                slot.positionAndCutoff.setValue(
                    Vector4(
                        position.x,
                        position.y,
                        position.z,
                        point?.distance ?? 0,
                    )
                )
                pointIndex += 1
            case .spot:
                guard spotIndex < spotSlots.count else { continue }
                let spot = light as? SpotLight
                let position = light.getWorldPosition()
                let direction = transformDirection(lightDirection(light: light, position: position), viewMatrix)
                let transformedPosition = transformPosition(position, viewMatrix)
                let angle = spot?.angle ?? CGFloat.pi / 3
                let penumbra = spot?.penumbra ?? 0
                let coneCos = dynamicLightsCosine(angle)
                var penumbraCos = dynamicLightsCosine(angle * (1 - penumbra))
                if penumbraCos <= coneCos {
                    penumbraCos = Swift.min(CGFloat(1), coneCos + 0.0001)
                }
                let slot = spotSlots[spotIndex]
                slot.colorAndDecay.setValue(
                    Vector4(
                        color.r * intensity,
                        color.g * intensity,
                        color.b * intensity,
                        spot?.decay ?? 2,
                    )
                )
                slot.positionAndCutoff.setValue(
                    Vector4(
                        transformedPosition.x,
                        transformedPosition.y,
                        transformedPosition.z,
                        spot?.distance ?? 0,
                    )
                )
                slot.direction.setValue(Vector4(direction.x, direction.y, direction.z, 0))
                slot.cone.setValue(Vector4(coneCos, penumbraCos, 0, 0))
                spotIndex += 1
            }
        }

        ambientColor.setValue(ambient)
        hemisphereCount.setValue(hemisphereIndex)
        directionalCount.setValue(directionalIndex)
        pointCount.setValue(pointIndex)
        spotCount.setValue(spotIndex)
    }

    override public func update(_ frame: NodeFrame) {
        update()
    }

    override public func childNodes() -> [Node] {
        [surfacePosition, surfaceNormal]
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "vec3" }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        rebuildSlotsIfNeeded()
        update()
        let normal = surfaceNormal
        let position = surfacePosition
        let lighting = vec3(CGFloat(0), CGFloat(0), CGFloat(0)).toVar("dynamicLighting")
        _ = builder.build(lighting, "vec3")

        let ambientAdd = lighting.assign(lighting.add(ambientColor.rgb))
        _ = builder.build(ambientAdd, "void")

        for (index, slot) in hemisphereSlots.enumerated() {
            let active = ifNode(
                condition: hemisphereCount.greaterThan(int(index)),
                body: { bodyBuilder in
                    let weight = normal.dot(slot.direction.xyz).mul(0.5).add(0.5)
                    let irradiance = slot.groundColor.xyz.mix(slot.skyColor.xyz, weight)
                    _ = bodyBuilder.build(lighting.assign(lighting.add(irradiance)), "void")
                },
            )
            _ = builder.build(active, "void")
        }

        for (index, slot) in directionalSlots.enumerated() {
            let active = ifNode(
                condition: directionalCount.greaterThan(int(index)),
                body: { bodyBuilder in
                    let direction = slot.direction.xyz.normalize()
                    let cosine = normal.dot(direction).max(float(0))
                    let contribution = slot.color.rgb.mul(cosine)
                    _ = bodyBuilder.build(lighting.assign(lighting.add(contribution)), "void")
                },
            )
            _ = builder.build(active, "void")
        }

        for (index, slot) in pointSlots.enumerated() {
            let active = ifNode(
                condition: pointCount.greaterThan(int(index)),
                body: { bodyBuilder in
                    let toLight = slot.positionAndCutoff.xyz.sub(position)
                    let lightDistance = toLight.length().max(float(0.000001))
                    let lightDirection = toLight.div(lightDistance)
                    let attenuation = dynamicLightDistanceAttenuation.call([
                        lightDistance,
                        slot.positionAndCutoff.w,
                        slot.colorAndDecay.w,
                    ])
                    let cosine = normal.dot(lightDirection).max(float(0))
                    let contribution = slot.colorAndDecay.rgb.mul(attenuation).mul(cosine)
                    _ = bodyBuilder.build(lighting.assign(lighting.add(contribution)), "void")
                },
            )
            _ = builder.build(active, "void")
        }

        for (index, slot) in spotSlots.enumerated() {
            let active = ifNode(
                condition: spotCount.greaterThan(int(index)),
                body: { bodyBuilder in
                    let toLight = slot.positionAndCutoff.xyz.sub(position)
                    let lightDistance = toLight.length().max(float(0.000001))
                    let lightDirection = toLight.div(lightDistance)
                    let angleCos = lightDirection.dot(slot.direction.xyz)
                    let spotAttenuation = angleCos.smoothstep(slot.cone.x, slot.cone.y)
                    let attenuation = dynamicLightDistanceAttenuation.call([
                        lightDistance,
                        slot.positionAndCutoff.w,
                        slot.colorAndDecay.w,
                    ])
                    let cosine = normal.dot(lightDirection).max(float(0))
                    let contribution = slot.colorAndDecay.rgb
                        .mul(spotAttenuation)
                        .mul(attenuation)
                        .mul(cosine)
                    _ = bodyBuilder.build(lighting.assign(lighting.add(contribution)), "void")
                },
            )
            _ = builder.build(active, "void")
        }

        return builder.build(lighting, "vec3")
    }

    private func ifNode(
        condition: Node,
        body: @escaping @MainActor (NodeBuilder) -> Void,
    ) -> IfNode {
        If(condition, body)
    }
}

/// Creates a batched dynamic lights node.
///
/// ```js
/// const lights = dynamicLights( { maxPointLights: 8 } );
/// ```
///
/// ```swift
/// let lights = dynamicLights(options: .init(maxPointLights: 8))
/// ```
@MainActor
public func dynamicLights(
    options: DynamicLightsNode.Options = .init()
) -> DynamicLightsNode {
    DynamicLightsNode(options: options)
}
