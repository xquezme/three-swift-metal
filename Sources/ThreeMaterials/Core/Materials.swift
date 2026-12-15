import ThreeCore

/// Registry of the built-in material types.
///
/// ```js
/// const material = new THREE.MeshBasicMaterial();
/// ```
///
/// ```swift
/// let material = Materials.create("MeshBasicMaterial")
/// ```
@MainActor
public enum Materials {
    /// The Three.js type name for each supported built-in material class.
    public static let typeNames: [String] = [
        "Material",
        "MeshBasicMaterial",
        "MeshDepthMaterial",
        "MeshDistanceMaterial",
        "MeshLambertMaterial",
        "MeshMatcapMaterial",
        "MeshNormalMaterial",
        "MeshPhongMaterial",
        "MeshPhysicalMaterial",
        "MeshStandardMaterial",
        "MeshToonMaterial",
        "PointsMaterial",
        "LineBasicMaterial",
        "LineDashedMaterial",
        "SpriteMaterial",
        "ShadowMaterial",
        "ShaderMaterial",
        "RawShaderMaterial",
    ]

    /// Creates a built-in material instance for the given Three.js type name.
    public static func create(_ type: String) -> Material? {
        switch type {
        case "Material":
            return Material()
        case "MeshBasicMaterial":
            return MeshBasicMaterial()
        case "MeshDepthMaterial":
            return MeshDepthMaterial()
        case "MeshDistanceMaterial":
            return MeshDistanceMaterial()
        case "MeshLambertMaterial":
            return MeshLambertMaterial()
        case "MeshMatcapMaterial":
            return MeshMatcapMaterial()
        case "MeshNormalMaterial":
            return MeshNormalMaterial()
        case "MeshPhongMaterial":
            return MeshPhongMaterial()
        case "MeshPhysicalMaterial":
            return MeshPhysicalMaterial()
        case "MeshStandardMaterial":
            return MeshStandardMaterial()
        case "MeshToonMaterial":
            return MeshToonMaterial()
        case "PointsMaterial":
            return PointsMaterial()
        case "LineBasicMaterial":
            return LineBasicMaterial()
        case "LineDashedMaterial":
            return LineDashedMaterial()
        case "SpriteMaterial":
            return SpriteMaterial()
        case "ShadowMaterial":
            return ShadowMaterial()
        case "ShaderMaterial":
            return ShaderMaterial()
        case "RawShaderMaterial":
            return RawShaderMaterial()
        default:
            return nil
        }
    }
}
