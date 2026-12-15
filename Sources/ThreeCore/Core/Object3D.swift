import CoreGraphics
import Foundation
import ThreeMacros
import ThreeMath

/// The base class for most objects in a 3D scene.
///
/// ```js
/// const object = new THREE.Object3D();
/// object.position.set( 1, 2, 3 );
/// object.add( new THREE.Object3D() );
/// ```
///
/// ```swift
/// let object = Object3D()
/// object.position.set(1, 2, 3)
/// object.add(Object3D())
/// ```
@MainActor
@ThreeFlag("isObject3D")
open class Object3D: EventDispatcher {
    /// The default up direction for newly created objects.
    public static var DEFAULT_UP = Vector3(0, 1, 0)

    /// The default setting for `matrixAutoUpdate` on newly created objects.
    public static var DEFAULT_MATRIX_AUTO_UPDATE = true

    /// The default setting for `matrixWorldAutoUpdate` on newly created objects.
    public static var DEFAULT_MATRIX_WORLD_AUTO_UPDATE = true

    /// The ID of the 3D object.
    public let id: Int

    /// The UUID of the 3D object.
    public var uuid: String

    /// The name of the 3D object.
    public var name: String = ""

    /// The type used for serialization and type detection.
    public var type: String = "Object3D"

    /// A reference to the parent object.
    public weak var parent: Object3D?

    /// The child objects of this instance.
    public var children: [Object3D] = []

    /// The up direction used by `lookAt`.
    public var up: Vector3

    /// The object's local position.
    public var position: Vector3 = Vector3()

    private var _rotation = Euler()
    private var _quaternion = Quaternion()

    /// The object's local rotation as Euler angles, in radians.
    public var rotation: Euler {
        get { _rotation }
        set {
            _rotation = newValue
            _quaternion.setFromEuler(_rotation, false)
        }
    }

    /// The object's local rotation as a quaternion.
    public var quaternion: Quaternion {
        get { _quaternion }
        set {
            _quaternion = newValue
            _rotation.setFromQuaternion(_quaternion, nil, false)
        }
    }

    /// The object's local scale.
    public var scale: Vector3 = Vector3(1, 1, 1)

    /// The object's model-view matrix.
    public var modelViewMatrix: Matrix4 = Matrix4()

    /// The object's normal matrix.
    public var normalMatrix: Matrix3 = Matrix3()

    /// The object's local transformation matrix.
    public var matrix: Matrix4 = Matrix4()

    /// The object's world transformation matrix.
    public var matrixWorld: Matrix4 = Matrix4()

    /// Whether the engine recomputes the local matrix each frame.
    public var matrixAutoUpdate: Bool

    /// Whether the engine recomputes the world matrix each frame.
    public var matrixWorldAutoUpdate: Bool

    /// Whether the world matrix needs recomputing.
    public var matrixWorldNeedsUpdate: Bool = false

    /// The layer membership of the 3D object.
    public var layers: Layers = Layers()

    /// Whether the object is rendered.
    public var visible: Bool = true

    /// Whether the object is rendered into shadow maps.
    public var castShadow: Bool = false

    /// Whether the object receives shadows.
    public var receiveShadow: Bool = false

    /// Whether the object participates in frustum culling.
    public var frustumCulled: Bool = true

    /// The rendering order override for this object.
    public var renderOrder: Int = 0

    /// The animation clips associated with the object.
    public var animations: [Any] = []

    /// A custom depth material used for shadows.
    public var customDepthMaterial: AnyObject?

    /// A custom distance material used for point-light shadows.
    public var customDistanceMaterial: AnyObject?

    /// Whether the object is treated as static by the renderer.
    public var `static`: Bool = false

    /// Custom data stored on the object.
    public var userData: [String: Any] = [:]

    /// The pivot point for rotation and scale transformations.
    public var pivot: Vector3?

    /// Hook used by cameras and lights to invert the `lookAt` orientation.
    open var usesInvertedLookAt: Bool { false }

    /// Whether this object is a mesh when consumed as an object bounds source.
    open var boundsIsMesh: Bool { false }

    /// Whether this object is an instanced mesh when consumed as an object bounds source.
    open var boundsIsInstancedMesh: Bool { false }

    /// Whether this object is a batched mesh when consumed as an object bounds source.
    open var boundsIsBatchedMesh: Bool { false }

    /// The children of this object exposed as object bounds sources.
    open var boundsChildren: [any Object3DBoundsSource] {
        children.map { $0 as any Object3DBoundsSource }
    }

    /// The object-level bounding box used for bounds calculations, if any.
    open var boundsBoundingBox: Box3? { nil }

    /// The geometry-level bounding box used for bounds calculations, if any.
    open var boundsGeometryBoundingBox: Box3? { nil }

    /// The object-level bounding sphere used for frustum tests, if any.
    open var boundsBoundingSphere: Sphere? { nil }

    /// The geometry-level bounding sphere used for frustum tests, if any.
    open var boundsGeometryBoundingSphere: Sphere? { nil }

    /// The position attribute used for precise bounds calculations, if any.
    open var boundsPositionAttribute: (any BufferAttributeReadable)? { nil }

    /// Updates world matrices for bounds calculations.
    open func updateBoundsWorldMatrix(_ updateParents: Bool, _ updateChildren: Bool) {
        updateWorldMatrix(updateParents, updateChildren)
    }

    /// Reads a vertex position for precise bounds calculations.
    @discardableResult
    open func boundsVertexPosition(_ index: Int, _ target: inout Vector3) -> Vector3 {
        if let attribute = boundsPositionAttribute {
            target.fromBufferAttribute(attribute, index)
        }
        return target
    }

    /// Called before the object is rendered to a shadow map.
    public var onBeforeShadow: ((Any?, Object3D, Any?, Any?, Any?, Any?, Any?) -> Void)?

    /// Called after the object is rendered to a shadow map.
    public var onAfterShadow: ((Any?, Object3D, Any?, Any?, Any?, Any?, Any?) -> Void)?

    /// Called before the object is rendered.
    public var onBeforeRender: ((Any?, Object3D?, Any?, Any?, Any?, Any?) -> Void)?

    /// Called after the object is rendered.
    public var onAfterRender: ((Any?, Object3D?, Any?, Any?, Any?, Any?) -> Void)?

    public required override init() {
        id = IDCounters.object3D.next()
        uuid = MathUtils.generateUUID()
        up = Object3D.DEFAULT_UP.clone()
        matrixAutoUpdate = Object3D.DEFAULT_MATRIX_AUTO_UPDATE
        matrixWorldAutoUpdate = Object3D.DEFAULT_MATRIX_WORLD_AUTO_UPDATE
        super.init()
    }

    /// Applies the given transformation matrix and updates position, rotation, and scale.
    public func applyMatrix4(_ matrix: Matrix4) {
        if matrixAutoUpdate { updateMatrix() }

        self.matrix.premultiply(matrix)

        var position = self.position
        var quaternion = self.quaternion
        var scale = self.scale
        self.matrix.decompose(&position, &quaternion, &scale)
        self.position = position
        self.quaternion = quaternion
        self.scale = scale

        if let pivot {
            var adjusted = Vector3()
            adjusted.copy(pivot)
            adjusted.applyMatrix4(self.matrix)
            adjusted.sub(pivot)
            self.position = adjusted
        }
    }

    /// Applies a quaternion rotation to the object.
    @discardableResult
    public func applyQuaternion(_ q: Quaternion) -> Self {
        var quaternion = self.quaternion
        quaternion.premultiply(q)
        self.quaternion = quaternion
        return self
    }

    /// Sets the rotation from an axis and angle.
    public func setRotationFromAxisAngle(_ axis: Vector3, _ angle: CGFloat) {
        var quaternion = self.quaternion
        quaternion.setFromAxisAngle(axis, angle)
        self.quaternion = quaternion
    }

    /// Sets the rotation from Euler angles.
    public func setRotationFromEuler(_ euler: Euler) {
        var quaternion = self.quaternion
        quaternion.setFromEuler(euler, true)
        self.quaternion = quaternion
    }

    /// Sets the rotation from an unscaled rotation matrix.
    public func setRotationFromMatrix(_ m: Matrix4) {
        var quaternion = self.quaternion
        quaternion.setFromRotationMatrix(m)
        self.quaternion = quaternion
    }

    /// Sets the rotation from a normalized quaternion.
    public func setRotationFromQuaternion(_ q: Quaternion) {
        quaternion = q
    }

    /// Rotates the object along an axis in local space.
    @discardableResult
    public func rotateOnAxis(_ axis: Vector3, _ angle: CGFloat) -> Self {
        var rotation = Quaternion()
        rotation.setFromAxisAngle(axis, angle)
        var quaternion = self.quaternion
        quaternion.multiply(rotation)
        self.quaternion = quaternion
        return self
    }

    /// Rotates the object along an axis in world space.
    @discardableResult
    public func rotateOnWorldAxis(_ axis: Vector3, _ angle: CGFloat) -> Self {
        var rotation = Quaternion()
        rotation.setFromAxisAngle(axis, angle)
        var quaternion = self.quaternion
        quaternion.premultiply(rotation)
        self.quaternion = quaternion
        return self
    }

    /// Rotates the object around its local X axis.
    @discardableResult
    public func rotateX(_ angle: CGFloat) -> Self {
        rotateOnAxis(Vector3(1, 0, 0), angle)
    }

    /// Rotates the object around its local Y axis.
    @discardableResult
    public func rotateY(_ angle: CGFloat) -> Self {
        rotateOnAxis(Vector3(0, 1, 0), angle)
    }

    /// Rotates the object around its local Z axis.
    @discardableResult
    public func rotateZ(_ angle: CGFloat) -> Self {
        rotateOnAxis(Vector3(0, 0, 1), angle)
    }

    /// Translates the object along an axis in local space.
    @discardableResult
    public func translateOnAxis(_ axis: Vector3, _ distance: CGFloat) -> Self {
        var translation = Vector3()
        translation.copy(axis)
        translation.applyQuaternion(quaternion)
        translation.multiplyScalar(distance)
        position.add(translation)
        return self
    }

    /// Translates the object along its local X axis.
    @discardableResult
    public func translateX(_ distance: CGFloat) -> Self {
        translateOnAxis(Vector3(1, 0, 0), distance)
    }

    /// Translates the object along its local Y axis.
    @discardableResult
    public func translateY(_ distance: CGFloat) -> Self {
        translateOnAxis(Vector3(0, 1, 0), distance)
    }

    /// Translates the object along its local Z axis.
    @discardableResult
    public func translateZ(_ distance: CGFloat) -> Self {
        translateOnAxis(Vector3(0, 0, 1), distance)
    }

    /// Converts a vector from local space to world space.
    @discardableResult
    public func localToWorld(_ vector: inout Vector3) -> Vector3 {
        updateWorldMatrix(true, false)
        return vector.applyMatrix4(matrixWorld)
    }

    /// Converts a vector from world space to local space.
    @discardableResult
    public func worldToLocal(_ vector: inout Vector3) -> Vector3 {
        updateWorldMatrix(true, false)
        var inverse = Matrix4()
        inverse.copy(matrixWorld)
        inverse.invert()
        return vector.applyMatrix4(inverse)
    }

    /// Rotates the object to face a point in world space.
    public func lookAt(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) {
        lookAt(Vector3(x, y, z))
    }

    /// Rotates the object to face a point in world space.
    public func lookAt(_ target: Vector3) {
        let parent = self.parent

        updateWorldMatrix(true, false)

        var position = Vector3()
        position.setFromMatrixPosition(matrixWorld)

        var matrix = Matrix4()
        if usesInvertedLookAt {
            matrix.lookAt(position, target, up)
        } else {
            matrix.lookAt(target, position, up)
        }

        var quaternion = Quaternion()
        quaternion.setFromRotationMatrix(matrix)

        if let parent {
            var parentRotation = Matrix4()
            parentRotation.extractRotation(parent.matrixWorld)
            var parentQuaternion = Quaternion()
            parentQuaternion.setFromRotationMatrix(parentRotation)
            parentQuaternion.invert()
            quaternion.premultiply(parentQuaternion)
        }

        self.quaternion = quaternion
    }

    /// Adds the given objects as children, removing them from any previous parent.
    @discardableResult
    public func add(_ objects: Object3D...) -> Self {
        for object in objects {
            if object === self { continue }
            object.removeFromParent()
            object.parent = self
            children.append(object)

            object.dispatchEvent("added")
            dispatchEvent("childadded", ["child": object])
        }
        return self
    }

    /// Removes the given objects from the children of this object.
    @discardableResult
    public func remove(_ objects: Object3D...) -> Self {
        for object in objects {
            if let index = children.firstIndex(where: { $0 === object }) {
                object.parent = nil
                children.remove(at: index)

                object.dispatchEvent("removed")
                dispatchEvent("childremoved", ["child": object])
            }
        }
        return self
    }

    /// Removes this object from its current parent.
    @discardableResult
    public func removeFromParent() -> Self {
        if let parent {
            parent.remove(self)
        }
        return self
    }

    /// Removes all children.
    @discardableResult
    public func clear() -> Self {
        let existing = children
        for child in existing {
            remove(child)
        }
        return self
    }

    /// Adds a child while maintaining its world transform.
    @discardableResult
    public func attach(_ object: Object3D) -> Self {
        updateWorldMatrix(true, false)

        var matrix = Matrix4()
        matrix.copy(matrixWorld)
        matrix.invert()

        if let oldParent = object.parent {
            oldParent.updateWorldMatrix(true, false)
            matrix.multiply(oldParent.matrixWorld)
        }

        object.applyMatrix4(matrix)
        object.removeFromParent()
        object.parent = self
        children.append(object)

        object.updateWorldMatrix(false, true)

        object.dispatchEvent("added")
        dispatchEvent("childadded", ["child": object])
        return self
    }

    /// Finds the first object with the given ID.
    public func getObjectById(_ id: Int) -> Object3D? {
        getObjectByProperty("id", id)
    }

    /// Finds the first object with the given name.
    public func getObjectByName(_ name: String) -> Object3D? {
        getObjectByProperty("name", name)
    }

    private func matchesProperty(_ name: String, _ value: Any) -> Bool {
        switch name {
        case "id":
            return (value as? Int) == id
        case "name":
            return (value as? String) == self.name
        case "uuid":
            return (value as? String) == uuid
        case "type":
            return (value as? String) == type
        case "visible":
            return (value as? Bool) == visible
        default:
            guard let stored = userData[name] else { return false }
            return Self.valuesEqual(stored, value)
        }
    }

    private static func valuesEqual(_ lhs: Any, _ rhs: Any) -> Bool {
        if let a = lhs as? String, let b = rhs as? String { return a == b }
        if let a = lhs as? Bool, let b = rhs as? Bool { return a == b }
        if let a = lhs as? Int, let b = rhs as? Int { return a == b }
        if let a = lhs as? CGFloat, let b = rhs as? CGFloat { return a == b }
        if let a = lhs as? Double, let b = rhs as? Double { return a == b }
        return false
    }

    /// Finds the first object matching a property value.
    public func getObjectByProperty(_ name: String, _ value: Any) -> Object3D? {
        if matchesProperty(name, value) { return self }

        for child in children {
            if let object = child.getObjectByProperty(name, value) {
                return object
            }
        }
        return nil
    }

    /// Finds all objects matching a property value.
    public func getObjectsByProperty(_ name: String, _ value: Any) -> [Object3D] {
        var result: [Object3D] = []
        collectObjectsByProperty(name, value, &result)
        return result
    }

    /// Finds all objects matching a property value, appending to the given result.
    @discardableResult
    public func getObjectsByProperty(
        _ name: String,
        _ value: Any,
        _ result: inout [Object3D],
    ) -> [Object3D] {
        collectObjectsByProperty(name, value, &result)
        return result
    }

    private func collectObjectsByProperty(_ name: String, _ value: Any, _ result: inout [Object3D]) {
        if matchesProperty(name, value) { result.append(self) }
        for child in children {
            child.collectObjectsByProperty(name, value, &result)
        }
    }

    /// Returns the object's position in world space.
    @discardableResult
    public func getWorldPosition(_ target: inout Vector3) -> Vector3 {
        updateWorldMatrix(true, false)
        return target.setFromMatrixPosition(matrixWorld)
    }

    /// Returns the object's position in world space.
    public func getWorldPosition() -> Vector3 {
        var target = Vector3()
        return getWorldPosition(&target)
    }

    /// Returns the object's rotation in world space.
    @discardableResult
    public func getWorldQuaternion(_ target: inout Quaternion) -> Quaternion {
        updateWorldMatrix(true, false)
        var position = Vector3()
        var scale = Vector3()
        matrixWorld.decompose(&position, &target, &scale)
        return target
    }

    /// Returns the object's scale in world space.
    @discardableResult
    public func getWorldScale(_ target: inout Vector3) -> Vector3 {
        updateWorldMatrix(true, false)
        var position = Vector3()
        var quaternion = Quaternion()
        matrixWorld.decompose(&position, &quaternion, &target)
        return target
    }

    /// Returns the object's look direction in world space.
    @discardableResult
    open func getWorldDirection(_ target: inout Vector3) -> Vector3 {
        updateWorldMatrix(true, false)
        let elements = matrixWorld.elements
        target.set(elements[8], elements[9], elements[10])
        return target.normalize()
    }

    /// Override point for raycasting against this object.
    ///
    /// Renderable objects append intersections to `intersects`. Return `false`
    /// to stop recursive traversal of descendants.
    @discardableResult
    open func raycast(_ raycaster: Raycaster, _ intersects: inout [Raycaster.Intersection]) -> Bool {
        true
    }

    /// Override point for frustum culling against this object.
    open func intersectsFrustum(_ frustum: Any) -> Bool {
        true
    }

    /// Executes the callback on this object and all descendants.
    public func traverse(_ callback: (Object3D) -> Void) {
        callback(self)
        for child in children {
            child.traverse(callback)
        }
    }

    /// Executes the callback on this object and all visible descendants.
    public func traverseVisible(_ callback: (Object3D) -> Void) {
        if !visible { return }
        callback(self)
        for child in children {
            child.traverseVisible(callback)
        }
    }

    /// Executes the callback on all ancestors of this object.
    public func traverseAncestors(_ callback: (Object3D) -> Void) {
        if let parent {
            callback(parent)
            parent.traverseAncestors(callback)
        }
    }

    /// Updates the local transformation matrix from position, rotation, and scale.
    public func updateMatrix() {
        matrix.compose(position, quaternion, scale)

        if let pivot {
            let px = pivot.x
            let py = pivot.y
            let pz = pivot.z
            var elements = matrix.elements
            elements[12] += px - elements[0] * px - elements[4] * py - elements[8] * pz
            elements[13] += py - elements[1] * px - elements[5] * py - elements[9] * pz
            elements[14] += pz - elements[2] * px - elements[6] * py - elements[10] * pz
            matrix.elements = elements
        }

        matrixWorldNeedsUpdate = true
    }

    /// Updates world matrices for this object and its descendants.
    open func updateMatrixWorld(_ force: Bool = false) {
        if matrixAutoUpdate { updateMatrix() }

        var force = force

        if matrixWorldNeedsUpdate || force {
            if matrixWorldAutoUpdate {
                if let parent {
                    matrixWorld.multiplyMatrices(parent.matrixWorld, matrix)
                } else {
                    matrixWorld.copy(matrix)
                }
            }
            matrixWorldNeedsUpdate = false
            force = true
        }

        for child in children {
            child.updateMatrixWorld(force)
        }
    }

    /// Updates world matrices with explicit control over ancestors and descendants.
    open func updateWorldMatrix(
        _ updateParents: Bool = false,
        _ updateChildren: Bool = false,
        force: Bool = false,
    ) {
        let parent = self.parent

        if updateParents, let parent {
            parent.updateWorldMatrix(true, false)
        }

        if matrixAutoUpdate { updateMatrix() }

        var force = force

        if matrixWorldNeedsUpdate || force {
            if matrixWorldAutoUpdate {
                if let parent {
                    matrixWorld.multiplyMatrices(parent.matrixWorld, matrix)
                } else {
                    matrixWorld.copy(matrix)
                }
            }
            matrixWorldNeedsUpdate = false
            force = true
        }

        if updateChildren {
            for child in children {
                child.updateWorldMatrix(false, true, force: force)
            }
        }
    }

    /// Serializes the object into a JSON-compatible dictionary.
    open func toJSON() -> [String: Any] {
        var meta: [String: Any] = [
            "geometries": [String: Any](),
            "materials": [String: Any](),
            "textures": [String: Any](),
            "images": [String: Any](),
            "shapes": [String: Any](),
            "skeletons": [String: Any](),
            "animations": [String: Any](),
            "nodes": [String: Any](),
        ]
        let object = serializeObject(&meta)
        return [
            "metadata": [
                "version": 4.7,
                "type": "Object",
                "generator": "Object3D.toJSON",
            ],
            "object": object,
        ]
    }

    /// Serializes the object into the given metadata context.
    open func toJSON(_ meta: inout [String: Any]) -> [String: Any] {
        ["object": serializeObject(&meta)]
    }

    private func serializeObject(_ meta: inout [String: Any]) -> [String: Any] {
        var object: [String: Any] = [:]
        object["uuid"] = uuid
        object["type"] = type
        object["name"] = name
        object["castShadow"] = castShadow
        object["receiveShadow"] = receiveShadow
        object["visible"] = visible
        object["frustumCulled"] = frustumCulled
        object["renderOrder"] = renderOrder
        object["static"] = self.static
        object["matrixAutoUpdate"] = matrixAutoUpdate

        if !userData.isEmpty { object["userData"] = userData }

        object["layers"] = Int(layers.mask)
        object["matrix"] = matrix.toArray()
        object["up"] = up.toArray()

        if let pivot { object["pivot"] = pivot.toArray() }

        if !children.isEmpty {
            object["children"] = children.map { $0.serializeObject(&meta) }
        }

        return object
    }

    /// Returns a new object with copied values from this instance.
    open func clone(_ recursive: Bool = true) -> Self {
        let cloned = Self.init()
        return cloned.copy(self, recursive: recursive)
    }

    /// Copies values from the given object to this instance.
    @discardableResult
    open func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        name = source.name
        up.copy(source.up)
        position.copy(source.position)
        rotation.order = source.rotation.order
        quaternion.copy(source.quaternion)
        scale.copy(source.scale)
        pivot = source.pivot?.clone()
        matrix.copy(source.matrix)
        matrixWorld.copy(source.matrixWorld)
        matrixAutoUpdate = source.matrixAutoUpdate
        matrixWorldAutoUpdate = source.matrixWorldAutoUpdate
        matrixWorldNeedsUpdate = source.matrixWorldNeedsUpdate
        layers = source.layers
        visible = source.visible
        castShadow = source.castShadow
        receiveShadow = source.receiveShadow
        frustumCulled = source.frustumCulled
        renderOrder = source.renderOrder
        self.static = source.static
        animations = source.animations
        userData = Self.deepCopyUserData(source.userData)

        if recursive {
            for child in source.children {
                add(child.clone())
            }
        }
        return self
    }

    private static func deepCopyUserData(_ userData: [String: Any]) -> [String: Any] {
        guard !userData.isEmpty else { return [:] }
        guard JSONSerialization.isValidJSONObject(userData),
            let data = try? JSONSerialization.data(withJSONObject: userData),
            let object = try? JSONSerialization.jsonObject(with: data),
            let dictionary = object as? [String: Any]
        else {
            return userData
        }
        return dictionary
    }

    /// Dispatches a `dispose` event for GPU resources associated with this object.
    open func dispose() {
        dispatchEvent("dispose")
    }
}

extension Object3D: @MainActor Object3DBoundsSource {}
