import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMath
import ThreeObjects
import ThreeTextures

/// An Oculus-style hand model attached to a WebXR hand controller.
///
/// ```js
/// const handModel = new OculusHandModel( controller );
/// controller.add( handModel );
/// ```
///
/// ```swift
/// let handModel = OculusHandModel(controller: controller)
/// controller.add(handModel)
/// ```
@MainActor
public final class OculusHandModel: Object3D {
    /// The touch radius around the index finger tip.
    public static let touchRadius: CGFloat = 0.01
    /// The joint name used for pointing.
    public static let pointingJoint = "index-finger-tip"

    /// The hand controller.
    public let controller: WebXRControllerSpace
    /// The skinned hand motion controller.
    public var motionController: XRHandMeshModel?
    /// The optional environment map.
    public var envMap: Texture?
    /// The glTF loader used for the hand mesh.
    public let loader: GLTFLoader?
    /// A callback executed when the hand mesh loads.
    public let onLoad: ((Object3D) -> Void)?
    /// The model repository path.
    public var path: String?
    /// The model mesh root.
    public var mesh: Object3D?
    /// The input source that created the hand model.
    public var xrInputSource: WebXRInputSource?

    /// Creates an Oculus hand model.
    ///
    /// - Parameters:
    ///   - controller: The hand controller.
    ///   - loader: An optional glTF loader.
    ///   - onLoad: A callback invoked with the loaded hand mesh.
    ///   - meshModel: An optional preconfigured mesh controller, used by tests or custom loaders.
    public init(
        controller: WebXRControllerSpace,
        loader: GLTFLoader? = nil,
        onLoad: ((Object3D) -> Void)? = nil,
        meshModel: XRHandMeshModel? = nil,
    ) {
        self.controller = controller
        self.loader = loader
        self.onLoad = onLoad
        super.init()
        if let meshModel {
            self.motionController = meshModel
            self.mesh = meshModel.handModel
        } else {
            let model = XRHandMeshModel(
                handModel: self,
                controller: controller,
                path: nil,
                handedness: controller.handedness,
                loader: loader,
                onLoad: onLoad,
                customCache: nil,
            )
            self.motionController = model
        }
    }

    /// Creates an empty hand model.
    public required init() {
        self.controller = WebXRControllerSpace()
        self.loader = nil
        self.onLoad = nil
        super.init()
    }

    /// Updates the world matrix and the skinned hand mesh.
    public override func updateMatrixWorld(_ force: Bool = false) {
        super.updateMatrixWorld(force)
        motionController?.updateMesh()
    }

    /// Returns the index finger tip position, or `nil` when it is not tracked.
    public func getPointerPosition() -> Vector3? {
        controller.joints[Self.pointingJoint]?.position
    }

    /// Returns whether the pointer sphere intersects the given object's box.
    public func intersectBoxObject(_ boxObject: Object3D) -> Bool {
        guard let position = getPointerPosition() else { return false }
        let sphere = Sphere(position, Self.touchRadius)
        var box = Box3()
        box.setFromObject(boxObject)
        return sphere.intersectsBox(box)
    }

    /// Runs press, release, and hold callbacks based on pointer intersection.
    public func checkButton(
        _ boxObject: Object3D,
        onPress: () -> Void,
        onClear: () -> Void,
        isPressed: () -> Bool,
        whilePressed: () -> Void,
    ) {
        if intersectBoxObject(boxObject) {
            onPress()
        } else {
            onClear()
        }
        if isPressed() { whilePressed() }
    }
}
