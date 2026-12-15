import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeObjects
import simd

/// Lighting state gathered from a scene for one frame.
struct CollectedLights: Sendable {
    var uniforms: ThreeLightingUniforms

    var directionalCount: Int { Int(uniforms.counts.x) }
    var pointCount: Int { Int(uniforms.counts.y) }
    var spotCount: Int { Int(uniforms.counts.z) }
    var hemisphereCount: Int { Int(uniforms.counts.w) }

    /// Shader defines mirroring the Three.js `NUM_*_LIGHTS` program flags.
    var defines: [String: String] {
        [
            "NUM_DIR_LIGHTS": String(directionalCount),
            "NUM_POINT_LIGHTS": String(pointCount),
            "NUM_SPOT_LIGHTS": String(spotCount),
            "NUM_HEMI_LIGHTS": String(hemisphereCount),
        ]
    }
}

/// Visible directional, point, and spot light instances matching the collected uniform slots.
@MainActor
struct CollectedLightSources {
    var lights: CollectedLights
    var directionalLights: [DirectionalLight]
    var pointLights: [PointLight]
    var spotLights: [SpotLight]
    var sunLights: [SunLight]
}

/// Traverses a scene for visible lights and packs them into fixed-size view-space uniforms.
enum LightCollector {
    @MainActor
    static func collect(scene: Scene, camera: Camera) -> CollectedLights {
        collectSources(scene: scene, camera: camera).lights
    }

    @MainActor
    static func collectSources(scene: Scene, camera: Camera) -> CollectedLightSources {
        let viewMatrix = camera.matrixWorldInverse
        var ambient = SIMD3<Double>(repeating: 0)
        var directional: [ThreeDirectionalLightUniform] = []
        var point: [ThreePointLightUniform] = []
        var spot: [ThreeSpotLightUniform] = []
        var hemisphere: [ThreeHemisphereLightUniform] = []
        var directionalLights: [DirectionalLight] = []
        var pointLights: [PointLight] = []
        var spotLights: [SpotLight] = []
        var sunLights: [SunLight] = []

        func visit(_ object: Object3D) {
            guard object.visible else { return }
            if object.layers.test(camera.layers) {
                if let light = object as? AmbientLight {
                    ambient += linearColor(light.color, light.intensity)
                } else if let light = object as? HemisphereLight {
                    if hemisphere.count < LightLimits.hemisphere {
                        var worldPosition = Vector3()
                        light.getWorldPosition(&worldPosition)
                        var direction = worldPosition
                        direction.transformDirection(viewMatrix)
                        hemisphere.append(
                            ThreeHemisphereLightUniform(
                                direction: SIMD4<Double>(
                                    CGFloat(direction.x),
                                    CGFloat(direction.y),
                                    CGFloat(direction.z),
                                    0,
                                ),
                                skyColor: SIMD4<Double>(linearColor(light.color, light.intensity), 0),
                                groundColor: SIMD4<Double>(linearColor(light.groundColor, light.intensity), 0),
                            )
                        )
                    }
                } else if let light = object as? DirectionalLight {
                    if directional.count < LightLimits.directional {
                        let direction = lightDirection(
                            light: light,
                            target: light.target,
                            viewMatrix: viewMatrix,
                        )
                        directional.append(
                            ThreeDirectionalLightUniform(
                                direction: SIMD4<Double>(
                                    CGFloat(direction.x),
                                    CGFloat(direction.y),
                                    CGFloat(direction.z),
                                    0,
                                ),
                                color: SIMD4<Double>(linearColor(light.color, light.intensity), 0),
                            )
                        )
                        directionalLights.append(light)
                    }
                } else if let light = object as? SunLight {
                    sunLights.append(light)
                } else if let light = object as? PointLight {
                    if point.count < LightLimits.point {
                        let position = viewPosition(light, viewMatrix: viewMatrix)
                        point.append(
                            ThreePointLightUniform(
                                positionDistance: SIMD4<Double>(
                                    CGFloat(position.x),
                                    CGFloat(position.y),
                                    CGFloat(position.z),
                                    CGFloat(light.distance),
                                ),
                                colorDecay: SIMD4<Double>(
                                    linearColor(light.color, light.intensity),
                                    CGFloat(light.decay),
                                ),
                            )
                        )
                        pointLights.append(light)
                    }
                } else if let light = object as? SpotLight {
                    if spot.count < LightLimits.spot {
                        let position = viewPosition(light, viewMatrix: viewMatrix)
                        let direction = lightDirection(
                            light: light,
                            target: light.target,
                            viewMatrix: viewMatrix,
                        )
                        spot.append(
                            ThreeSpotLightUniform(
                                positionDistance: SIMD4<Double>(
                                    CGFloat(position.x),
                                    CGFloat(position.y),
                                    CGFloat(position.z),
                                    CGFloat(light.distance),
                                ),
                                colorDecay: SIMD4<Double>(
                                    linearColor(light.color, light.intensity),
                                    CGFloat(light.decay),
                                ),
                                directionConeCos: SIMD4<Double>(
                                    CGFloat(direction.x),
                                    CGFloat(direction.y),
                                    CGFloat(direction.z),
                                    CGFloat(cos(light.angle)),
                                ),
                                penumbraCos: SIMD4<Double>(
                                    CGFloat(cos(light.angle * (1 - light.penumbra))),
                                    0,
                                    0,
                                    0,
                                ),
                            )
                        )
                        spotLights.append(light)
                    }
                }
            }
            for child in object.children {
                visit(child)
            }
        }

        visit(scene)
        // LightProbe and RectAreaLight are intentionally skipped for now.

        var uniforms = ThreeLightingUniforms()
        uniforms.ambient = SIMD4<Double>(ambient, 0)
        uniforms.counts = SIMD4<UInt32>(
            UInt32(directional.count),
            UInt32(point.count),
            UInt32(spot.count),
            UInt32(hemisphere.count),
        )
        uniforms.setDirectional(directional)
        uniforms.setPoint(point)
        uniforms.setSpot(spot)
        uniforms.setHemisphere(hemisphere)
        return CollectedLightSources(
            lights: CollectedLights(uniforms: uniforms),
            directionalLights: directionalLights,
            pointLights: pointLights,
            spotLights: spotLights,
            sunLights: sunLights,
        )
    }

    @MainActor
    private static func linearColor(_ color: Color, _ intensity: CGFloat) -> SIMD3<Double> {
        SIMD3<Double>(CGFloat(color.r), CGFloat(color.g), CGFloat(color.b)) * CGFloat(intensity)
    }

    @MainActor
    private static func viewPosition(_ light: Light, viewMatrix: Matrix4) -> Vector3 {
        var position = Vector3()
        light.getWorldPosition(&position)
        position.applyMatrix4(viewMatrix)
        return position
    }

    @MainActor
    private static func lightDirection(light: Light, target: Object3D, viewMatrix: Matrix4) -> Vector3 {
        var worldPosition = Vector3()
        light.getWorldPosition(&worldPosition)
        var targetPosition = Vector3()
        target.getWorldPosition(&targetPosition)
        var direction = worldPosition
        direction.sub(targetPosition)
        direction.normalize()
        direction.transformDirection(viewMatrix)
        return direction
    }
}
