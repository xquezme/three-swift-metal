import CoreGraphics
import ThreeMaterials
import ThreeMath

@MainActor
extension Material {
    /// Creates an unlit basic material.
    ///
    /// Layer: `ThreeDSL`.
    public static func basic(color: any MaterialColorConvertible = Color(0xffffff)) -> MeshBasicMaterial {
        MeshBasicMaterial(parameters: .init(color: color))
    }

    /// Creates an unlit basic material from class parameters.
    ///
    /// Layer: `ThreeDSL`.
    public static func basic(parameters: MeshBasicMaterial.Parameters) -> MeshBasicMaterial {
        MeshBasicMaterial(parameters: parameters)
    }

    /// Creates a Lambert material.
    ///
    /// Layer: `ThreeDSL`.
    public static func lambert(color: any MaterialColorConvertible = Color(0xffffff)) -> MeshLambertMaterial {
        MeshLambertMaterial(parameters: .init(color: color))
    }

    /// Creates a Phong material.
    ///
    /// Layer: `ThreeDSL`.
    public static func phong(
        color: any MaterialColorConvertible = Color(0xffffff),
        specular: any MaterialColorConvertible = Color(0x111111),
        shininess: CGFloat = 30,
    ) -> MeshPhongMaterial {
        MeshPhongMaterial(parameters: .init(color: color, specular: specular, shininess: shininess))
    }

    /// Creates a Phong material from class parameters.
    ///
    /// Layer: `ThreeDSL`.
    public static func phong(parameters: MeshPhongMaterial.Parameters) -> MeshPhongMaterial {
        MeshPhongMaterial(parameters: parameters)
    }

    /// Creates a physically based standard material.
    ///
    /// Layer: `ThreeDSL`.
    ///
    /// ```js
    /// const material = new THREE.MeshStandardMaterial( { color: 0x00ff00, roughness: 0.5 } );
    /// ```
    ///
    /// ```swift
    /// let material = Material.standard(color: 0x00ff00, roughness: 0.5)
    /// ```
    public static func standard(
        color: any MaterialColorConvertible = Color(0xffffff),
        roughness: CGFloat = 1,
        metalness: CGFloat = 0,
    ) -> MeshStandardMaterial {
        MeshStandardMaterial(parameters: .init(color: color, roughness: roughness, metalness: metalness))
    }

    /// Creates a standard material from class parameters.
    ///
    /// Layer: `ThreeDSL`.
    public static func standard(parameters: MeshStandardMaterial.Parameters) -> MeshStandardMaterial {
        MeshStandardMaterial(parameters: parameters)
    }

    /// Creates a physical material.
    ///
    /// Layer: `ThreeDSL`.
    public static func physical(
        color: any MaterialColorConvertible = Color(0xffffff),
        roughness: CGFloat = 1,
        metalness: CGFloat = 0,
        clearcoat: CGFloat = 0,
        ior: CGFloat = 1.5,
    ) -> MeshPhysicalMaterial {
        MeshPhysicalMaterial(
            parameters: .init(
                color: color,
                roughness: roughness,
                metalness: metalness,
                clearcoat: clearcoat,
                ior: ior,
            )
        )
    }

    /// Creates a physical material from class parameters.
    ///
    /// Layer: `ThreeDSL`.
    public static func physical(parameters: MeshPhysicalMaterial.Parameters) -> MeshPhysicalMaterial {
        MeshPhysicalMaterial(parameters: parameters)
    }

    /// Creates a toon material.
    ///
    /// Layer: `ThreeDSL`.
    public static func toon(color: any MaterialColorConvertible = Color(0xffffff)) -> MeshToonMaterial {
        MeshToonMaterial(parameters: .init(color: color))
    }

    /// Creates a normal material.
    ///
    /// Layer: `ThreeDSL`.
    public static func normal() -> MeshNormalMaterial {
        MeshNormalMaterial()
    }

    /// Creates a matcap material.
    ///
    /// Layer: `ThreeDSL`.
    public static func matcap(color: any MaterialColorConvertible = Color(0xffffff)) -> MeshMatcapMaterial {
        MeshMatcapMaterial(parameters: .init(color: color))
    }

    /// Creates a points material.
    ///
    /// Layer: `ThreeDSL`.
    public static func points(
        color: any MaterialColorConvertible = Color(0xffffff),
        size: CGFloat = 1,
        sizeAttenuation: Bool = true,
    ) -> PointsMaterial {
        PointsMaterial(parameters: .init(color: color, size: size, sizeAttenuation: sizeAttenuation))
    }

    /// Creates a basic line material.
    ///
    /// Layer: `ThreeDSL`.
    public static func lineBasic(
        color: any MaterialColorConvertible = Color(0xffffff),
        linewidth: CGFloat = 1,
    ) -> LineBasicMaterial {
        LineBasicMaterial(parameters: .init(color: color, linewidth: linewidth))
    }

    /// Creates a sprite material.
    ///
    /// Layer: `ThreeDSL`.
    public static func sprite(color: any MaterialColorConvertible = Color(0xffffff)) -> SpriteMaterial {
        SpriteMaterial(parameters: .init(color: color))
    }

    /// Creates a shadow material.
    ///
    /// Layer: `ThreeDSL`.
    public static func shadow(color: any MaterialColorConvertible = Color(0x000000)) -> ShadowMaterial {
        ShadowMaterial(parameters: .init(color: color))
    }

    /// Collects materials into an array using a result builder.
    ///
    /// Layer: `ThreeDSL`.
    ///
    /// ```js
    /// const materials = [
    ///   new THREE.MeshBasicMaterial( { color: 0xff0000 } ),
    ///   new THREE.MeshBasicMaterial( { color: 0x0000ff } )
    /// ];
    /// ```
    ///
    /// ```swift
    /// let materials = Material.array {
    ///     Material.basic(color: 0xff0000)
    ///     Material.basic(color: 0x0000ff)
    /// }
    /// ```
    public static func array(@MaterialArrayBuilder _ content: () -> [Material]) -> [Material] {
        content()
    }
}
