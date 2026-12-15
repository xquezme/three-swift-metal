import CoreGraphics
import Foundation
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// Cascaded Shadow Maps helper for directional lights.
///
/// ```js
/// const csm = new CSM( { camera, parent, cascades: 3 } );
/// csm.update();
/// ```
///
/// ```swift
/// let csm = CSM(parameters: CSM.Options(camera: camera, parent: scene))
/// csm.update()
/// ```
@MainActor
public final class CSM {
    /// Construction parameters for cascaded shadow maps.
    public struct Options {
        public var camera: Camera
        public var parent: Object3D
        public var cascades: Int = 3
        public var maxFar: CGFloat = 100000
        public var mode: String = "practical"
        public var shadowMapSize: Int = 2048
        public var shadowBias: CGFloat = 0.000001
        public var lightDirection = Vector3(0.57735027, -0.57735027, 0.57735027)
        public var lightIntensity: CGFloat = 3
        public var lightNear: CGFloat = 1
        public var lightFar: CGFloat = 2000
        public var lightMargin: CGFloat = 200
        public var customSplitsCallback: ((Int, CGFloat, CGFloat, inout [CGFloat]) -> Void)?

        public init(camera: Camera, parent: Object3D) {
            self.camera = camera
            self.parent = parent
        }
    }

    public let camera: Camera
    public let parent: Object3D
    public let cascades: Int
    public let maxFar: CGFloat
    public let mode: String
    public let shadowMapSize: Int
    public let shadowBias: CGFloat
    public var lightDirection: Vector3
    public let lightIntensity: CGFloat
    public let lightNear: CGFloat
    public let lightFar: CGFloat
    public let lightMargin: CGFloat
    public let customSplitsCallback: ((Int, CGFloat, CGFloat, inout [CGFloat]) -> Void)?
    public var fade: Bool = false
    public let mainFrustum = CSMFrustum(data: .init(webGL: true))
    public var frustums: [CSMFrustum] = []
    public var breaks: [CGFloat] = []
    public var lights: [DirectionalLight] = []
    public var materials: [Material] = []
    public var shaders: [ObjectIdentifier: Any] = [:]
    private var lightTargets: [Object3D] = []
    private var removed = false

    public init(parameters: Options) {
        camera = parameters.camera
        parent = parameters.parent
        cascades = max(1, parameters.cascades)
        maxFar = parameters.maxFar
        mode = parameters.mode
        shadowMapSize = parameters.shadowMapSize
        shadowBias = parameters.shadowBias
        var normalizedDirection = parameters.lightDirection.clone()
        normalizedDirection.normalize()
        lightDirection = normalizedDirection
        lightIntensity = parameters.lightIntensity
        lightNear = parameters.lightNear
        lightFar = parameters.lightFar
        lightMargin = parameters.lightMargin
        customSplitsCallback = parameters.customSplitsCallback
        setupLights()
        update()
    }

    public convenience init(camera: Camera, parent: Object3D, cascades: Int = 3) {
        var options = Options(camera: camera, parent: parent)
        options.cascades = cascades
        self.init(parameters: options)
    }

    private func setupLights() {
        for _ in 0..<cascades {
            let light = DirectionalLight()
            light.intensity = lightIntensity
            light.castShadow = true
            light.shadow.mapSize = Vector2(CGFloat(shadowMapSize), CGFloat(shadowMapSize))
            light.shadow.bias = shadowBias
            if let shadowCamera = light.shadow.camera as? OrthographicCamera {
                shadowCamera.near = lightNear
                shadowCamera.far = lightFar
            }
            let target = Object3D()
            light.target = target
            parent.add(light)
            parent.add(target)
            lights.append(light)
            lightTargets.append(target)
            frustums.append(CSMFrustum(data: .init(webGL: true)))
        }
    }

    /// Updates the split breaks and shadow camera frustums from the current camera.
    public func update() {
        guard !removed else { return }
        let perspective = camera as? PerspectiveCamera
        let near = max(0.1, perspective?.near ?? 0.1)
        let far = min(maxFar, perspective?.far ?? maxFar)
        breaks = [near]
        if let callback = customSplitsCallback {
            callback(cascades, near, far, &breaks)
        } else {
            for index in 1...cascades {
                let t = CGFloat(index) / CGFloat(cascades)
                let split: CGFloat
                switch mode {
                case "uniform":
                    split = near + (far - near) * t
                case "optimized":
                    split = near * pow(far / near, t)
                default:
                    split = near * pow(far / near, t)
                }
                breaks.append(split)
            }
        }
        if breaks.count < cascades + 1 {
            let base = breaks.last ?? near
            while breaks.count < cascades + 1 {
                breaks.append(base + (far - base) * CGFloat(breaks.count) / CGFloat(cascades))
            }
        }
        breaks[0] = near
        breaks[cascades] = min(max(breaks[cascades], far), maxFar)
        mainFrustum.setFromProjectionMatrix(
            perspective?.projectionMatrix ?? camera.projectionMatrix,
            maxFar: breaks[cascades],
        )
        updateFrustums()
    }

    /// Rebuilds cascade shadow frustums and light transforms.
    public func updateFrustums() {
        guard !removed else { return }
        var direction = lightDirection.clone()
        direction.normalize()
        for index in 0..<cascades {
            let start = breaks[safe: index] ?? 0
            let end = breaks[safe: index + 1] ?? maxFar
            let frustum = frustums[index]
            let half = max((end - start) * 0.5, 1)
            let center = Vector3(0, 0, -(start + half))
            let corners = [
                Vector3(-half, -half, -start), Vector3(half, -half, -start),
                Vector3(-half, half, -start), Vector3(half, half, -start),
                Vector3(-half, -half, -end), Vector3(half, -half, -end),
                Vector3(-half, half, -end), Vector3(half, half, -end),
            ]
            for i in 0..<4 {
                frustum.vertices.near[i].copy(corners[i])
                frustum.vertices.far[i].copy(corners[i + 4])
            }
            let light = lights[index]
            var position = center.clone()
            var offset = direction.clone()
            offset.multiplyScalar(lightMargin)
            position.sub(offset)
            light.position.copy(position)
            lightTargets[index].position.copy(center)
            lightTargets[index].updateMatrixWorld()
            if let shadowCamera = light.shadow.camera as? OrthographicCamera {
                shadowCamera.near = lightNear
                shadowCamera.far = max(lightFar, lightMargin + half * 2)
                shadowCamera.updateProjectionMatrix()
                shadowCamera.updateMatrixWorld()
            }
        }
    }

    /// Registers a material for cascade shadow shader support.
    public func setupMaterial(_ material: Material) {
        if !materials.contains(where: { $0 === material }) {
            materials.append(material)
        }
        shaders[ObjectIdentifier(material)] = CSMShader.lightMaterial()
        material.needsUpdate = true
    }

    /// Removes generated lights and targets from the parent.
    public func remove() {
        for light in lights {
            parent.remove(light)
            parent.remove(light.target)
        }
        removed = true
    }

    /// Disposes generated lights and material references.
    public func dispose() {
        remove()
        lights.removeAll()
        lightTargets.removeAll()
        frustums.removeAll()
        materials.removeAll()
        shaders.removeAll()
    }
}

extension Array {
    fileprivate subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
