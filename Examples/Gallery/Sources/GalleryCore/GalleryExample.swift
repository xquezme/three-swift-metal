import CoreGraphics
import Foundation
import Metal
import Observation
import ThreeSwift

public enum GalleryExample: String, CaseIterable, Identifiable, Sendable {
    case animationKeyframes = "webgl_animation_keyframes"
    case effectsAscii = "webgl_effects_ascii"
    case interactiveCubes = "webgl_interactive_cubes"
    case lightsSpotlight = "webgl_lights_spotlight"
    case colladaSkinning = "webgl_loader_collada_skinning"
    case gltfIridescence = "webgl_loader_gltf_iridescence"
    case textureUltraHDR = "webgl_loader_texture_ultrahdr"
    case pointerLock = "misc_controls_pointerlock"
    case portal = "webgl_portal"
    case unrealBloom = "webgl_postprocessing_unreal_bloom"

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .animationKeyframes: return "Keyframe Animation"
        case .effectsAscii: return "ASCII Effect"
        case .interactiveCubes: return "Interactive Cubes"
        case .lightsSpotlight: return "Spotlight"
        case .colladaSkinning: return "Collada Skinning"
        case .gltfIridescence: return "Iridescence Lamp"
        case .textureUltraHDR: return "UltraHDR Texture"
        case .pointerLock: return "Pointer Lock Game"
        case .portal: return "Recursive Portal"
        case .unrealBloom: return "Unreal Bloom"
        }
    }

    public var upstreamURL: String {
        "https://threejs.org/examples/\(rawValue).html"
    }

    public var usesDSL: Bool {
        true
    }
}

public struct GalleryCameraProfile: Sendable {
    public var target: Vector3?
    public var minDistance: CGFloat
    public var maxDistance: CGFloat
    public var minPolarAngle: CGFloat
    public var maxPolarAngle: CGFloat
    public var autoRotate: Bool
    public var autoRotateSpeed: CGFloat
    public var firstPerson: Bool

    public init(
        target: Vector3? = nil,
        minDistance: CGFloat = 0.1,
        maxDistance: CGFloat = 1_000_000,
        minPolarAngle: CGFloat = 0,
        maxPolarAngle: CGFloat = CGFloat.pi,
        autoRotate: Bool = false,
        autoRotateSpeed: CGFloat = 0.2094395,
        firstPerson: Bool = false,
    ) {
        self.target = target
        self.minDistance = minDistance
        self.maxDistance = maxDistance
        self.minPolarAngle = minPolarAngle
        self.maxPolarAngle = maxPolarAngle
        self.autoRotate = autoRotate
        self.autoRotateSpeed = autoRotateSpeed
        self.firstPerson = firstPerson
    }
}

@MainActor
public struct GalleryScene {
    public var scene: Scene
    public var camera: Camera
    public var configure: ((MetalRenderer) -> Void)?
    public var animate: ((MetalRenderer, Double) -> Void)?
    public var render: ((MetalRenderer, Scene, Camera, Double) -> Void)?
    public var cameraProfile: GalleryCameraProfile

    public init(
        scene: Scene,
        camera: Camera,
        configure: ((MetalRenderer) -> Void)? = nil,
        animate: ((MetalRenderer, Double) -> Void)? = nil,
        render: ((MetalRenderer, Scene, Camera, Double) -> Void)? = nil,
        cameraProfile: GalleryCameraProfile = GalleryCameraProfile(),
    ) {
        self.scene = scene
        self.camera = camera
        self.configure = configure
        self.animate = animate
        self.render = render
        self.cameraProfile = cameraProfile
    }
}

@MainActor
@Observable
public final class GalleryModel {
    public var selected: GalleryExample = .pointerLock
    public var scene: GalleryScene?
    public var errorMessage: String?
    public var isLoaded = false
    public let controls = GalleryControls()

    @ObservationIgnored private var host: MetalRenderHost?
    @ObservationIgnored private var cache: [GalleryExample: GalleryScene] = [:]
    @ObservationIgnored private var basePosition = Vector3()
    @ObservationIgnored private var cameraTarget = Vector3()
    @ObservationIgnored private var lastFrameTime: CFTimeInterval?
    @ObservationIgnored private var elapsed: Double = 0
    @ObservationIgnored private var configuredExample: GalleryExample?
    @ObservationIgnored private var cameraProfile = GalleryCameraProfile()
    @ObservationIgnored private var metricsTask: Task<Void, Never>?
    @ObservationIgnored private var pinchBaseZoom: CGFloat?

    public init() {}

    public func attach(_ host: MetalRenderHost) {
        self.host = host
        host.scene = nil
        host.camera = nil
        host.onFrame = { [weak self] time in
            self?.renderFrame(time)
        }
        controls.rayTracingAvailable = host.renderer.device.supportsRaytracing
        host.view.eventHandler = { [weak self] event in
            guard let self else { return }
            switch event {
            case .scroll(let scroll):
                let factor = exp(-CGFloat(scroll.deltaY) * (scroll.isPrecise ? 0.01 : 0.08))
                self.controls.zoom = max(0.25, min(4, self.controls.zoom * factor))
            case .gesture(let gesture) where gesture.kind == .pinch:
                if gesture.isActive {
                    if self.pinchBaseZoom == nil {
                        self.pinchBaseZoom = self.controls.zoom
                    }
                    let base = self.pinchBaseZoom ?? self.controls.zoom
                    self.controls.zoom = max(0.25, min(4, base * CGFloat(gesture.value)))
                } else {
                    self.pinchBaseZoom = nil
                }
            default:
                break
            }
        }
        if let scene, configuredExample != selected {
            scene.configure?(host.renderer)
            configuredExample = selected
        }
    }

    public func load(_ example: GalleryExample) async {
        selected = example
        errorMessage = nil
        if let cached = cache[example] {
            scene = cached
            prepareScene(cached, example: example)
            isLoaded = true
            return
        }
        isLoaded = false
        do {
            let built = try await GalleryExamples.make(example, controls: controls)
            cache[example] = built
            scene = built
            prepareScene(built, example: example)
            isLoaded = true
        } catch {
            scene = nil
            errorMessage = error.localizedDescription
        }
    }

    private func prepareScene(_ galleryScene: GalleryScene, example: GalleryExample) {
        elapsed = 0
        lastFrameTime = nil
        cameraProfile = galleryScene.cameraProfile
        basePosition.copy(galleryScene.camera.position)
        if let explicitTarget = cameraProfile.target {
            cameraTarget.copy(explicitTarget)
        } else {
            var direction = Vector3(0, 0, -1)
            galleryScene.camera.getWorldDirection(&direction)
            if direction.lengthSq() < 0.0001 {
                direction.set(0, 0, -1)
            }
            cameraTarget.copy(basePosition)
            direction.multiplyScalar(5)
            cameraTarget.add(direction)
        }
        controls.orbitYaw = 0
        controls.orbitPitch = 0
        controls.zoom = 1
        controls.autoRotate = cameraProfile.autoRotate
        if let host, configuredExample != example {
            host.renderer.shadowMap.enabled = false
            host.renderer.toneMapping = .noToneMapping
            host.renderer.toneMappingExposure = 1
            galleryScene.configure?(host.renderer)
            configuredExample = example
        }
    }

    private func renderFrame(_ time: CFTimeInterval) {
        guard let host, let galleryScene = scene else { return }
        let delta = lastFrameTime.map { min(max(time - $0, 0), 0.1) } ?? 0
        lastFrameTime = time
        if !controls.isPaused {
            elapsed += delta * Double(max(0, controls.timeScale))
        }
        updateCamera(galleryScene.camera, host: host)
        galleryScene.animate?(host.renderer, elapsed)
        if let render = galleryScene.render {
            render(host.renderer, galleryScene.scene, galleryScene.camera, elapsed)
        } else {
            host.renderer.render(galleryScene.scene, galleryScene.camera)
        }
    }

    private func updateCamera(_ camera: Camera, host: MetalRenderHost) {
        if let perspective = camera as? PerspectiveCamera {
            let drawable = host.canvas.drawableSize
            if drawable.width > 0, drawable.height > 0 {
                let aspect = CGFloat(drawable.width / drawable.height)
                if abs(perspective.aspect - aspect) > 0.0001 {
                    perspective.aspect = aspect
                    perspective.updateProjectionMatrix()
                }
            }
        }
        if cameraProfile.firstPerson {
            camera.position.copy(basePosition)
            let yaw = controls.orbitYaw
            let pitch = max(-1.45, min(1.45, controls.orbitPitch))
            let direction = Vector3(
                -sin(yaw) * cos(pitch),
                sin(pitch),
                -cos(yaw) * cos(pitch),
            )
            var look = basePosition.clone()
            look.add(direction)
            camera.lookAt(look)
            camera.updateMatrixWorld()
            return
        }
        var offset = basePosition.clone()
        offset.sub(cameraTarget)
        let radius = max(0.001, offset.length())
        let baseYaw = atan2(offset.x, offset.z)
        let baseElevation = asin(max(-1, min(1, offset.y / radius)))
        let rotation =
            cameraProfile.autoRotate && controls.autoRotate
            ? -cameraProfile.autoRotateSpeed * CGFloat(elapsed)
            : 0
        let yaw = baseYaw + controls.orbitYaw + rotation
        let minElevation = CGFloat.pi / 2 - cameraProfile.maxPolarAngle
        let maxElevation = CGFloat.pi / 2 - cameraProfile.minPolarAngle
        let pitch = max(
            minElevation,
            min(maxElevation, baseElevation + controls.orbitPitch),
        )
        let distance = max(
            cameraProfile.minDistance,
            min(cameraProfile.maxDistance, radius * max(0.1, controls.zoom)),
        )
        camera.position.x = cameraTarget.x + distance * cos(pitch) * sin(yaw)
        camera.position.y = cameraTarget.y + distance * sin(pitch)
        camera.position.z = cameraTarget.z + distance * cos(pitch) * cos(yaw)
        camera.lookAt(cameraTarget)
        camera.updateMatrixWorld()
    }

    public func toggleCapture() {
        guard let host else { return }
        if controls.captureActive {
            host.renderer.stopCapture()
            controls.captureActive = false
            controls.statusMessage = "Capture stopped"
        } else {
            do {
                try host.renderer.startCapture()
                controls.captureActive = true
                controls.statusMessage = "GPU capture active"
            } catch {
                controls.statusMessage = error.localizedDescription
            }
        }
    }

    public func updateMetrics() {
        metricsTask?.cancel()
        guard controls.showFrameMetrics else {
            controls.frameMetricsText = ""
            return
        }
        metricsTask = Task { [weak self] in
            while !Task.isCancelled {
                guard let self, let host = self.host else { return }
                let snapshot = await host.metricsSnapshot()
                self.controls.frameMetricsText = String(
                    format: "%.1f fps · %.2f ms",
                    snapshot.framesPerSecond,
                    snapshot.averageFrameTime * 1000,
                )
                try? await Task.sleep(for: .milliseconds(500))
            }
        }
    }
}

public enum GalleryExamples {
    public static var assetRoot: URL {
        Bundle.module.resourceURL!.appendingPathComponent("Assets")
    }

    @MainActor
    public static func make(
        _ example: GalleryExample,
        controls: GalleryControls = GalleryControls(),
    ) async throws -> GalleryScene {
        switch example {
        case .animationKeyframes:
            return try await AnimationKeyframesExample.make(assetRoot: assetRoot, controls: controls)
        case .effectsAscii: return try await EffectsAsciiExample.make(assetRoot: assetRoot)
        case .interactiveCubes: return try await InteractiveCubesExample.make(assetRoot: assetRoot)
        case .lightsSpotlight: return try await LightsSpotlightExample.make(assetRoot: assetRoot, controls: controls)
        case .colladaSkinning: return try await ColladaSkinningExample.make(assetRoot: assetRoot, controls: controls)
        case .gltfIridescence: return try await GLTFIridescenceExample.make(assetRoot: assetRoot, controls: controls)
        case .textureUltraHDR: return try await TextureUltraHDRExample.make(assetRoot: assetRoot, controls: controls)
        case .pointerLock: return try await PointerLockExample.make(assetRoot: assetRoot)
        case .portal: return try await PortalExample.make(assetRoot: assetRoot)
        case .unrealBloom: return try await UnrealBloomExample.make(assetRoot: assetRoot, controls: controls)
        }
    }
}
