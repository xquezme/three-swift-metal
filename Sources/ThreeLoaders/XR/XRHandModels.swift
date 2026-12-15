import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

/// A hand model container added to a WebXR hand controller.
@MainActor
open class XRHandModel: Object3D {
    /// The hand controller.
    public let controller: WebXRControllerSpace
    /// The environment map assigned to the hand model.
    public var envMap: Texture?
    /// The primary mesh or root object of the hand model.
    public var mesh: Object3D?
    /// The motion controller update closure.
    public var updateHandler: (() -> Void)?

    /// Creates a hand model attached to a controller.
    public init(controller: WebXRControllerSpace) {
        self.controller = controller
        super.init()
    }

    /// Creates an empty hand model.
    public required init() {
        self.controller = WebXRControllerSpace()
        super.init()
    }

    /// Updates the world matrix and then refreshes the tracked hand mesh.
    public override func updateMatrixWorld(_ force: Bool = false) {
        super.updateMatrixWorld(force)
        updateHandler?()
    }
}

/// One of the primitive hand representations produced by ``XRHandModelFactory``.
@MainActor
public final class XRHandPrimitiveModel {
    /// The hand controller.
    public let controller: WebXRControllerSpace
    /// The hand model receiving the instanced mesh.
    public let handModel: Object3D
    /// The optional environment map.
    public var envMap: Texture?
    /// The instanced mesh with one instance per tracked joint.
    public let handMesh: InstancedMesh
    /// The joint names in hand index order.
    public let joints: [String] = [
        "wrist",
        "thumb-metacarpal",
        "thumb-phalanx-proximal",
        "thumb-phalanx-distal",
        "thumb-tip",
        "index-finger-metacarpal",
        "index-finger-phalanx-proximal",
        "index-finger-phalanx-intermediate",
        "index-finger-phalanx-distal",
        "index-finger-tip",
        "middle-finger-metacarpal",
        "middle-finger-phalanx-proximal",
        "middle-finger-phalanx-intermediate",
        "middle-finger-phalanx-distal",
        "middle-finger-tip",
        "ring-finger-metacarpal",
        "ring-finger-phalanx-proximal",
        "ring-finger-phalanx-intermediate",
        "ring-finger-phalanx-distal",
        "ring-finger-tip",
        "pinky-finger-metacarpal",
        "pinky-finger-phalanx-proximal",
        "pinky-finger-phalanx-intermediate",
        "pinky-finger-phalanx-distal",
        "pinky-finger-tip",
    ]

    /// Creates a primitive hand model.
    ///
    /// - Parameters:
    ///   - handModel: The parent hand model.
    ///   - controller: The hand controller containing joint spaces.
    ///   - path: The model path.
    ///   - handedness: The hand handedness.
    ///   - options: Primitive options. `primitive` is `"sphere"` or `"box"`.
    public init(
        handModel: Object3D,
        controller: WebXRControllerSpace,
        path: String? = nil,
        handedness: String = "none",
        options: [String: String] = [:],
    ) {
        self.controller = controller
        self.handModel = handModel
        let primitive = options["primitive"] ?? "sphere"
        let geometry: BufferGeometry = primitive == "box" ? BoxGeometry(1, 1, 1) : SphereGeometry(1, 10, 10)
        let material = MeshStandardMaterial()
        let mesh = InstancedMesh(geometry, material, 30)
        mesh.frustumCulled = false
        mesh.instanceMatrix.setUsage(DynamicDrawUsage)
        mesh.castShadow = true
        mesh.receiveShadow = true
        self.handMesh = mesh
        handModel.add(mesh)
        if let hand = handModel as? XRHandModel {
            hand.mesh = mesh
            hand.updateHandler = { [weak self] in self?.updateMesh() }
        }
    }

    /// Updates instance matrices from the tracked XR joints.
    public func updateMesh() {
        let defaultRadius: CGFloat = 0.008
        var matrix = Matrix4()
        var vector = Vector3()
        var count = 0
        for (index, name) in joints.enumerated() {
            guard let joint = controller.joints[name] as? WebXRControllerSpace, joint.visible else { continue }
            let radius = joint.jointRadius > 0 ? joint.jointRadius : defaultRadius
            vector.setScalar(radius)
            matrix.compose(joint.position, joint.quaternion, vector)
            handMesh.setMatrixAt(index, matrix)
            count += 1
        }
        handMesh.count = count
        handMesh.instanceMatrix.needsUpdate = true
    }
}

/// Hand model backed by a skinned glTF hand asset.
@MainActor
public final class XRHandMeshModel {
    /// The default generic hand profile path.
    public static let defaultProfilePath =
        "https://cdn.jsdelivr.net/npm/@webxr-input-profiles/assets@1.0/dist/profiles/generic-hand/"
    /// The hand controller.
    public let controller: WebXRControllerSpace
    /// The parent hand model.
    public let handModel: Object3D
    /// Bones of the loaded hand skeleton.
    public var bones: [Bone] = []

    /// Creates a mesh hand model and starts loading the glTF hand asset.
    public init(
        handModel: Object3D,
        controller: WebXRControllerSpace,
        path: String? = nil,
        handedness: String = "none",
        loader: GLTFLoader? = nil,
        onLoad: ((Object3D) -> Void)? = nil,
        customCache: [String: GLTF]? = nil,
    ) {
        self.controller = controller
        self.handModel = handModel
        let pathToUse = path ?? Self.defaultProfilePath
        let assetURL = "\(pathToUse)\(handedness).glb"
        let process: (GLTF) -> Void = { [weak self] gltf in
            guard let self else { return }
            let source = gltf.scene.children.first ?? gltf.scene
            let object = SkeletonUtils.clone(source)
            self.handModel.add(object)
            (self.handModel as? XRHandModel)?.mesh = object
            var skinned: SkinnedMesh?
            object.traverse { child in
                if skinned == nil, let mesh = child as? SkinnedMesh { skinned = mesh }
            }
            if let skinned {
                skinned.frustumCulled = false
                skinned.castShadow = true
                skinned.receiveShadow = true
            }
            var foundBones: [Bone] = []
            for jointName in Self.jointNames {
                if let bone = object.getObjectByName(jointName) as? Bone {
                    bone.jointName = jointName
                    foundBones.append(bone)
                }
            }
            self.bones = foundBones
            onLoad?(object)
        }
        if let cache = customCache, let cached = cache[assetURL] {
            process(cached)
        } else {
            let gltfLoader = loader ?? GLTFLoader()
            gltfLoader.setPath(pathToUse)
            gltfLoader.load(
                "\(handedness).glb",
                { gltf in
                    process(gltf)
                },
                nil,
                nil,
            )
            _ = customCache
        }
        if let hand = handModel as? XRHandModel {
            hand.updateHandler = { [weak self] in self?.updateMesh() }
        }
    }

    /// Creates a mesh hand model using existing skeleton bones.
    public init(handModel: Object3D, controller: WebXRControllerSpace, bones: [Bone]) {
        self.controller = controller
        self.handModel = handModel
        self.bones = bones
        if let hand = handModel as? XRHandModel {
            hand.updateHandler = { [weak self] in self?.updateMesh() }
        }
    }

    private static let jointNames: [String] = [
        "wrist",
        "thumb-metacarpal", "thumb-phalanx-proximal", "thumb-phalanx-distal", "thumb-tip",
        "index-finger-metacarpal", "index-finger-phalanx-proximal", "index-finger-phalanx-intermediate",
        "index-finger-phalanx-distal", "index-finger-tip",
        "middle-finger-metacarpal", "middle-finger-phalanx-proximal", "middle-finger-phalanx-intermediate",
        "middle-finger-phalanx-distal", "middle-finger-tip",
        "ring-finger-metacarpal", "ring-finger-phalanx-proximal", "ring-finger-phalanx-intermediate",
        "ring-finger-phalanx-distal", "ring-finger-tip",
        "pinky-finger-metacarpal", "pinky-finger-phalanx-proximal", "pinky-finger-phalanx-intermediate",
        "pinky-finger-phalanx-distal", "pinky-finger-tip",
    ]

    /// Updates skeleton bone transforms from the tracked XR joints.
    public func updateMesh() {
        for bone in bones {
            guard let joint = controller.joints[bone.jointName] as? WebXRControllerSpace, joint.visible else {
                continue
            }
            bone.position.copy(joint.position)
            bone.quaternion.copy(joint.quaternion)
        }
    }
}

/// Factory for WebXR hand models.
@MainActor
public final class XRHandModelFactory {
    /// The glTF loader used for mesh profiles.
    public let gltfLoader: GLTFLoader?
    /// The model repository path.
    public var path: String?
    /// The callback invoked when an asset finishes loading.
    public let onLoad: ((Object3D) -> Void)?
    /// The callback invoked when an asset finishes loading with glTF data.
    public let onLoadGLTF: ((GLTF) -> Void)?
    private var assetCache: [String: GLTF] = [:]

    /// Creates a hand model factory.
    public init(
        gltfLoader: GLTFLoader? = nil,
        onLoad: ((Object3D) -> Void)? = nil,
    ) {
        self.gltfLoader = gltfLoader
        self.onLoad = onLoad
        self.onLoadGLTF = nil
    }

    /// Sets the hand model repository path.
    @discardableResult
    public func setPath(_ path: String) -> Self {
        self.path = path
        return self
    }

    /// Creates a hand model for a controller and profile (`spheres`, `boxes`, or `mesh`).
    public func createHandModel(controller: WebXRControllerSpace, profile: String = "spheres") -> XRHandModel {
        let handModel = XRHandModel(controller: controller)
        if profile == "boxes" {
            let primitive = XRHandPrimitiveModel(
                handModel: handModel,
                controller: controller,
                path: path,
                options: ["primitive": "box"],
            )
            handModel.mesh = primitive.handMesh
        } else if profile == "mesh" {
            _ = XRHandMeshModel(
                handModel: handModel,
                controller: controller,
                path: path,
                handedness: "none",
                loader: gltfLoader,
                onLoad: onLoad,
                customCache: assetCache,
            )
        } else {
            let primitive = XRHandPrimitiveModel(
                handModel: handModel,
                controller: controller,
                path: path,
                options: ["primitive": "sphere"],
            )
            handModel.mesh = primitive.handMesh
        }
        return handModel
    }
}
