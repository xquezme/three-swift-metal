import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeObjects
import ThreeTextures

/// The default remote profile asset path for controller models.
public let XRControllerModelDefaultProfilesPath =
    "https://cdn.jsdelivr.net/npm/@webxr-input-profiles/assets@1.0/dist/profiles"
/// The default controller profile name.
public let XRControllerModelDefaultProfile = "generic-trigger"

/// Resolves a controller profile name and asset path.
public typealias XRControllerProfileResolver =
    @MainActor (WebXRInputSource, String) async throws -> (profile: String, assetPath: String)

/// Loads a controller model object from an asset path.
public typealias XRControllerModelLoader = @MainActor (String) async throws -> Object3D
@ThreeMemberwiseInit

/// Native motion controller state attached to a controller model.
@MainActor
public struct XRControllerMotionController {
    /// The input source that created the controller.
    public let xrInputSource: WebXRInputSource
    /// The resolved profile name.
    public let profile: String
    /// The resolved model asset path.
    public let assetPath: String
}

/// A controller model group with motion controller and environment map support.
@MainActor
public final class XRControllerModel: Group {
    /// The active motion controller, or `nil` when disconnected.
    public var motionController: XRControllerMotionController?
    /// The controller environment map.
    public var envMap: Texture?

    public required init() {
        super.init()
    }

    /// Sets the environment map on all mesh materials in the controller model.
    @discardableResult
    public func setEnvironmentMap(_ map: Texture?) -> XRControllerModel {
        if envMap === map { return self }
        envMap = map
        traverse { child in
            guard let mesh = child as? Mesh else { return }
            switch mesh.material {
            case let material as MeshLambertMaterial:
                material.envMap = map
                material.needsUpdate = true
            case let material as MeshPhongMaterial:
                material.envMap = map
                material.needsUpdate = true
            case let material as MeshStandardMaterial:
                material.envMap = map
                material.needsUpdate = true
            case let material as MeshPhysicalMaterial:
                material.envMap = map
                material.needsUpdate = true
            default: break
            }
        }
        return self
    }
}

/// Loads and manages XR controller models using native loaders.
@MainActor
public final class XRControllerModelFactory {
    /// The glTF loader used for default model loading.
    public var gltfLoader: GLTFLoader?
    /// The profile repository path.
    public var path: String = XRControllerModelDefaultProfilesPath
    /// A callback invoked when a controller model asset is loaded.
    public var onLoad: ((Object3D) -> Void)?
    /// An optional profile resolver override.
    public var profileResolver: XRControllerProfileResolver?
    /// An optional model loader override.
    public var modelLoader: XRControllerModelLoader?
    private var assetCache: [String: Object3D] = [:]

    public init(gltfLoader: GLTFLoader? = nil, onLoad: ((Object3D) -> Void)? = nil) {
        self.gltfLoader = gltfLoader
        self.onLoad = onLoad
        if self.gltfLoader == nil { self.gltfLoader = GLTFLoader() }
    }

    /// Sets the model repository path.
    @discardableResult
    public func setPath(_ path: String) -> XRControllerModelFactory {
        self.path = path
        return self
    }

    /// Creates a controller model that reacts to controller connection events.
    public func createControllerModel(controller: WebXRControllerSpace) -> XRControllerModel {
        let controllerModel = XRControllerModel()
        var scene: Object3D?
        var connectionId = 0
        controller.addEventListener("connected") { [weak self] event in
            guard let self, let inputSource = event.details["data"] as? WebXRInputSource else { return }
            guard inputSource.targetRayMode == "tracked-pointer", inputSource.hasGamepad, !inputSource.hasHand else {
                return
            }
            connectionId += 1
            let id = connectionId
            Task { @MainActor in
                do {
                    let resolved = try await self.resolveProfile(inputSource)
                    guard id == connectionId else { return }
                    controllerModel.motionController = XRControllerMotionController(
                        xrInputSource: inputSource,
                        profile: resolved.profile,
                        assetPath: resolved.assetPath,
                    )
                    let asset = try await self.loadAsset(resolved.assetPath)
                    guard id == connectionId else { return }
                    self.assetCache[resolved.assetPath] = asset
                    let cloned = asset.clone(true)
                    scene = cloned
                    controllerModel.add(cloned)
                    controllerModel.setEnvironmentMap(controllerModel.envMap)
                    self.onLoad?(cloned)
                } catch {
                    // Missing profiles or assets leave the model empty.
                }
            }
        }
        controller.addEventListener("disconnected") { [weak controllerModel] _ in
            connectionId += 1
            controllerModel?.motionController = nil
            if let scene { controllerModel?.remove(scene) }
            scene = nil
        }
        return controllerModel
    }

    private func resolveProfile(_ inputSource: WebXRInputSource) async throws -> (profile: String, assetPath: String) {
        if let resolver = profileResolver {
            return try await resolver(inputSource, path)
        }
        let profile = inputSource.profile.isEmpty ? XRControllerModelDefaultProfile : inputSource.profile
        let hand = inputSource.handedness == "none" ? "left" : inputSource.handedness
        return (profile, "\(path)/\(profile)/\(hand)/model.glb")
    }

    private func loadAsset(_ assetUrl: String) async throws -> Object3D {
        if let cached = assetCache[assetUrl] { return cached }
        if let loader = modelLoader { return try await loader(assetUrl) }
        guard let gltfLoader else { throw XRControllerModelFactoryError.missingLoader }
        let gltf = try await gltfLoader.loadAsync(assetUrl)
        return gltf.scene
    }
}

/// Errors created by `XRControllerModelFactory`.
public enum XRControllerModelFactoryError: Error, Sendable {
    /// No model loader or glTF loader is available.
    case missingLoader
}
