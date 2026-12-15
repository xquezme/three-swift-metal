import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath

/// A node-style sky dome backed by the ``Sky`` shader and cloud uniforms.
///
/// ```js
/// const sky = new SkyMesh();
/// scene.add( sky );
/// ```
///
/// ```swift
/// let sky = SkyMesh()
/// scene.add(sky)
/// ```
@MainActor
public final class SkyMesh: Mesh {
    /// Whether this object is a sky dome.
    public let isSky: Bool = true
    /// Whether this object is the node-style sky mesh.
    public let isSkyMesh: Bool = true

    private var shaderMaterial: ShaderMaterial { material as! ShaderMaterial }

    public required init() {
        let shaderMaterial = ShaderMaterial(
            parameters: .init(
                name: Sky.SkyShader.name,
                uniforms: Sky.SkyShader.uniforms,
                vertexShader: Sky.SkyShader.vertexShader,
                fragmentShader: Sky.SkyShader.fragmentShader,
            )
        )
        shaderMaterial.side = BackSide
        shaderMaterial.depthWrite = false
        super.init()
        geometry = BoxGeometry(1, 1, 1)
        material = shaderMaterial
        type = "SkyMesh"
    }

    /// The atmospheric turbidity.
    public var turbidity: CGFloat {
        get { shaderMaterial.uniforms["turbidity"]?.value as? CGFloat ?? 2 }
        set { shaderMaterial.uniforms["turbidity"]?.value = newValue }
    }

    /// The Rayleigh scattering coefficient.
    public var rayleigh: CGFloat {
        get { shaderMaterial.uniforms["rayleigh"]?.value as? CGFloat ?? 1 }
        set { shaderMaterial.uniforms["rayleigh"]?.value = newValue }
    }

    /// The Mie scattering coefficient.
    public var mieCoefficient: CGFloat {
        get { shaderMaterial.uniforms["mieCoefficient"]?.value as? CGFloat ?? 0.005 }
        set { shaderMaterial.uniforms["mieCoefficient"]?.value = newValue }
    }

    /// The Mie directional scattering factor.
    public var mieDirectionalG: CGFloat {
        get { shaderMaterial.uniforms["mieDirectionalG"]?.value as? CGFloat ?? 0.8 }
        set { shaderMaterial.uniforms["mieDirectionalG"]?.value = newValue }
    }

    /// The sun direction position.
    public var sunPosition: Vector3 {
        get { (shaderMaterial.uniforms["sunPosition"]?.value as? Vector3)?.clone() ?? Vector3() }
        set { shaderMaterial.uniforms["sunPosition"]?.value = newValue }
    }

    /// The cloud noise scale.
    public var cloudScale: CGFloat {
        get { shaderMaterial.uniforms["cloudScale"]?.value as? CGFloat ?? 0.0002 }
        set { shaderMaterial.uniforms["cloudScale"]?.value = newValue }
    }

    /// The cloud animation speed.
    public var cloudSpeed: CGFloat {
        get { shaderMaterial.uniforms["cloudSpeed"]?.value as? CGFloat ?? 0.00002 }
        set { shaderMaterial.uniforms["cloudSpeed"]?.value = newValue }
    }

    /// The cloud coverage threshold.
    public var cloudCoverage: CGFloat {
        get { shaderMaterial.uniforms["cloudCoverage"]?.value as? CGFloat ?? 0.4 }
        set { shaderMaterial.uniforms["cloudCoverage"]?.value = newValue }
    }

    /// The cloud density.
    public var cloudDensity: CGFloat {
        get { shaderMaterial.uniforms["cloudDensity"]?.value as? CGFloat ?? 0.4 }
        set { shaderMaterial.uniforms["cloudDensity"]?.value = newValue }
    }

    /// The cloud elevation level.
    public var cloudElevation: CGFloat {
        get { shaderMaterial.uniforms["cloudElevation"]?.value as? CGFloat ?? 0.5 }
        set { shaderMaterial.uniforms["cloudElevation"]?.value = newValue }
    }

    /// Whether the sun disc is visible.
    public var showSunDisc: CGFloat {
        get { shaderMaterial.uniforms["showSunDisc"]?.value as? CGFloat ?? 1 }
        set { shaderMaterial.uniforms["showSunDisc"]?.value = newValue }
    }
}
