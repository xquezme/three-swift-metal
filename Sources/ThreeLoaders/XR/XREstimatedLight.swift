import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeObjects
import ThreeRenderMetal
import ThreeTextures

/// Environmental lighting estimated from an XR session.
///
/// ```js
/// const light = new XREstimatedLight( renderer );
/// scene.add( light );
/// ```
///
/// ```swift
/// let light = XREstimatedLight()
/// scene.add(light)
/// ```
@MainActor
public final class XREstimatedLight: Group {
    /// The light probe representing spherical harmonics.
    public var lightProbe: LightProbe?
    /// The primary directional light.
    public var directionalLight: DirectionalLight?
    /// The optional estimated reflection environment.
    public var environment: Texture?
    /// Whether the light estimate has started updating.
    public private(set) var estimationStarted = false
    /// Whether environment estimation was requested.
    public let environmentEstimation: Bool

    /// Creates an estimated light group.
    ///
    /// - Parameters:
    ///   - renderer: An optional renderer for API compatibility.
    ///   - environmentEstimation: Whether environment textures are requested. Defaults to `true`.
    public init(renderer: MetalRenderer? = nil, environmentEstimation: Bool = true) {
        self.environmentEstimation = environmentEstimation
        super.init()
        let probe = LightProbe()
        probe.intensity = 0
        lightProbe = probe
        add(probe)
        let directional = DirectionalLight()
        directional.intensity = 0
        directionalLight = directional
        add(directional)
    }

    /// Creates an estimated light group with defaults.
    public required convenience init() {
        self.init(renderer: nil, environmentEstimation: true)
    }

    /// Applies spherical harmonics and primary light values from an XR light estimate.
    ///
    /// - Parameters:
    ///   - sphericalHarmonics: Twenty-seven spherical harmonic coefficients in RGB order.
    ///   - primaryLightIntensity: The estimated primary light color and intensity.
    ///   - primaryLightDirection: The estimated primary light direction.
    /// - Returns: Whether the estimate was applied to an active light probe and light.
    @discardableResult
    public func updateEstimate(
        sphericalHarmonics: [CGFloat],
        primaryLightIntensity: Vector3,
        primaryLightDirection: Vector3,
    ) -> Bool {
        guard let lightProbe, let directionalLight else { return false }
        guard sphericalHarmonics.count == 27 else { return false }
        var coefficients: [Vector3] = []
        for i in stride(from: 0, to: 27, by: 3) {
            coefficients.append(Vector3(sphericalHarmonics[i], sphericalHarmonics[i + 1], sphericalHarmonics[i + 2]))
        }
        lightProbe.sh.set(coefficients)
        lightProbe.intensity = 1
        let intensityScalar = max(
            1,
            max(primaryLightIntensity.x, max(primaryLightIntensity.y, primaryLightIntensity.z)),
        )
        let color = Color(
            primaryLightIntensity.x / intensityScalar,
            primaryLightIntensity.y / intensityScalar,
            primaryLightIntensity.z / intensityScalar,
        )
        directionalLight.color.copy(color)
        directionalLight.intensity = intensityScalar
        directionalLight.position.copy(primaryLightDirection)
        if !estimationStarted {
            estimationStarted = true
            dispatchEvent("estimationstart")
        }
        return true
    }

    /// Ends an active lighting estimation sequence and dispatches `estimationend`.
    public func endEstimation() {
        guard estimationStarted else { return }
        estimationStarted = false
        dispatchEvent("estimationend")
    }

    /// Stops estimation and releases the light probe and directional light.
    public override func dispose() {
        if let lightProbe { remove(lightProbe) }
        if let directionalLight { remove(directionalLight) }
        lightProbe = nil
        directionalLight = nil
        environment = nil
        estimationStarted = false
    }
}
