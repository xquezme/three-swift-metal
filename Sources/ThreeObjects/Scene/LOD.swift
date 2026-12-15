import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath

/// A component that switches between levels of detail based on distance.
///
/// ```js
/// const lod = new THREE.LOD();
/// const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
/// for ( let i = 0; i < 3; i ++ ) {
///   const mesh = new THREE.Mesh( new THREE.IcosahedronGeometry( 10, 3 - i ), material );
///   lod.addLevel( mesh, i * 75 );
/// }
/// scene.add( lod );
/// ```
///
/// ```swift
/// let lod = LOD()
/// let material = MeshBasicMaterial(parameters: .init(color: 0xffff00))
/// for i in 0..<3 {
///     let mesh = Mesh(IcosahedronGeometry(10, 3 - i), material)
///     lod.addLevel(mesh, CGFloat(i * 75))
/// }
/// scene.add(lod)
/// ```
@MainActor
@ThreeFlag("isLOD")
open class LOD: Object3D {
    /// A single level of detail entry.
    @ThreeMemberwiseInit
    public struct Level {
        /// The object rendered at this level.
        public var object: Object3D

        /// The minimum distance at which this level is used.
        public var distance: CGFloat

        /// The hysteresis fraction used to avoid flicker at the boundary.
        @ThreeInit(default: 0)
        public var hysteresis: CGFloat
    }

    private var _currentLevel: Int = 0

    /// The levels of detail, sorted by distance.
    public var levels: [Level] = []

    /// Whether the renderer updates the LOD automatically each frame.
    public var autoUpdate: Bool = true

    public required init() {
        super.init()
        type = "LOD"
    }

    /// Adds an object that is displayed at the given distance and beyond.
    @discardableResult
    public func addLevel(_ object: Object3D, _ distance: CGFloat = 0, _ hysteresis: CGFloat = 0) -> Self {
        let distance = abs(distance)
        var index = 0
        while index < levels.count && distance >= levels[index].distance {
            index += 1
        }
        levels.insert(Level(object: object, distance: distance, hysteresis: hysteresis), at: index)
        add(object)
        return self
    }

    /// Removes the level with the given distance and returns whether it was removed.
    @discardableResult
    public func removeLevel(_ distance: CGFloat) -> Bool {
        guard let index = levels.firstIndex(where: { $0.distance == distance }) else {
            return false
        }
        let removed = levels.remove(at: index)
        remove(removed.object)
        return true
    }

    /// Returns the currently active level index.
    public func getCurrentLevel() -> Int {
        _currentLevel
    }

    /// Returns the object for the given distance, or `nil` when no levels exist.
    public func getObjectForDistance(_ distance: CGFloat) -> Object3D? {
        guard !levels.isEmpty else { return nil }
        var i = 1
        while i < levels.count {
            var levelDistance = levels[i].distance
            if levels[i].object.visible {
                levelDistance -= levelDistance * levels[i].hysteresis
            }
            if distance < levelDistance {
                break
            }
            i += 1
        }
        return levels[i - 1].object
    }

    open override func raycast(
        _ raycaster: Raycaster,
        _ intersects: inout [Raycaster.Intersection],
    ) -> Bool {
        guard !levels.isEmpty else { return true }
        var position = Vector3()
        position.setFromMatrixPosition(matrixWorld)
        let distance = raycaster.ray.origin.distanceTo(position)
        if let object = getObjectForDistance(distance) {
            object.raycast(raycaster, &intersects)
        }
        return true
    }

    /// Updates the visible level for the given camera.
    public func update(_ camera: Camera) {
        guard levels.count > 1 else { return }
        var cameraPosition = Vector3()
        cameraPosition.setFromMatrixPosition(camera.matrixWorld)
        var objectPosition = Vector3()
        objectPosition.setFromMatrixPosition(matrixWorld)
        let zoom: CGFloat
        if let perspective = camera as? PerspectiveCamera {
            zoom = perspective.zoom
        } else if let orthographic = camera as? OrthographicCamera {
            zoom = orthographic.zoom
        } else {
            zoom = 1
        }
        let distance = cameraPosition.distanceTo(objectPosition) / zoom

        levels[0].object.visible = true

        var i = 1
        while i < levels.count {
            var levelDistance = levels[i].distance
            if levels[i].object.visible {
                levelDistance -= levelDistance * levels[i].hysteresis
            }
            if distance >= levelDistance {
                levels[i - 1].object.visible = false
                levels[i].object.visible = true
                i += 1
            } else {
                break
            }
        }
        _currentLevel = i - 1

        while i < levels.count {
            levels[i].object.visible = false
            i += 1
        }
    }

    @discardableResult
    open override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: false)
        if let source = source as? LOD {
            for level in source.levels {
                addLevel(level.object.clone(), level.distance, level.hysteresis)
            }
            autoUpdate = source.autoUpdate
        }
        return self
    }

    open override func toJSON() -> [String: Any] {
        var meta: [String: Any] = [:]
        return addingObjectJSONMetadata(toJSON(&meta))
    }

    open override func toJSON(_ meta: inout [String: Any]) -> [String: Any] {
        var data = super.toJSON(&meta)
        if var object = data["object"] as? [String: Any] {
            object["autoUpdate"] = autoUpdate
            object["levels"] = levels.map { level in
                [
                    "object": level.object.uuid,
                    "distance": level.distance,
                    "hysteresis": level.hysteresis,
                ] as [String: Any]
            }
            data["object"] = object
        }
        return data
    }
}
