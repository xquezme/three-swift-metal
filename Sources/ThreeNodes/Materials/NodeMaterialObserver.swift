import Foundation
import ThreeCore
import ThreeMaterials

/// Monitors node material and render state for render object refreshes.
///
/// ```js
/// const observer = new NodeMaterialObserver( builder );
/// const hasNode = observer.containsNode( builder );
/// ```
///
/// ```swift
/// let observer = NodeMaterialObserver(builder: builder)
/// let hasNode = observer.containsNode(builder)
/// ```
@MainActor
public final class NodeMaterialObserver {
    /// Material properties whose changes refresh render object uniforms.
    public static let defaultRefreshUniforms: [String] = [
        "alphaMap", "alphaTest", "anisotropy", "anisotropyMap", "anisotropyRotation",
        "aoMap", "aoMapIntensity", "attenuationColor", "attenuationDistance", "bumpMap",
        "bumpScale", "clearcoat", "clearcoatMap", "clearcoatNormalMap", "clearcoatNormalScale",
        "clearcoatRoughness", "clearcoatRoughnessMap", "color", "dashOffset", "dashSize",
        "diffuseRoughness", "diffuseRoughnessMap", "dispersion", "displacementBias",
        "displacementMap", "displacementScale", "emissive", "emissiveIntensity", "emissiveMap",
        "envMap", "envMapIntensity", "envMapRotation", "gapSize", "gradientMap", "ior",
        "iridescence", "iridescenceIOR", "iridescenceMap", "iridescenceThicknessMap",
        "iridescenceThicknessMaximum", "iridescenceThicknessMinimum", "lightMap",
        "lightMapIntensity", "linewidth", "map", "matcap", "metalness", "metalnessMap",
        "normalMap", "normalScale", "opacity", "reflectivity", "refractionRatio",
        "retroreflectivity", "rotation", "roughness", "roughnessMap", "scale", "sheen",
        "sheenColor", "sheenColorMap", "sheenRoughness", "sheenRoughnessMap", "shininess",
        "size", "specular", "specularColor", "specularColorMap", "specularIntensity",
        "specularIntensityMap", "specularMap", "steps", "thickness", "thicknessMap",
        "transmission", "transmissionMap", "wireframe",
    ]

    /// Whether the material uses node properties or the context supplies node data.
    public let hasNode: Bool
    /// Whether the render object is animated.
    public let hasAnimation: Bool
    /// Material properties whose changes refresh render object uniforms.
    public var refreshUniforms: [String]
    /// The current render identifier.
    public var renderId: Int = 0

    /// Creates an observer for a node builder.
    public init(builder: NodeBuilder) {
        hasNode = NodeMaterialObserver.containsNode(builder)
        if let object = builder.object {
            hasAnimation = String(describing: Swift.type(of: object)).contains("SkinnedMesh")
        } else {
            hasAnimation = false
        }
        refreshUniforms = NodeMaterialObserver.defaultRefreshUniforms
    }

    /// Returns whether the given builder material or context uses node properties.
    public func containsNode(_ builder: NodeBuilder) -> Bool {
        NodeMaterialObserver.containsNode(builder)
    }

    /// Returns whether the given builder material or context uses node properties.
    ///
    /// The check inspects node material properties, including read-only properties that
    /// `NodeMaterialInstance` delegates to its node material, and builder context overrides.
    public static func containsNode(_ builder: NodeBuilder) -> Bool {
        if let material = builder.material, materialHasNode(material) {
            return true
        }
        let context = builder.context
        return context.modelViewMatrix != nil
            || context.modelNormalViewMatrix != nil
            || context.getAO != nil
            || context.getShadow != nil
            || context.getGI != nil
    }

    private static func materialHasNode(_ material: Material) -> Bool {
        if let nodeMaterial = material as? NodeMaterial {
            return nodeProperties(nodeMaterial).contains { $0 != nil }
        }
        if let instance = material as? NodeMaterialInstance {
            return nodeProperties(instance).contains { $0 != nil }
        }
        return reflectedNodeProperties(material)
    }

    private static func nodeProperties(_ material: NodeMaterial) -> [Node?] {
        [
            material.colorNode, material.opacityNode, material.normalNode,
            material.positionNode, material.fragmentNode, material.vertexNode,
            material.contextNode, material.alphaTestNode, material.maskNode, material.aoNode,
        ]
    }

    private static func nodeProperties(_ material: NodeMaterialInstance) -> [Node?] {
        [
            material.colorNode, material.opacityNode, material.normalNode,
            material.positionNode, material.fragmentNode, material.vertexNode,
            material.contextNode, material.alphaTestNode, material.maskNode, material.aoNode,
        ]
    }

    private static func reflectedNodeProperties(_ material: Material) -> Bool {
        var mirror: Mirror? = Mirror(reflecting: material)
        while let current = mirror {
            for child in current.children where containsNodeValue(child.value) {
                return true
            }
            mirror = current.superclassMirror
        }
        return false
    }

    private static func containsNodeValue(_ value: Any) -> Bool {
        if value is Node { return true }
        let mirror = Mirror(reflecting: value)
        if mirror.displayStyle == .optional {
            for child in mirror.children where containsNodeValue(child.value) {
                return true
            }
        }
        return false
    }
}
