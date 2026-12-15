import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath

/// How a skinned mesh binds to its skeleton.
///
/// ```js
/// skinnedMesh.bindMode = THREE.AttachedBindMode;
/// ```
///
/// ```swift
/// skinnedMesh.bindMode = AttachedBindMode
/// ```
public enum BindMode: String, Sendable, Hashable {
    /// The skinned mesh shares the same world space as the skeleton.
    case attached = "attached"

    /// The skinned mesh uses its own bind matrix independently of its world transform.
    case detached = "detached"
}

/// Attached bind mode compatibility constant.
public let AttachedBindMode: BindMode = .attached

/// Detached bind mode compatibility constant.
public let DetachedBindMode: BindMode = .detached

/// A mesh deformed by a `Skeleton`.
///
/// ```js
/// const mesh = new THREE.SkinnedMesh( geometry, material );
/// mesh.bind( skeleton );
/// ```
///
/// ```swift
/// let mesh = SkinnedMesh(geometry, material)
/// mesh.bind(skeleton)
/// ```
@MainActor
@ThreeFlag("isSkinnedMesh")
open class SkinnedMesh: Mesh {
    /// The binding mode used between the mesh and its skeleton.
    public var bindMode: BindMode = AttachedBindMode

    /// The base matrix used for the bound bone transforms.
    public var bindMatrix: Matrix4 = Matrix4()

    /// The inverse of the base bind matrix.
    public var bindMatrixInverse: Matrix4 = Matrix4()

    /// The skeleton bound to this mesh.
    public var skeleton: Skeleton = Skeleton()

    /// The bounding box of the skinned mesh, computed on demand.
    public var boundingBox: Box3?

    /// The bounding sphere of the skinned mesh, computed on demand.
    public var boundingSphere: Sphere?

    public required init() {
        super.init()
        type = "SkinnedMesh"
    }

    /// Computes the bounding box of the skinned mesh.
    public func computeBoundingBox() {
        var box = boundingBox ?? Box3()
        box.makeEmpty()
        guard let position = readableGeometryAttribute(geometry, "position") else {
            boundingBox = box
            return
        }
        var vertex = Vector3()
        for index in 0..<position.count {
            getVertexPosition(index, &vertex)
            box.expandByPoint(vertex)
        }
        boundingBox = box
    }

    /// Computes the bounding sphere of the skinned mesh.
    public func computeBoundingSphere() {
        var sphere = boundingSphere ?? Sphere()
        sphere.makeEmpty()
        guard let position = readableGeometryAttribute(geometry, "position") else {
            boundingSphere = sphere
            return
        }
        var vertex = Vector3()
        for index in 0..<position.count {
            getVertexPosition(index, &vertex)
            sphere.expandByPoint(vertex)
        }
        boundingSphere = sphere
    }

    open override var boundsBoundingBox: Box3? {
        if boundingBox == nil {
            computeBoundingBox()
        }
        return boundingBox
    }

    open override var boundsBoundingSphere: Sphere? {
        if boundingSphere == nil {
            computeBoundingSphere()
        }
        return boundingSphere
    }

    open override func raycast(
        _ raycaster: Raycaster,
        _ intersects: inout [Raycaster.Intersection],
    ) -> Bool {
        let matrixWorld = matrixWorld
        if boundingSphere == nil {
            computeBoundingSphere()
        }
        guard let geometrySphere = boundingSphere else { return true }
        var sphere = geometrySphere
        sphere.applyMatrix4(matrixWorld)
        if !raycaster.ray.intersectsSphere(sphere) { return true }

        var inverseMatrix = Matrix4()
        inverseMatrix.copy(matrixWorld)
        inverseMatrix.invert()
        var ray = raycaster.ray
        ray.applyMatrix4(inverseMatrix)

        if let boundingBox, !ray.intersectsBox(boundingBox) { return true }

        computeIntersections(raycaster, &intersects, ray)
        return true
    }

    @discardableResult
    open override func getVertexPosition(_ index: Int, _ target: inout Vector3) -> Vector3 {
        super.getVertexPosition(index, &target)
        applyBoneTransform(index, &target)
        return target
    }

    /// Binds the given skeleton to the skinned mesh.
    public func bind(_ skeleton: Skeleton, _ bindMatrix: Matrix4? = nil) {
        self.skeleton = skeleton
        var matrix = bindMatrix
        if matrix == nil {
            updateMatrixWorld(true)
            skeleton.calculateInverses()
            matrix = self.matrixWorld
        }
        self.bindMatrix.copy(matrix ?? self.matrixWorld)
        self.bindMatrixInverse.copy(self.bindMatrix)
        self.bindMatrixInverse.invert()
    }

    /// Sets the skinned mesh to the bind pose.
    public func pose() {
        skeleton.pose()
    }

    /// Normalizes the skin weights stored in the geometry.
    public func normalizeSkinWeights() {
        guard let attribute = geometry.attributes["skinWeight"] else { return }
        var vector = Vector4()
        if let buffer = attribute as? BufferAttribute {
            for index in 0..<buffer.count {
                vector.fromBufferAttribute(buffer, index)
                normalizeWeightVector(&vector)
                buffer.setXYZW(index, vector.x, vector.y, vector.z, vector.w)
            }
        } else if let interleaved = attribute as? InterleavedBufferAttribute {
            for index in 0..<interleaved.count {
                vector.fromBufferAttribute(interleaved, index)
                normalizeWeightVector(&vector)
                interleaved.setXYZW(index, vector.x, vector.y, vector.z, vector.w)
            }
        }
    }

    private func normalizeWeightVector(_ vector: inout Vector4) {
        let scale = 1.0 / vector.manhattanLength()
        if scale.isFinite {
            vector.multiplyScalar(scale)
        } else {
            vector.set(1, 0, 0, 0)
        }
    }

    open override func updateMatrixWorld(_ force: Bool = false) {
        super.updateMatrixWorld(force)
        switch bindMode {
        case .attached:
            bindMatrixInverse.copy(matrixWorld)
            bindMatrixInverse.invert()
        case .detached:
            bindMatrixInverse.copy(bindMatrix)
            bindMatrixInverse.invert()
        }
    }

    /// Applies the bone transform at the given vertex index to a vector.
    @discardableResult
    public func applyBoneTransform(_ index: Int, _ target: inout Vector3) -> Vector3 {
        guard let skinIndexAttribute = readableGeometryAttribute(geometry, "skinIndex"),
            let skinWeightAttribute = readableGeometryAttribute(geometry, "skinWeight")
        else { return target }

        var skinIndex = Vector4()
        var skinWeight = Vector4()
        skinIndex.fromBufferAttribute(skinIndexAttribute, index)
        skinWeight.fromBufferAttribute(skinWeightAttribute, index)

        var baseVector = Vector4(target.x, target.y, target.z, 1)
        baseVector.applyMatrix4(bindMatrix)

        var result = Vector4(0, 0, 0, 0)
        for component in 0..<4 {
            let weight = componentValue(skinWeight, component)
            if weight != 0 {
                let boneIndex = Int(componentValue(skinIndex, component))
                guard boneIndex >= 0,
                    boneIndex < skeleton.bones.count,
                    boneIndex < skeleton.boneInverses.count
                else { continue }
                var matrix = Matrix4()
                matrix.multiplyMatrices(
                    skeleton.bones[boneIndex].matrixWorld,
                    skeleton.boneInverses[boneIndex],
                )
                var transformed = baseVector
                transformed.applyMatrix4(matrix)
                result.addScaledVector(transformed, weight)
            }
        }
        result.applyMatrix4(bindMatrixInverse)
        target.set(result.x, result.y, result.z)
        return target
    }

    /// Applies the bone transform at the given vertex index to a homogeneous vector.
    @discardableResult
    public func applyBoneTransform(_ index: Int, _ target: inout Vector4) -> Vector4 {
        guard let skinIndexAttribute = readableGeometryAttribute(geometry, "skinIndex"),
            let skinWeightAttribute = readableGeometryAttribute(geometry, "skinWeight")
        else { return target }

        var skinIndex = Vector4()
        var skinWeight = Vector4()
        skinIndex.fromBufferAttribute(skinIndexAttribute, index)
        skinWeight.fromBufferAttribute(skinWeightAttribute, index)

        var baseVector = target
        baseVector.applyMatrix4(bindMatrix)

        var result = Vector4(0, 0, 0, 0)
        for component in 0..<4 {
            let weight = componentValue(skinWeight, component)
            if weight != 0 {
                let boneIndex = Int(componentValue(skinIndex, component))
                guard boneIndex >= 0,
                    boneIndex < skeleton.bones.count,
                    boneIndex < skeleton.boneInverses.count
                else { continue }
                var matrix = Matrix4()
                matrix.multiplyMatrices(
                    skeleton.bones[boneIndex].matrixWorld,
                    skeleton.boneInverses[boneIndex],
                )
                var transformed = baseVector
                transformed.applyMatrix4(matrix)
                result.addScaledVector(transformed, weight)
            }
        }
        result.w = baseVector.w
        result.applyMatrix4(bindMatrixInverse)
        target = result
        return target
    }

    private func componentValue(_ vector: Vector4, _ component: Int) -> CGFloat {
        switch component {
        case 0: return vector.x
        case 1: return vector.y
        case 2: return vector.z
        case 3: return vector.w
        default: return 0
        }
    }

    @discardableResult
    open override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        if let source = source as? SkinnedMesh {
            bindMode = source.bindMode
            bindMatrix.copy(source.bindMatrix)
            bindMatrixInverse.copy(source.bindMatrixInverse)
            skeleton = source.skeleton
            if let box = source.boundingBox {
                boundingBox = box.clone()
            } else {
                boundingBox = nil
            }
            if let sphere = source.boundingSphere {
                boundingSphere = sphere.clone()
            } else {
                boundingSphere = nil
            }
        }
        return self
    }
}
