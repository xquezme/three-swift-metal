import CoreGraphics
import Foundation
import ThreeMacros
import ThreeMath

/// A camera usable by `Raycaster.setFromCamera(_:_:)`.
///
/// ```js
/// raycaster.setFromCamera( pointer, camera );
/// ```
///
/// ```swift
/// raycaster.setFromCamera(pointer, camera)
/// ```
@MainActor
public protocol RaycasterCamera: CameraMatrixSource {
    var isPerspectiveCamera: Bool { get }
    var isOrthographicCamera: Bool { get }
    var type: String { get }
}

/// A controller usable by `Raycaster.setFromXRController(_:)`.
///
/// ```js
/// raycaster.setFromXRController( controller );
/// ```
///
/// ```swift
/// raycaster.setFromXRController(controller)
/// ```
@MainActor
public protocol RaycasterXRController {
    var matrixWorld: Matrix4 { get }
}

/// A face payload attached to a raycast intersection.
///
/// ```js
/// intersection.face = { a: 0, b: 1, c: 2 };
/// ```
///
/// ```swift
/// intersection.face = face
/// ```
public protocol RaycastFace: Sendable {}

/// A helper for raycasting against scene objects.
///
/// ```js
/// const raycaster = new THREE.Raycaster( origin, direction, 0, Infinity );
/// const hits = raycaster.intersectObjects( objects );
/// ```
///
/// ```swift
/// let raycaster = Raycaster(Vector3(), Vector3(0, 0, -1), 0, .infinity)
/// let hits = raycaster.intersectObjects(objects)
/// ```
@MainActor
public final class Raycaster {
    /// The intersection information returned by raycast methods.
    ///
    /// ```js
    /// const hit = intersections[ 0 ];
    /// console.log( hit.distance, hit.object );
    /// ```
    ///
    /// ```swift
    /// let hit = intersections[0]
    /// print(hit.distance, hit.object as Any)
    /// ```
    public struct Intersection: Sendable {
        /// The distance from the ray origin to the intersection point.
        public var distance: CGFloat

        /// The distance to the nearest point on the ray, when provided.
        public var distanceToRay: CGFloat?

        /// The intersection point in world coordinates.
        public var point: Vector3

        /// The intersected face, when provided.
        public var face: (any RaycastFace)?

        /// The index of the intersected face, when provided.
        public var faceIndex: Int?

        /// The object that was intersected.
        public var object: Object3D?

        /// The first UV coordinate at the intersection point.
        public var uv: Vector2?

        /// The second UV coordinate at the intersection point.
        public var uv1: Vector2?

        /// The interpolated normal at the intersection point.
        public var normal: Vector3?

        /// The barycentric coordinates of the intersection point, when provided.
        public var barycoord: Vector3?

        /// The vertex or segment index of the intersection, when provided.
        public var index: Int?

        /// The instance index for instanced objects.
        public var instanceId: Int?

        /// The batch index for batched objects.
        public var batchId: Int?

        public init(
            distance: CGFloat = 0,
            point: Vector3 = Vector3(),
            object: Object3D? = nil,
        ) {
            self.distance = distance
            self.point = point
            self.object = object
        }
    }

    /// Configuration for raycasting different object types.
    ///
    /// ```js
    /// raycaster.params.Points.threshold = 0.5;
    /// ```
    ///
    /// ```swift
    /// raycaster.params.Points.threshold = 0.5
    /// ```
    public struct Params: Sendable {
        public struct Empty: Sendable {
            public init() {}
        }

        @ThreeMemberwiseInit
        public struct Threshold: Sendable {
            @ThreeInit(default: 1)
            public var threshold: CGFloat
        }

        public var Mesh = Empty()
        public var Line = Threshold(threshold: 1)
        public var LOD = Empty()
        public var Points = Threshold(threshold: 1)
        public var Sprite = Empty()

        public init() {}
    }

    /// The ray used for raycasting.
    public var ray: Ray

    /// All results returned are further away than `near`.
    public var near: CGFloat

    /// All results returned are closer than `far`.
    public var far: CGFloat

    /// The camera used for view-dependent raycasting.
    public var camera: (any RaycasterCamera)?

    /// Layers used to filter objects during intersection tests.
    public var layers: Layers = Layers()

    /// Parameters configuring raycasting for different object types.
    public var params: Params = Params()

    public init(
        _ origin: Vector3 = Vector3(),
        _ direction: Vector3 = Vector3(0, 0, -1),
        _ near: CGFloat = 0,
        _ far: CGFloat = .infinity,
    ) {
        ray = Ray(origin, direction)
        self.near = near
        self.far = far
    }

    /// Updates the ray origin and direction.
    public func set(_ origin: Vector3, _ direction: Vector3) {
        ray.set(origin, direction)
    }

    /// Computes a ray from normalized device coordinates and a camera.
    public func setFromCamera(_ coords: Vector2, _ camera: any RaycasterCamera) {
        if camera.isPerspectiveCamera {
            var origin = Vector3()
            origin.setFromMatrixPosition(camera.matrixWorld)
            ray.origin = origin

            var direction = Vector3(coords.x, coords.y, 0.5)
            direction.unproject(camera)
            direction.sub(origin)
            direction.normalize()
            ray.direction = direction
            self.camera = camera
        } else if camera.isOrthographicCamera {
            var origin = Vector3(coords.x, coords.y, camera.projectionMatrix.elements[14])
            origin.unproject(camera)
            ray.origin = origin

            var direction = Vector3(0, 0, -1)
            direction.transformDirection(camera.matrixWorld)
            ray.direction = direction
            self.camera = camera
        }
    }

    /// Computes a ray from an XR controller pose.
    @discardableResult
    public func setFromXRController(_ controller: any RaycasterXRController) -> Self {
        var rotation = Matrix4()
        rotation.identity()
        rotation.extractRotation(controller.matrixWorld)

        var origin = Vector3()
        origin.setFromMatrixPosition(controller.matrixWorld)
        ray.origin = origin

        var direction = Vector3(0, 0, -1)
        direction.applyMatrix4(rotation)
        ray.direction = direction
        return self
    }

    /// Intersects the ray with an object and optionally its descendants.
    public func intersectObject(
        _ object: Object3D,
        recursive: Bool = true,
        intersects: [Intersection] = [],
    ) -> [Intersection] {
        var result = intersects
        Self.intersect(object, raycaster: self, intersects: &result, recursive: recursive)
        result.sort { $0.distance < $1.distance }
        return result
    }

    /// Intersects the ray with the given objects and optionally their descendants.
    public func intersectObjects(
        _ objects: [Object3D],
        recursive: Bool = true,
        intersects: [Intersection] = [],
    ) -> [Intersection] {
        var result = intersects
        for object in objects {
            Self.intersect(object, raycaster: self, intersects: &result, recursive: recursive)
        }
        result.sort { $0.distance < $1.distance }
        return result
    }

    private static func intersect(
        _ object: Object3D,
        raycaster: Raycaster,
        intersects: inout [Intersection],
        recursive: Bool,
    ) {
        var propagate = true

        if object.layers.test(raycaster.layers) {
            propagate = object.raycast(raycaster, &intersects)
        }

        if propagate && recursive {
            for child in object.children {
                intersect(child, raycaster: raycaster, intersects: &intersects, recursive: true)
            }
        }
    }
}
