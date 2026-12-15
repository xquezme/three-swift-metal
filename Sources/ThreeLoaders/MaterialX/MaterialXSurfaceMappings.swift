import CoreGraphics
import Foundation
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeNodes

// MARK: - Mapped input sets

/// Input names applied by the `standard_surface` mapper.
public let mappedStandardSurfaceInputs: Set<String> = [
    "base",
    "base_color",
    "specular_roughness",
    "metalness",
    "specular",
    "specular_color",
    "specular_anisotropy",
    "specular_rotation",
    "transmission",
    "transmission_color",
    "transmission_depth",
    "thin_film_thickness",
    "thin_film_IOR",
    "sheen",
    "sheen_color",
    "sheen_roughness",
    "coat",
    "coat_color",
    "coat_roughness",
    "coat_normal",
    "normal",
    "opacity",
    "specular_IOR",
    "emission",
    "emission_color",
]

/// Input names applied by the `gltf_pbr` mapper.
public let mappedGltfPbrInputs: Set<String> = [
    "base_color",
    "occlusion",
    "roughness",
    "metallic",
    "normal",
    "transmission",
    "specular",
    "specular_color",
    "ior",
    "alpha",
    "alpha_mode",
    "alpha_cutoff",
    "iridescence",
    "iridescence_ior",
    "iridescence_thickness",
    "sheen_color",
    "sheen_roughness",
    "clearcoat",
    "clearcoat_roughness",
    "clearcoat_normal",
    "emissive",
    "emissive_strength",
    "attenuation_distance",
    "attenuation_color",
    "thickness",
    "dispersion",
    "anisotropy_strength",
    "anisotropy_rotation",
]

/// Input names applied by the `open_pbr_surface` mapper.
public let mappedOpenPbrInputs: Set<String> = [
    "base_weight",
    "base_color",
    "specular_weight",
    "specular_color",
    "specular_roughness",
    "base_metalness",
    "specular_roughness_anisotropy",
    "specular_ior",
    "coat_weight",
    "coat_ior",
    "coat_color",
    "coat_roughness",
    "geometry_coat_normal",
    "fuzz_weight",
    "fuzz_color",
    "fuzz_roughness",
    "transmission_weight",
    "transmission_color",
    "transmission_depth",
    "transmission_dispersion_scale",
    "transmission_dispersion_abbe_number",
    "geometry_normal",
    "geometry_opacity",
    "geometry_thin_walled",
    "thin_film_weight",
    "thin_film_thickness",
    "thin_film_ior",
    "emission_color",
    "emission_luminance",
]

private let mappedSurfaceUnlitInputs: Set<String> = [
    "emission",
    "emission_color",
    "transmission",
    "transmission_color",
    "opacity",
]

private let materialXSurfaceCategoryOrder: [String] = [
    "surface_unlit",
    "standard_surface",
    "gltf_pbr",
    "open_pbr_surface",
    "displacement",
]

// MARK: - Surface material node slots

extension NodeMaterial {
    /// The node providing surface roughness for MaterialX surface translation.
    public var roughnessNode: Node? {
        get { userData["materialx.surface.roughnessNode"] as? Node }
        set { userData["materialx.surface.roughnessNode"] = newValue }
    }

    /// The node providing metalness for MaterialX surface translation.
    public var metalnessNode: Node? {
        get { userData["materialx.surface.metalnessNode"] as? Node }
        set { userData["materialx.surface.metalnessNode"] = newValue }
    }

    /// The node providing specular color for MaterialX surface translation.
    public var specularColorNode: Node? {
        get { userData["materialx.surface.specularColorNode"] as? Node }
        set { userData["materialx.surface.specularColorNode"] = newValue }
    }

    /// The node providing specular intensity for MaterialX surface translation.
    public var specularIntensityNode: Node? {
        get { userData["materialx.surface.specularIntensityNode"] as? Node }
        set { userData["materialx.surface.specularIntensityNode"] = newValue }
    }

    /// The node providing index of refraction for MaterialX surface translation.
    public var iorNode: Node? {
        get { userData["materialx.surface.iorNode"] as? Node }
        set { userData["materialx.surface.iorNode"] = newValue }
    }

    /// The node providing anisotropy direction for MaterialX surface translation.
    public var anisotropyNode: Node? {
        get { userData["materialx.surface.anisotropyNode"] as? Node }
        set { userData["materialx.surface.anisotropyNode"] = newValue }
    }

    /// The node providing anisotropy rotation for MaterialX surface translation.
    public var anisotropyRotationNode: Node? {
        get { userData["materialx.surface.anisotropyRotationNode"] as? Node }
        set { userData["materialx.surface.anisotropyRotationNode"] = newValue }
    }

    /// The node providing transmission weight for MaterialX surface translation.
    public var transmissionNode: Node? {
        get { userData["materialx.surface.transmissionNode"] as? Node }
        set { userData["materialx.surface.transmissionNode"] = newValue }
    }

    /// The node providing transmission color for MaterialX surface translation.
    public var transmissionColorNode: Node? {
        get { userData["materialx.surface.transmissionColorNode"] as? Node }
        set { userData["materialx.surface.transmissionColorNode"] = newValue }
    }

    /// The node providing thickness for MaterialX surface translation.
    public var thicknessNode: Node? {
        get { userData["materialx.surface.thicknessNode"] as? Node }
        set { userData["materialx.surface.thicknessNode"] = newValue }
    }

    /// The scalar thickness for MaterialX surface translation.
    public var thickness: CGFloat {
        get { userData["materialx.surface.thickness"] as? CGFloat ?? 0 }
        set { userData["materialx.surface.thickness"] = newValue }
    }

    /// The node providing dispersion for MaterialX surface translation.
    public var dispersionNode: Node? {
        get { userData["materialx.surface.dispersionNode"] as? Node }
        set { userData["materialx.surface.dispersionNode"] = newValue }
    }

    /// The node providing attenuation color for MaterialX surface translation.
    public var attenuationColorNode: Node? {
        get { userData["materialx.surface.attenuationColorNode"] as? Node }
        set { userData["materialx.surface.attenuationColorNode"] = newValue }
    }

    /// The node providing attenuation distance for MaterialX surface translation.
    public var attenuationDistanceNode: Node? {
        get { userData["materialx.surface.attenuationDistanceNode"] as? Node }
        set { userData["materialx.surface.attenuationDistanceNode"] = newValue }
    }

    /// The node providing iridescence weight for MaterialX surface translation.
    public var iridescenceNode: Node? {
        get { userData["materialx.surface.iridescenceNode"] as? Node }
        set { userData["materialx.surface.iridescenceNode"] = newValue }
    }

    /// The node providing iridescence thickness for MaterialX surface translation.
    public var iridescenceThicknessNode: Node? {
        get { userData["materialx.surface.iridescenceThicknessNode"] as? Node }
        set { userData["materialx.surface.iridescenceThicknessNode"] = newValue }
    }

    /// The node providing iridescence index of refraction for MaterialX surface translation.
    public var iridescenceIORNode: Node? {
        get { userData["materialx.surface.iridescenceIORNode"] as? Node }
        set { userData["materialx.surface.iridescenceIORNode"] = newValue }
    }

    /// The node providing clearcoat weight for MaterialX surface translation.
    public var clearcoatNode: Node? {
        get { userData["materialx.surface.clearcoatNode"] as? Node }
        set { userData["materialx.surface.clearcoatNode"] = newValue }
    }

    /// The node providing clearcoat roughness for MaterialX surface translation.
    public var clearcoatRoughnessNode: Node? {
        get { userData["materialx.surface.clearcoatRoughnessNode"] as? Node }
        set { userData["materialx.surface.clearcoatRoughnessNode"] = newValue }
    }

    /// The node providing clearcoat normal for MaterialX surface translation.
    public var clearcoatNormalNode: Node? {
        get { userData["materialx.surface.clearcoatNormalNode"] as? Node }
        set { userData["materialx.surface.clearcoatNormalNode"] = newValue }
    }

    /// The node providing sheen color for MaterialX surface translation.
    public var sheenNode: Node? {
        get { userData["materialx.surface.sheenNode"] as? Node }
        set { userData["materialx.surface.sheenNode"] = newValue }
    }

    /// The node providing sheen roughness for MaterialX surface translation.
    public var sheenRoughnessNode: Node? {
        get { userData["materialx.surface.sheenRoughnessNode"] as? Node }
        set { userData["materialx.surface.sheenRoughnessNode"] = newValue }
    }

    /// The node providing emission for MaterialX surface translation.
    public var emissiveNode: Node? {
        get { userData["materialx.surface.emissiveNode"] as? Node }
        set { userData["materialx.surface.emissiveNode"] = newValue }
    }
}

// MARK: - Value helpers

@MainActor
private func materialXSurfaceInput(_ inputs: [String: Node], _ name: String, _ fallback: Node) -> Node {
    inputs[name] ?? fallback
}

@MainActor
private func materialXSurfaceElementNode(_ node: Node, _ index: Int) -> Node {
    let components = ["x", "y", "z", "w"]
    let safeIndex = max(0, min(index, components.count - 1))
    return SplitNode(node, components: components[safeIndex])
}

@MainActor
private func materialXSurfaceConstNumber(_ value: Any?) -> CGFloat? {
    switch value {
    case let value as CGFloat: return value
    case let value as Double: return CGFloat(value)
    case let value as Int: return CGFloat(value)
    case let value as UInt: return CGFloat(value)
    case let value as NSNumber: return value.doubleValue
    default: return nil
    }
}

@MainActor
private func materialXSurfaceGetConstNumber(_ node: Node?) -> CGFloat? {
    guard let node else { return nil }
    var cursor: Node? = node
    var visited: Set<ObjectIdentifier> = []
    while let current = cursor {
        let identifier = ObjectIdentifier(current)
        if visited.contains(identifier) { break }
        visited.insert(identifier)
        if let input = current as? InputNode {
            if let color = input.value as? Color {
                if color.r == color.g && color.g == color.b {
                    return color.r
                }
            } else if let value = materialXSurfaceConstNumber(input.value) {
                return value
            }
        }
        if let split = current as? SplitNode {
            cursor = split.node
        } else if let convert = current as? ConvertNode {
            cursor = convert.node
        } else if let variable = current as? VarNode {
            cursor = variable.node
        } else if let varying = current as? VaryingNode {
            cursor = varying.node
        } else if let context = current as? ContextNode {
            cursor = context.node
        } else if let subBuild = current as? SubBuildNode {
            cursor = subBuild.node
        } else if let member = current as? MemberNode {
            cursor = member.node
        } else {
            cursor = nil
        }
    }
    return nil
}

@MainActor
private func materialXSurfaceIsConstNear(_ node: Node?, target: CGFloat, epsilon: CGFloat = 1e-6) -> Bool {
    guard let value = materialXSurfaceGetConstNumber(node) else { return false }
    return abs(value - target) <= epsilon
}

@MainActor
private func materialXSurfaceIsEffectivelyZero(_ node: Node?, epsilon: CGFloat = 1e-6) -> Bool {
    materialXSurfaceIsConstNear(node, target: 0, epsilon: epsilon)
}

@MainActor
private func materialXSurfaceIsMeaningfulNode(_ node: Node?, target: CGFloat = 0) -> Bool {
    guard node != nil else { return false }
    return !materialXSurfaceIsConstNear(node, target: target)
}

@MainActor
private func materialXSurfaceIsEnabledWeightNode(_ node: Node?) -> Bool {
    materialXSurfaceIsMeaningfulNode(node)
}

@MainActor
private func materialXSurfaceTransformNormalToView(_ normal: Node) -> Node {
    modelNormalMatrix().mul(normal).transformDirection(cameraViewMatrix())
}

@MainActor
private func materialXSurfaceWarnIgnoredInputs(
    _ authored: [String: Node],
    _ mappedInputs: Set<String>,
    _ log: MaterialXLog,
    _ surfaceCategory: String,
    _ nodeName: String?,
) {
    for inputName in authored.keys.sorted() where mappedInputs.contains(inputName) == false {
        log.add(
            MaterialXLogCodes.ignoredSurfaceInput,
            message: "\(surfaceCategory) input \"\(inputName)\" is currently ignored in MaterialX translation.",
            nodeName: nodeName,
        )
    }
}

@MainActor
private func materialXSurfaceSetAnisotropy(
    _ material: NodeMaterial,
    _ strengthNode: Node?,
    _ rotationNode: Node?,
) {
    if strengthNode == nil && rotationNode == nil { return }
    if materialXSurfaceIsEffectivelyZero(strengthNode) && materialXSurfaceIsEffectivelyZero(rotationNode) {
        return
    }
    let strength = strengthNode ?? float(0)
    let rotation = rotationNode ?? float(0)
    material.anisotropyNode = vec2(cos(rotation), sin(rotation)).mul(strength)
    material.anisotropyRotationNode = rotation
}

@MainActor
private func materialXSurfaceSetTransmissionFlags(
    _ material: NodeMaterial,
    _ transmissionNode: Node?,
    _ opacityNode: Node?,
    _ allowOpacityTransparency: Bool = true,
) {
    if allowOpacityTransparency && materialXSurfaceIsMeaningfulNode(opacityNode, target: 1) {
        material.transparent = true
    }
    if materialXSurfaceIsEnabledWeightNode(transmissionNode) {
        material.side = DoubleSide
        material.transparent = true
    }
}

@MainActor
private func materialXSurfaceToAttenuationDistance(
    _ distanceNode: Node?,
    _ hasAttenuationColorInput: Bool,
) -> Node? {
    if let distanceNode { return distanceNode }
    return hasAttenuationColorInput ? float(1) : nil
}

@MainActor
private func materialXSurfaceAuthoredNodes(_ nodeX: MaterialXNode) -> [String: Node] {
    var authored: [String: Node] = [:]
    for (name, value) in nodeX.getNodes() {
        if let value {
            authored[name] = value
        }
    }
    return authored
}

@MainActor
private func materialXSurfaceMergedInputNodes(
    _ nodeX: MaterialXNode,
    authored: [String: Node],
) -> [String: Node] {
    var inputs = nodeX.getDefaultInputNodes()
    for (name, value) in authored {
        inputs[name] = value
    }
    return inputs
}

@MainActor
private func materialXSurfaceInputTypes(_ nodeX: MaterialXNode) -> [String: String] {
    nodeX.getInputTypes().compactMapValues { $0 }
}

@MainActor
private final class MaterialXDisplacementOffsetNode: Node {
    private let vector: Node
    private let tangentPath: Node
    private let normalPath: Node

    init(vector: Node) {
        self.vector = vector
        let normal = normalLocal()
        let tangent = attribute("tangent", "vec3")
        let bitangent = normal.cross(tangent).normalize()
        tangentPath = tangent.mul(materialXSurfaceElementNode(vector, 0))
            .add(bitangent.mul(materialXSurfaceElementNode(vector, 1)))
            .add(normal.mul(materialXSurfaceElementNode(vector, 2)))
        normalPath = normal.normalize().mul(materialXSurfaceElementNode(vector, 2))
        super.init("vec3")
    }

    override func childNodes() -> [Node] {
        [vector, tangentPath, normalPath]
    }

    override func getNodeType(_ builder: NodeBuilder) -> String { "vec3" }

    override func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        if builder.hasGeometryAttribute("tangent") {
            return builder.build(tangentPath, "vec3")
        }
        return builder.build(normalPath, "vec3")
    }
}

// MARK: - Surface mappers

/// Applies the `standard_surface` mapper to a node material.
///
/// ```js
/// applyStandardSurface( material, inputs, log, nodeName, authored );
/// ```
///
/// ```swift
/// applyStandardSurface(material, inputs, log, nodeName, authored)
/// ```
@MainActor
public func applyStandardSurface(
    _ material: NodeMaterial,
    _ inputs: [String: Node],
    _ log: MaterialXLog,
    _ nodeName: String?,
    _ authored: [String: Node],
) {
    let base = materialXSurfaceInput(inputs, "base", float(1))
    let baseColor = materialXSurfaceInput(inputs, "base_color", color(0.8, 0.8, 0.8))
    let metalness = inputs["metalness"] ?? float(0)
    let specular = inputs["specular"] ?? float(1)
    let specularRoughness = inputs["specular_roughness"] ?? float(0.2)
    let specularColor = materialXSurfaceInput(inputs, "specular_color", color(1, 1, 1))
    let specularIOR = inputs["specular_IOR"] ?? float(1.5)
    let transmission = inputs["transmission"] ?? float(0)
    let transmissionColor = materialXSurfaceInput(inputs, "transmission_color", color(1, 1, 1))
    let thinFilmThickness = inputs["thin_film_thickness"] ?? float(0)
    let thinFilmIOR = materialXSurfaceInput(inputs, "thin_film_IOR", float(1.5))
    let sheen = inputs["sheen"] ?? float(0)
    let sheenColor = materialXSurfaceInput(inputs, "sheen_color", color(1, 1, 1))
    let sheenRoughness = inputs["sheen_roughness"] ?? float(0.3)
    let coat = inputs["coat"] ?? float(0)
    let coatColor = materialXSurfaceInput(inputs, "coat_color", color(1, 1, 1))
    let coatRoughness = inputs["coat_roughness"] ?? float(0.1)
    let emission = inputs["emission"] ?? float(0)
    let emissionColor = materialXSurfaceInput(inputs, "emission_color", color(1, 1, 1))
    let opacityNode = materialXSurfaceElementNode(
        materialXSurfaceInput(inputs, "opacity", color(1, 1, 1)),
        0,
    )

    let coatEnabled = materialXSurfaceIsEnabledWeightNode(inputs["coat"])
    let sheenEnabled = materialXSurfaceIsEnabledWeightNode(inputs["sheen"])
    let transmissionEnabled = materialXSurfaceIsEnabledWeightNode(inputs["transmission"])
    let thinFilmEnabled = materialXSurfaceIsEnabledWeightNode(inputs["thin_film_thickness"])

    var colorNode = base.mul(baseColor)
    if coatEnabled {
        colorNode = colorNode.mul(coatColor)
    }
    if transmissionEnabled {
        colorNode = mix(colorNode, transmissionColor, transmission)
    }

    material.colorNode = colorNode
    material.roughnessNode = specularRoughness
    material.specularColorNode = specularColor

    if materialXSurfaceIsMeaningfulNode(opacityNode, target: 1) {
        material.opacityNode = opacityNode
    }
    if materialXSurfaceIsMeaningfulNode(inputs["metalness"]) {
        material.metalnessNode = metalness
    }
    if materialXSurfaceIsMeaningfulNode(inputs["specular"], target: 1) {
        material.specularIntensityNode = specular
    }
    if materialXSurfaceIsMeaningfulNode(inputs["specular_IOR"], target: 1.5) {
        material.iorNode = specularIOR
    }

    materialXSurfaceSetAnisotropy(
        material,
        inputs["specular_anisotropy"],
        inputs["specular_rotation"],
    )

    if transmissionEnabled {
        material.transmissionNode = transmission
        material.transmissionColorNode = transmissionColor

        if materialXSurfaceIsMeaningfulNode(inputs["transmission_depth"]) {
            material.thicknessNode = inputs["transmission_depth"] ?? float(0)
        } else {
            material.thickness = 1
        }
    }

    if thinFilmEnabled {
        material.iridescenceNode = float(1)
        material.iridescenceThicknessNode = thinFilmThickness
        material.iridescenceIORNode = clamp(thinFilmIOR, float(1.0), float(2.333))
    }

    if sheenEnabled {
        material.sheenNode = sheen.mul(sheenColor)
        material.sheenRoughnessNode = sheenRoughness
    }

    if coatEnabled {
        material.clearcoatNode = coat
        material.clearcoatRoughnessNode = coatRoughness
        if let coatNormal = inputs["coat_normal"] {
            material.clearcoatNormalNode = materialXSurfaceTransformNormalToView(coatNormal)
        }
    }

    if let normal = inputs["normal"] {
        material.normalNode = materialXSurfaceTransformNormalToView(normal)
    }
    if materialXSurfaceIsEffectivelyZero(emission) == false {
        material.emissiveNode = emission.mul(emissionColor)
    }

    materialXSurfaceSetTransmissionFlags(material, transmission, opacityNode)
    materialXSurfaceWarnIgnoredInputs(
        authored,
        mappedStandardSurfaceInputs,
        log,
        "standard_surface",
        nodeName,
    )
}

/// Applies the `standard_surface` mapper for a MaterialX node.
///
/// ```js
/// applyStandardSurface( material, { ...node.getDefaultInputNodes(), ...node.getNodes() }, log, node.name, node.getNodes() );
/// ```
///
/// ```swift
/// applyStandardSurface(nodeX, to: material)
/// ```
@MainActor
public func applyStandardSurface(_ nodeX: MaterialXNode, to material: NodeMaterial) {
    let authored = materialXSurfaceAuthoredNodes(nodeX)
    let inputs = materialXSurfaceMergedInputNodes(nodeX, authored: authored)
    applyStandardSurface(material, inputs, nodeX.materialX.log, nodeX.name, authored)
}

/// Applies the `gltf_pbr` mapper to a node material.
///
/// ```js
/// applyGltfPbrSurface( material, inputs, log, nodeName, authored );
/// ```
///
/// ```swift
/// applyGltfPbrSurface(material, inputs, log, nodeName, authored)
/// ```
@MainActor
public func applyGltfPbrSurface(
    _ material: NodeMaterial,
    _ inputs: [String: Node],
    _ log: MaterialXLog,
    _ nodeName: String?,
    _ authored: [String: Node],
) {
    let alphaModeLiteral = materialXSurfaceGetConstNumber(inputs["alpha_mode"])
    let alphaMode = alphaModeLiteral == nil ? 2 : Int((alphaModeLiteral ?? 2).rounded())
    let isAlphaMaskMode = alphaMode == 1
    let isAlphaBlendMode = alphaMode == 2
    let alpha = inputs["alpha"] ?? float(1)
    let opacityNode = alphaMode == 0 ? float(1) : alpha
    let hasAttenuationColorInput = authored["attenuation_color"] != nil
    let transmissionEnabled = materialXSurfaceIsEnabledWeightNode(inputs["transmission"])
    let clearcoatEnabled = materialXSurfaceIsEnabledWeightNode(inputs["clearcoat"])
    let sheenEnabled =
        materialXSurfaceIsMeaningfulNode(inputs["sheen_color"])
        || materialXSurfaceIsEnabledWeightNode(inputs["sheen_roughness"])
    let iridescenceEnabled = materialXSurfaceIsEnabledWeightNode(inputs["iridescence"])

    material.colorNode = inputs["base_color"] ?? color(1, 1, 1)
    material.roughnessNode = inputs["roughness"] ?? float(1)
    material.metalnessNode = inputs["metallic"] ?? float(1)
    material.specularColorNode = inputs["specular_color"] ?? color(1, 1, 1)
    material.attenuationColorNode = inputs["attenuation_color"] ?? color(1, 1, 1)
    material.attenuationDistanceNode = materialXSurfaceToAttenuationDistance(
        inputs["attenuation_distance"],
        hasAttenuationColorInput,
    )

    if materialXSurfaceIsMeaningfulNode(inputs["occlusion"], target: 1) {
        material.aoNode = inputs["occlusion"]
    }
    if materialXSurfaceIsMeaningfulNode(inputs["specular"], target: 1) {
        material.specularIntensityNode = inputs["specular"]
    }
    if materialXSurfaceIsMeaningfulNode(inputs["ior"], target: 1.5) {
        material.iorNode = inputs["ior"]
    }
    if materialXSurfaceIsMeaningfulNode(opacityNode, target: 1) {
        material.opacityNode = opacityNode
    }

    if isAlphaMaskMode {
        let alphaCutoffNode = inputs["alpha_cutoff"] ?? float(0.5)
        material.alphaTestNode = alphaCutoffNode
        if let alphaCutoff = materialXSurfaceGetConstNumber(inputs["alpha_cutoff"] ?? alphaCutoffNode) {
            material.alphaTest = alphaCutoff
        }
    }

    if transmissionEnabled {
        material.transmissionNode = inputs["transmission"]
    }

    if clearcoatEnabled {
        material.clearcoatNode = inputs["clearcoat"]
        material.clearcoatRoughnessNode = inputs["clearcoat_roughness"] ?? float(0)
        if let clearcoatNormal = inputs["clearcoat_normal"] {
            material.clearcoatNormalNode = materialXSurfaceTransformNormalToView(clearcoatNormal)
        }
    }

    if sheenEnabled {
        material.sheenNode = inputs["sheen_color"]
        material.sheenRoughnessNode = inputs["sheen_roughness"]
    }

    if iridescenceEnabled {
        material.iridescenceNode = inputs["iridescence"]
        material.iridescenceIORNode = inputs["iridescence_ior"] ?? float(1.3)
        material.iridescenceThicknessNode = inputs["iridescence_thickness"] ?? float(100)
    }

    if materialXSurfaceIsMeaningfulNode(inputs["thickness"]) {
        material.thicknessNode = inputs["thickness"]
    } else if transmissionEnabled {
        material.thickness = 1
    }

    if materialXSurfaceIsMeaningfulNode(inputs["dispersion"]) {
        material.dispersionNode = inputs["dispersion"]
    }

    materialXSurfaceSetAnisotropy(
        material,
        inputs["anisotropy_strength"],
        inputs["anisotropy_rotation"],
    )

    if let normal = inputs["normal"] {
        material.normalNode = materialXSurfaceTransformNormalToView(normal)
    }
    let emissive = inputs["emissive"] ?? color(0, 0, 0)
    if materialXSurfaceIsEffectivelyZero(emissive) == false {
        let emissiveStrength = inputs["emissive_strength"] ?? float(1)
        material.emissiveNode = emissive.mul(emissiveStrength)
    }

    materialXSurfaceSetTransmissionFlags(
        material,
        inputs["transmission"],
        opacityNode,
        isAlphaBlendMode,
    )
    materialXSurfaceWarnIgnoredInputs(authored, mappedGltfPbrInputs, log, "gltf_pbr", nodeName)
}

/// Applies the `gltf_pbr` mapper for a MaterialX node.
///
/// ```js
/// applyGltfPbrSurface( material, { ...node.getDefaultInputNodes(), ...node.getNodes() }, log, node.name, node.getNodes() );
/// ```
///
/// ```swift
/// applyGltfPbrSurface(nodeX, to: material)
/// ```
@MainActor
public func applyGltfPbrSurface(_ nodeX: MaterialXNode, to material: NodeMaterial) {
    let authored = materialXSurfaceAuthoredNodes(nodeX)
    let inputs = materialXSurfaceMergedInputNodes(nodeX, authored: authored)
    applyGltfPbrSurface(material, inputs, nodeX.materialX.log, nodeX.name, authored)
}

/// Applies the `open_pbr_surface` mapper to a node material.
///
/// ```js
/// applyOpenPbrSurface( material, inputs, log, nodeName, authored );
/// ```
///
/// ```swift
/// applyOpenPbrSurface(material, inputs, log, nodeName, authored)
/// ```
@MainActor
public func applyOpenPbrSurface(
    _ material: NodeMaterial,
    _ inputs: [String: Node],
    _ log: MaterialXLog,
    _ nodeName: String?,
    _ authored: [String: Node],
) {
    let coatEnabled = materialXSurfaceIsEnabledWeightNode(inputs["coat_weight"])
    let fuzzEnabled = materialXSurfaceIsEnabledWeightNode(inputs["fuzz_weight"])
    let transmissionEnabled = materialXSurfaceIsEnabledWeightNode(inputs["transmission_weight"])
    let thinFilmEnabled = materialXSurfaceIsEnabledWeightNode(inputs["thin_film_weight"])

    let baseWeight = inputs["base_weight"] ?? float(1)
    let baseColor = materialXSurfaceInput(inputs, "base_color", color(0.8, 0.8, 0.8))
    material.colorNode = baseWeight.mul(baseColor)
    material.roughnessNode = inputs["specular_roughness"] ?? float(0.3)
    material.specularColorNode = inputs["specular_color"] ?? color(1, 1, 1)

    if materialXSurfaceIsMeaningfulNode(inputs["base_metalness"]) {
        material.metalnessNode = inputs["base_metalness"]
    }
    if materialXSurfaceIsMeaningfulNode(inputs["specular_weight"], target: 1) {
        material.specularIntensityNode = inputs["specular_weight"]
    }
    if materialXSurfaceIsMeaningfulNode(inputs["specular_ior"], target: 1.5) {
        material.iorNode = inputs["specular_ior"]
    }

    materialXSurfaceSetAnisotropy(
        material,
        inputs["specular_roughness_anisotropy"],
        float(0),
    )

    if coatEnabled {
        let coatIOR = materialXSurfaceInput(inputs, "coat_ior", float(1.6))
        let coatWeight = inputs["coat_weight"] ?? float(0)
        let coatF0Node = coatIOR.sub(float(1)).div(coatIOR.add(float(1)))
        let normalizedClearcoatNode = coatF0Node.mul(coatF0Node).div(float(0.04))
        material.clearcoatNode = clamp(
            coatWeight.mul(normalizedClearcoatNode),
            float(0),
            float(1),
        )
        material.clearcoatRoughnessNode = inputs["coat_roughness"] ?? float(0)
        if let coatNormal = inputs["geometry_coat_normal"] {
            material.clearcoatNormalNode = materialXSurfaceTransformNormalToView(coatNormal)
        }
    }

    if fuzzEnabled {
        let fuzzWeight = inputs["fuzz_weight"] ?? float(0)
        let fuzzColor = materialXSurfaceInput(inputs, "fuzz_color", color(1, 1, 1))
        let fuzzRoughness = inputs["fuzz_roughness"] ?? float(0.5)
        material.sheenNode = fuzzWeight.mul(fuzzColor)
        material.sheenRoughnessNode = pow(fuzzRoughness, float(1.5))
    }

    if transmissionEnabled {
        let transmission = inputs["transmission_weight"] ?? float(0)
        material.transmissionNode = transmission
        material.attenuationColorNode = materialXSurfaceInput(
            inputs,
            "transmission_color",
            color(1, 1, 1),
        )

        let transmissionDepth = inputs["transmission_depth"] ?? float(0)
        if materialXSurfaceIsMeaningfulNode(inputs["transmission_depth"]) {
            if let thinWalled = inputs["geometry_thin_walled"] {
                material.thicknessNode = thinWalled.select(float(0), transmissionDepth)
            } else {
                material.thicknessNode = transmissionDepth
            }
            material.attenuationDistanceNode = transmissionDepth
        } else {
            material.thickness = 1
        }

        if materialXSurfaceIsMeaningfulNode(inputs["transmission_dispersion_scale"]) {
            let dispersionScale = inputs["transmission_dispersion_scale"] ?? float(0)
            let abbeNumber = materialXSurfaceInput(
                inputs,
                "transmission_dispersion_abbe_number",
                float(20),
            )
            material.dispersionNode = dispersionScale.mul(float(20)).div(abbeNumber)
        }
    }

    if materialXSurfaceIsMeaningfulNode(inputs["geometry_opacity"], target: 1) {
        material.opacityNode = inputs["geometry_opacity"]
    }
    if let normal = inputs["geometry_normal"] {
        material.normalNode = materialXSurfaceTransformNormalToView(normal)
    }

    if thinFilmEnabled {
        let thinFilmWeight = inputs["thin_film_weight"] ?? float(0)
        let thinFilmThickness = inputs["thin_film_thickness"] ?? float(0.5)
        let thinFilmIOR = inputs["thin_film_ior"] ?? float(1.4)
        material.iridescenceNode = thinFilmWeight
        material.iridescenceThicknessNode = thinFilmThickness.mul(float(1000))
        material.iridescenceIORNode = thinFilmIOR
    }

    let emissionLuminance = inputs["emission_luminance"] ?? float(0)
    if materialXSurfaceIsEffectivelyZero(emissionLuminance) == false {
        let emissionColor = materialXSurfaceInput(inputs, "emission_color", color(1, 1, 1))
        material.emissiveNode = emissionColor.mul(emissionLuminance)
    }

    if materialXSurfaceIsMeaningfulNode(inputs["geometry_opacity"], target: 1) {
        material.transparent = true
    }
    if transmissionEnabled {
        material.transparent = true
    }

    materialXSurfaceSetTransmissionFlags(
        material,
        inputs["transmission_weight"],
        inputs["geometry_opacity"],
    )
    materialXSurfaceWarnIgnoredInputs(
        authored,
        mappedOpenPbrInputs,
        log,
        "open_pbr_surface",
        nodeName,
    )
}

/// Applies the `open_pbr_surface` mapper for a MaterialX node.
///
/// ```js
/// applyOpenPbrSurface( material, { ...node.getDefaultInputNodes(), ...node.getNodes() }, log, node.name, node.getNodes() );
/// ```
///
/// ```swift
/// applyOpenPbrSurface(nodeX, to: material)
/// ```
@MainActor
public func applyOpenPbrSurface(_ nodeX: MaterialXNode, to material: NodeMaterial) {
    let authored = materialXSurfaceAuthoredNodes(nodeX)
    let inputs = materialXSurfaceMergedInputNodes(nodeX, authored: authored)
    applyOpenPbrSurface(material, inputs, nodeX.materialX.log, nodeX.name, authored)
}

/// Applies the `displacement` mapper to a node material.
///
/// ```js
/// applyDisplacement( material, inputs, log, nodeName, authored, inputTypes );
/// ```
///
/// ```swift
/// applyDisplacement(material, inputs, log, nodeName, authored, inputTypes)
/// ```
@MainActor
public func applyDisplacement(
    _ material: NodeMaterial,
    _ inputs: [String: Node],
    _ log: MaterialXLog,
    _ nodeName: String?,
    _ authored: [String: Node],
    _ inputTypes: [String: String] = [:],
) {
    guard let displacementNode = inputs["displacement"],
        materialXSurfaceIsEffectivelyZero(displacementNode) == false
    else {
        return
    }

    let scaleNode = inputs["scale"] ?? float(1)
    let offsetNode: Node
    if inputTypes["displacement"] == "vector3" {
        let vector = vec3(displacementNode).mul(scaleNode)
        offsetNode = MaterialXDisplacementOffsetNode(vector: vector)
    } else {
        offsetNode = normalLocal().normalize().mul(
            float(displacementNode).mul(scaleNode)
        )
    }

    material.positionNode = positionLocal().add(offsetNode)
}

/// Applies the `displacement` mapper for a MaterialX node.
///
/// ```js
/// applyDisplacement( material, { ...node.getDefaultInputNodes(), ...node.getNodes() }, log, node.name, node.getNodes(), node.getInputTypes() );
/// ```
///
/// ```swift
/// applyDisplacement(nodeX, to: material)
/// ```
@MainActor
public func applyDisplacement(_ nodeX: MaterialXNode, to material: NodeMaterial) {
    let authored = materialXSurfaceAuthoredNodes(nodeX)
    let inputs = materialXSurfaceMergedInputNodes(nodeX, authored: authored)
    applyDisplacement(
        material,
        inputs,
        nodeX.materialX.log,
        nodeX.name,
        authored,
        materialXSurfaceInputTypes(nodeX),
    )
}

/// Applies the `surface_unlit` mapper to a node material.
///
/// ```js
/// applySurfaceUnlit( material, inputs, log, nodeName, authored );
/// ```
///
/// ```swift
/// applySurfaceUnlit(material, inputs, log, nodeName, authored)
/// ```
@MainActor
public func applySurfaceUnlit(
    _ material: NodeMaterial,
    _ inputs: [String: Node],
    _ log: MaterialXLog,
    _ nodeName: String?,
    _ authored: [String: Node],
) {
    let emission = inputs["emission"] ?? float(1)
    let emissionColor = materialXSurfaceInput(inputs, "emission_color", color(1, 1, 1))
    let opacity = inputs["opacity"] ?? float(1)

    material.colorNode = emissionColor.mul(emission).mul(opacity)

    if materialXSurfaceIsMeaningfulNode(inputs["opacity"], target: 1)
        || materialXSurfaceIsEnabledWeightNode(inputs["transmission"])
    {
        let transmission = inputs["transmission"] ?? float(0)
        let transmissionColor = materialXSurfaceInput(inputs, "transmission_color", color(1, 1, 1))
        let transparency = mix(
            vec3(1, 1, 1),
            transmissionColor.mul(transmission),
            opacity,
        )
        material.opacityNode = float(1).sub(
            transparency.dot(vec3(1.0 / 3.0, 1.0 / 3.0, 1.0 / 3.0))
        )
        material.transparent = true
        material.blending = CustomBlending
        material.blendEquation = AddEquation
        material.blendSrc = OneFactor
        material.blendDst = OneMinusSrcAlphaFactor
    }

    materialXSurfaceWarnIgnoredInputs(
        authored,
        mappedSurfaceUnlitInputs,
        log,
        "surface_unlit",
        nodeName,
    )
}

/// Applies the `surface_unlit` mapper for a MaterialX node.
///
/// ```js
/// applySurfaceUnlit( material, { ...node.getDefaultInputNodes(), ...node.getNodes() }, log, node.name, node.getNodes() );
/// ```
///
/// ```swift
/// applySurfaceUnlit(nodeX, to: material)
/// ```
@MainActor
public func applySurfaceUnlit(_ nodeX: MaterialXNode, to material: NodeMaterial) {
    let authored = materialXSurfaceAuthoredNodes(nodeX)
    let inputs = materialXSurfaceMergedInputNodes(nodeX, authored: authored)
    applySurfaceUnlit(material, inputs, nodeX.materialX.log, nodeX.name, authored)
}

// MARK: - Registry

/// A surface mapper function that accepts input names and nodes.
public typealias MaterialXSurfaceApply =
    @MainActor (
        _ material: NodeMaterial,
        _ inputs: [String: Node],
        _ log: MaterialXLog,
        _ nodeName: String?,
        _ authored: [String: Node]
    ) -> Void

/// A registered surface category and its mapper.
@MainActor
public struct MaterialXSurfaceMapper {
    /// The MaterialX surface category name.
    public let category: String
    private let applyWithInputTypes:
        @MainActor (
            NodeMaterial,
            [String: Node],
            MaterialXLog,
            String?,
            [String: Node],
            [String: String]
        ) -> Void

    init(
        category: String,
        apply:
            @escaping @MainActor (
                NodeMaterial,
                [String: Node],
                MaterialXLog,
                String?,
                [String: Node],
                [String: String]
            ) -> Void,
    ) {
        self.category = category
        applyWithInputTypes = apply
    }

    /// Applies this mapper to a material.
    ///
    /// ```js
    /// surfaceMapper.apply( material, inputs, log, nodeName, authored, inputTypes );
    /// ```
    ///
    /// ```swift
    /// surfaceMapper.apply(material, inputs, log, nodeName, authored, inputTypes)
    /// ```
    @MainActor
    public func apply(
        _ material: NodeMaterial,
        _ inputs: [String: Node],
        _ log: MaterialXLog,
        _ nodeName: String?,
        _ authored: [String: Node],
        _ inputTypes: [String: String] = [:],
    ) {
        applyWithInputTypes(material, inputs, log, nodeName, authored, inputTypes)
    }
}

/// Surface mapper functions keyed by MaterialX surface category.
@MainActor
public let MaterialXSurfaceMappings: [String: MaterialXSurfaceApply] = [
    "surface_unlit": applySurfaceUnlit,
    "standard_surface": applyStandardSurface,
    "gltf_pbr": applyGltfPbrSurface,
    "open_pbr_surface": applyOpenPbrSurface,
    "displacement": { material, inputs, log, nodeName, authored in
        applyDisplacement(material, inputs, log, nodeName, authored)
    },
]

/// Surface mapper registry keyed by MaterialX surface category.
@MainActor
public let surfaceMapperRegistry: [String: MaterialXSurfaceMapper] = {
    var registry: [String: MaterialXSurfaceMapper] = [:]
    registry.reserveCapacity(materialXSurfaceCategoryOrder.count)
    for category in materialXSurfaceCategoryOrder {
        guard let mapping = MaterialXSurfaceMappings[category] else { continue }
        registry[category] = MaterialXSurfaceMapper(category: category) {
            material,
            inputs,
            log,
            nodeName,
            authored,
            inputTypes in
            if category == "displacement" {
                applyDisplacement(material, inputs, log, nodeName, authored, inputTypes)
            } else {
                mapping(material, inputs, log, nodeName, authored)
            }
        }
    }
    return registry
}()

/// Returns the surface mapper registered for a category.
///
/// ```js
/// const mapper = getSurfaceMapper( category );
/// ```
///
/// ```swift
/// let mapper = getSurfaceMapper(category)
/// ```
@MainActor
public func getSurfaceMapper(_ category: String) -> MaterialXSurfaceMapper? {
    surfaceMapperRegistry[category]
}

/// Returns the supported surface categories in registration order.
///
/// ```js
/// const categories = getSupportedSurfaceCategories();
/// ```
///
/// ```swift
/// let categories = getSupportedSurfaceCategories()
/// ```
public func getSupportedSurfaceCategories() -> [String] {
    materialXSurfaceCategoryOrder
}
