import Foundation
import ThreeCore
import ThreeMath
import ThreeObjects

/// Helpers for replacing sun lights with directional lights during light probing.
///
/// ```js
/// const replacements = LightProbeGridUtils.replaceSunLights( scene );
/// LightProbeGridUtils.restoreSunLights( scene, replacements );
/// ```
///
/// ```swift
/// let replacements = LightProbeGridUtils.replaceSunLights(scene)
/// LightProbeGridUtils.restoreSunLights(scene, replacements)
/// ```
@MainActor
public enum LightProbeGridUtils {
    /// A replaced sun light and its directional bake light.
    public struct Replacement {
        /// The original sun light.
        public let sunLight: SunLight
        /// The directional light used during baking.
        public let bakeLight: DirectionalLight
    }

    private static var bakeLights: [ObjectIdentifier: DirectionalLight] = [:]

    /// Replaces visible shadow-casting sun lights with fitted directional lights.
    public static func replaceSunLights(_ scene: Scene) -> [Replacement]? {
        var sunLights: [SunLight] = []
        scene.traverse { object in
            if let sun = object as? SunLight, sun.visible, sun.castShadow {
                sunLights.append(sun)
            }
        }
        if sunLights.isEmpty { return nil }
        var casterBox = Box3()
        casterBox.makeEmpty()
        scene.traverse { object in
            if let mesh = object as? Mesh, mesh.castShadow {
                var expanded = casterBox
                expanded.expandByObject(mesh)
                casterBox = expanded
            }
        }
        var casterSphere = Sphere()
        casterBox.getBoundingSphere(&casterSphere)
        let center = casterSphere.center.clone()
        let radius = max(casterSphere.radius, 1)
        var replacements: [Replacement] = []
        for sunLight in sunLights {
            let key = ObjectIdentifier(sunLight)
            let bakeLight: DirectionalLight
            if let cached = bakeLights[key] {
                bakeLight = cached
            } else {
                bakeLight = DirectionalLight()
                bakeLight.castShadow = true
                bakeLights[key] = bakeLight
            }
            bakeLight.color.copy(sunLight.color)
            bakeLight.intensity = sunLight.intensity
            bakeLight.shadow.mapSize.copy(sunLight.shadow.mapSize)
            if let shadowCamera = bakeLight.shadow.camera as? OrthographicCamera {
                shadowCamera.left = -radius
                shadowCamera.right = radius
                shadowCamera.top = radius
                shadowCamera.bottom = -radius
                shadowCamera.near = radius * 0.5
                shadowCamera.far = radius * 3.5
                shadowCamera.updateProjectionMatrix()
            }
            var sunDirection = Vector3()
            sunDirection.setFromMatrixPosition(sunLight.matrixWorld)
            sunDirection.normalize()
            bakeLight.target.position.copy(center)
            bakeLight.position.copy(center)
            bakeLight.position.addScaledVector(sunDirection, radius * 2)
            scene.add(bakeLight)
            scene.add(bakeLight.target)
            bakeLight.target.updateMatrixWorld()
            bakeLight.updateMatrixWorld()
            sunLight.visible = false
            replacements.append(Replacement(sunLight: sunLight, bakeLight: bakeLight))
        }
        return replacements
    }

    /// Restores sun lights replaced by ``replaceSunLights(_:)``.
    public static func restoreSunLights(_ scene: Scene, _ replacements: [Replacement]) {
        for replacement in replacements {
            scene.remove(replacement.bakeLight)
            scene.remove(replacement.bakeLight.target)
            replacement.sunLight.visible = true
        }
    }
}
