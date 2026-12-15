import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeNodes
import ThreeObjects
import ThreeTextures

/// Light-node bridge for sun lights with cascaded shadow setup.
///
/// ```js
/// const node = new SunLightNode( sunLight );
/// ```
///
/// ```swift
/// let node = SunLightNode(light: sunLight)
/// ```
@MainActor
public final class SunLightNode {
    public static let type = "SunLightNode"
    public let light: SunLight
    public var colorNode: Color
    public var castShadow: Bool

    public init(light: SunLight? = nil) {
        let resolved = light ?? SunLight()
        self.light = resolved
        self.colorNode = resolved.color.clone()
        self.castShadow = resolved.castShadow
    }

    public func setupShadowNode() -> SunShadowNode {
        sunShadow(light: light, shadow: light.shadow)
    }

    public func setupDirect() -> (lightDirection: Vector3, lightColor: Color) {
        let position = light.position
        var direction = Vector3(position.x, position.y, position.z)
        direction.normalize()
        return (direction, colorNode)
    }
}

/// Emits the per-cascade shadow depth comparison inside a cascade branch.
@MainActor
private final class SunCascadeShadowSampleNode: Node {
    let texture: Texture
    let shadowCoord: Node
    let bias: Node
    let radius: Node
    let cascadeIndex: Int

    init(texture: Texture, shadowCoord: Node, bias: Node, radius: Node, cascadeIndex: Int) {
        self.texture = texture
        self.shadowCoord = shadowCoord
        self.bias = bias
        self.radius = radius
        self.cascadeIndex = cascadeIndex
        super.init("float")
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }
    override public func childNodes() -> [Node] { [shadowCoord, bias, radius] }
    override public func getNodeType(_ builder: NodeBuilder) -> String { "float" }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let coordSnippet = builder.build(shadowCoord, "vec4")
        let coord = "sunShadowCoord4_\(cascadeIndex)"
        builder.addLine("const float4 \(coord) = \(coordSnippet);")
        let result = "sunCascadeShadow\(cascadeIndex)"
        builder.addLine("float \(result) = 1.0f;")
        let biasSnippet = builder.build(bias, "float")
        let uvNode = ExpressionNode("(\(coord).xyz / max(\(coord).w, 1e-6f)).xy", type: "vec2")
        let sampleNode = TextureNode(texture, uvNode: uvNode)
        sampleNode.name = "sunShadowMap"
        let sampleSnippet = builder.build(sampleNode, "vec4")
        builder.addLine("if (\(coord).w > 0.0f) {")
        builder.addLine("    float3 sunCoord = (\(coord)).xyz / (\(coord)).w;")
        builder.addLine("    float sunReference = sunCoord.z + \(biasSnippet);")
        builder.addLine(
            "    if (sunCoord.x >= 0.0f && sunCoord.x <= 1.0f && sunCoord.y >= 0.0f && sunCoord.y <= 1.0f && sunCoord.z >= 0.0f && sunReference <= 1.0f) {"
        )
        builder.addLine("        float sunStored = (\(sampleSnippet)).r;")
        builder.addLine("        \(result) = sunReference <= sunStored ? 1.0f : 0.0f;")
        builder.addLine("    }")
        builder.addLine("}")
        return result
    }
}

/// Cascaded sun shadow node with TSL cascade-blend shader emission.
///
/// ```js
/// const shadow = sunShadow( sunLight );
/// ```
///
/// ```swift
/// let shadow = sunShadow(light: sunLight)
/// let node = shadow.setupShadow(builder: builder)
/// ```
@MainActor
public final class SunShadowNode: Node {
    public static let type = "SunShadowNode"
    public let light: SunLight
    public var shadow: SunLightShadow?
    public var cascadeCount: Int = SunLightShadow.cascadeCount
    public var maxFar: CGFloat = 100
    public var scene: Scene?
    public var atlasSize: Vector2
    public var shadowTexture: Texture?
    public var shadowMapNode: Node?

    public init(light: SunLight, shadow: SunLightShadow? = nil) {
        self.light = light
        self.shadow = shadow ?? light.shadow
        self.atlasSize = Vector2((shadow ?? light.shadow).mapSize.x * 2, (shadow ?? light.shadow).mapSize.y)
        super.init("float")
        cascadeCount = (shadow ?? light.shadow).getViewportCount()
    }

    public override func getNodeType(_ builder: NodeBuilder) -> String { "float" }

    public func setup(_ scene: Scene) {
        self.scene = scene
    }

    public func vsmPass() {}

    public func updateMatrices(viewCamera: Camera) {
        shadow?.updateMatrices(light: light, viewCamera: viewCamera)
        cascadeCount = shadow?.getViewportCount() ?? 1
        if let shadow {
            atlasSize = Vector2(shadow.mapSize.x * 2, shadow.mapSize.y)
        }
    }

    /// Configures the shadow atlas texture used by the cascade shader.
    public func setupRenderTarget(
        shadow: SunLightShadow? = nil,
        texture: Texture? = nil,
    ) -> Texture {
        let resolvedShadow = shadow ?? self.shadow ?? light.shadow
        self.shadow = resolvedShadow
        atlasSize = Vector2(resolvedShadow.mapSize.x * 2, resolvedShadow.mapSize.y)
        if let texture {
            shadowTexture = texture
            return texture
        }
        if let existing = shadowTexture { return existing }
        let fallback = DataTexture(
            TypedArray(kind: .float32, length: 4),
            1,
            1,
            RGBAFormat,
            FloatType,
        )
        shadowTexture = fallback
        return fallback
    }

    /// Builds the cascade blending node graph used by node materials.
    public func setupShadow(builder: NodeBuilder? = nil, viewCamera: Camera? = nil) -> Node {
        if let viewCamera {
            updateMatrices(viewCamera: viewCamera)
        }
        let texture = setupRenderTarget()
        let node = setupCascades(texture: texture)
        shadowMapNode = node
        return node
    }

    private func setupCascades(texture: Texture) -> Node {
        let resolvedShadow = shadow ?? light.shadow
        let intensity = uniform(resolvedShadow.intensity, "float")
        intensity.name = "sunShadowIntensity"
        let normalBias = uniform(resolvedShadow.normalBias, "float")
        normalBias.name = "sunShadowNormalBias"
        let bias = uniform(resolvedShadow.bias, "float")
        bias.name = "sunShadowBias"
        let radius = uniform(resolvedShadow.radius, "float")
        radius.name = "sunShadowRadius"

        let shadowPosition = vec4(positionWorld().add(normalWorld().mul(normalBias)), 1).toVar("sunShadowPosition")
        let viewDepth = positionView().z.negate().toVar("sunViewDepth")
        let shadowValue = float(1).toVar("sunShadowValue")
        let count = resolvedShadow.getViewportCount()

        let function = FunctionNode("sunShadowCascades", inputs: [], returnType: "float") { _, builder in
            _ = builder.build(shadowPosition, "vec4")
            _ = builder.build(viewDepth, "float")
            _ = builder.build(shadowValue, "float")
            for index in stride(from: count - 1, through: 0, by: -1) {
                let matrix = uniform(resolvedShadow.getMatrix(index), "mat4")
                matrix.name = "sunShadowMatrix\(index)"
                let cascade = uniform(
                    index < resolvedShadow.cascadeData.count ? resolvedShadow.cascadeData[index] : Vector4(),
                    "vec4",
                )
                cascade.name = "sunCascade\(index)"
                let coord = matrix.mul(shadowPosition)
                let cascadeShadow = SunCascadeShadowSampleNode(
                    texture: texture,
                    shadowCoord: coord,
                    bias: bias,
                    radius: radius,
                    cascadeIndex: index,
                )
                let fade = ThreeNodes.smoothstep(cascade.z, cascade.y, viewDepth)
                let blended = cascadeShadow.mix(shadowValue, fade)
                let condition = viewDepth.greaterThanEqual(cascade.x).and(viewDepth.lessThan(cascade.y))
                let ifNode = If(condition) { bodyBuilder in
                    _ = bodyBuilder.build(shadowValue.assign(blended), "void")
                }
                _ = builder.build(ifNode, "void")
            }
            return float(1).mix(shadowValue, intensity)
        }
        return function.call().toVar("sunShadowFactor")
    }
}

/// Creates a sun shadow node for a sun light.
@MainActor
public func sunShadow(light: SunLight, shadow: SunLightShadow? = nil) -> SunShadowNode {
    SunShadowNode(light: light, shadow: shadow)
}
