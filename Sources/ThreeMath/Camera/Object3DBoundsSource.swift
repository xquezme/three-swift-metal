/// A scene-graph object that supplies bounds and geometry data to `Box3` and `Frustum`.
///
/// The concrete `Object3D` and its renderable subclasses conform to this protocol; the math module stays independent of the scene graph.
///
/// ```js
/// const box = new THREE.Box3().setFromObject( mesh );
/// ```
///
/// ```swift
/// let box = Box3().setFromObject(mesh)
/// ```
public protocol Object3DBoundsSource {
    /// The object's world matrix.
    var matrixWorld: Matrix4 { get }

    /// Whether the object is a mesh with per-vertex positions.
    var boundsIsMesh: Bool { get }

    /// Whether the object is an instanced mesh.
    var boundsIsInstancedMesh: Bool { get }

    /// Whether the object is a batched mesh.
    var boundsIsBatchedMesh: Bool { get }

    /// The object's children, exposed as bounds sources.
    var boundsChildren: [any Object3DBoundsSource] { get }

    /// The object-level bounding box, if the object caches one.
    var boundsBoundingBox: Box3? { get }

    /// The geometry-level bounding box, if the object has geometry.
    var boundsGeometryBoundingBox: Box3? { get }

    /// The object-level bounding sphere, if the object caches one.
    var boundsBoundingSphere: Sphere? { get }

    /// The geometry-level bounding sphere, if the object has geometry.
    var boundsGeometryBoundingSphere: Sphere? { get }

    /// The 3D position attribute of the object's geometry, if present.
    var boundsPositionAttribute: (any BufferAttributeReadable)? { get }

    /// Updates the object's world matrix.
    func updateBoundsWorldMatrix(_ updateParents: Bool, _ updateChildren: Bool)

    /// Reads a vertex position from the object's geometry.
    @discardableResult
    func boundsVertexPosition(_ index: Int, _ target: inout Vector3) -> Vector3
}

extension Object3DBoundsSource {
    public var boundsIsMesh: Bool { false }
    public var boundsIsInstancedMesh: Bool { false }
    public var boundsIsBatchedMesh: Bool { false }
    public var boundsChildren: [any Object3DBoundsSource] { [] }
    public var boundsBoundingBox: Box3? { nil }
    public var boundsGeometryBoundingBox: Box3? { nil }
    public var boundsBoundingSphere: Sphere? { nil }
    public var boundsGeometryBoundingSphere: Sphere? { nil }
    public var boundsPositionAttribute: (any BufferAttributeReadable)? { nil }

    public func updateBoundsWorldMatrix(_ updateParents: Bool, _ updateChildren: Bool) {}

    @discardableResult
    public func boundsVertexPosition(_ index: Int, _ target: inout Vector3) -> Vector3 {
        if let positionAttribute = boundsPositionAttribute {
            target.fromBufferAttribute(positionAttribute, index)
        }
        return target
    }
}
