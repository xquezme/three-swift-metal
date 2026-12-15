import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeTextures

/// A mesh that renders many instances of the same geometry and material.
///
/// ```js
/// const mesh = new THREE.InstancedMesh( geometry, material, 1000 );
/// mesh.setMatrixAt( 0, matrix );
/// mesh.instanceMatrix.needsUpdate = true;
/// ```
///
/// ```swift
/// let mesh = InstancedMesh(geometry, material, 1000)
/// mesh.setMatrixAt(0, matrix)
/// mesh.instanceMatrix.needsUpdate = true
/// ```
@MainActor
@ThreeFlag("isInstancedMesh")
open class InstancedMesh: Mesh {
    /// The local transformation matrix of every instance.
    public var instanceMatrix: InstancedBufferAttribute

    /// The color of every instance, or `nil` when no per-instance colors are used.
    public var instanceColor: InstancedBufferAttribute?

    /// The texture storing per-instance morph target weights, or `nil`.
    public var morphTexture: DataTexture?

    /// The bounding box of the instanced mesh, computed on demand.
    public var boundingBox: Box3?

    /// The bounding sphere of the instanced mesh, computed on demand.
    public var boundingSphere: Sphere?

    public required init() {
        instanceMatrix = InstancedBufferAttribute(
            TypedArray(kind: .float32, length: 0),
            16,
        )
        instanceColor = nil
        morphTexture = nil
        boundingBox = nil
        boundingSphere = nil
        super.init()
        type = "InstancedMesh"
        count = 0
    }

    /// Creates an instanced mesh with the given geometry, material, and instance count.
    public convenience init(
        _ geometry: BufferGeometry,
        _ material: Material,
        _ count: Int,
    ) {
        self.init()
        self.geometry = geometry
        self.material = material
        self.count = count
        instanceMatrix = InstancedBufferAttribute(
            TypedArray(kind: .float32, length: count * 16),
            16,
        )
        var identity = Matrix4()
        identity.identity()
        for index in 0..<count {
            setMatrixAt(index, identity)
        }
        updateMorphTargets()
    }

    /// Creates an instanced mesh with the given geometry, material array, and instance count.
    public convenience init(
        _ geometry: BufferGeometry,
        _ materials: [Material],
        _ count: Int,
    ) {
        self.init()
        self.geometry = geometry
        self.materialArray = materials
        self.count = count
        instanceMatrix = InstancedBufferAttribute(
            TypedArray(kind: .float32, length: count * 16),
            16,
        )
        var identity = Matrix4()
        identity.identity()
        for index in 0..<count {
            setMatrixAt(index, identity)
        }
        updateMorphTargets()
    }

    open override var boundsIsInstancedMesh: Bool { true }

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

    /// Computes the bounding box of all instances.
    public func computeBoundingBox() {
        var box = boundingBox ?? Box3()
        if geometry.boundingBox == nil {
            geometry.computeBoundingBox()
        }
        box.makeEmpty()
        guard let geometryBox = geometry.boundingBox else {
            boundingBox = box
            return
        }
        var localMatrix = Matrix4()
        for index in 0..<count {
            getMatrixAt(index, &localMatrix)
            var instanceBox = geometryBox
            instanceBox.applyMatrix4(localMatrix)
            box.union(instanceBox)
        }
        boundingBox = box
    }

    /// Computes the bounding sphere of all instances.
    public func computeBoundingSphere() {
        var sphere = boundingSphere ?? Sphere()
        if geometry.boundingSphere == nil {
            geometry.computeBoundingSphere()
        }
        sphere.makeEmpty()
        guard let geometrySphere = geometry.boundingSphere else {
            boundingSphere = sphere
            return
        }
        var localMatrix = Matrix4()
        for index in 0..<count {
            getMatrixAt(index, &localMatrix)
            var instanceSphere = geometrySphere
            instanceSphere.applyMatrix4(localMatrix)
            sphere.union(instanceSphere)
        }
        boundingSphere = sphere
    }

    /// Gets the color of the given instance.
    @discardableResult
    public func getColorAt(_ index: Int, _ color: inout Color) -> Color {
        guard let instanceColor else {
            return color.setRGB(1, 1, 1)
        }
        return color.fromArray(colorArray(instanceColor), index * 3)
    }

    /// Gets the color of the given instance.
    public func getColorAt(_ index: Int) -> Color {
        var color = Color()
        return getColorAt(index, &color)
    }

    private func colorArray(_ attribute: InstancedBufferAttribute) -> [CGFloat] {
        attribute.array.toArray()
    }

    /// Gets the local transformation matrix of the given instance.
    @discardableResult
    public func getMatrixAt(_ index: Int, _ matrix: inout Matrix4) -> Matrix4 {
        matrix.fromArray(instanceMatrix.array.toArray(), index * 16)
        return matrix
    }

    /// Gets the local transformation matrix of the given instance.
    public func getMatrixAt(_ index: Int) -> Matrix4 {
        var matrix = Matrix4()
        return getMatrixAt(index, &matrix)
    }

    /// Gets the morph target weights of the given instance into a mesh.
    public func getMorphAt(_ index: Int, _ object: Mesh) {
        guard let morphTexture,
            let objectInfluences = object.morphTargetInfluences,
            case .typedArray(let data?, _, _, _) = morphTexture.image
        else { return }
        let len = objectInfluences.count + 1
        let dataIndex = index * len + 1
        for i in 0..<objectInfluences.count {
            object.morphTargetInfluences?[i] = data[dataIndex + i]
        }
    }

    /// Sets the color of the given instance.
    @discardableResult
    public func setColorAt(_ index: Int, _ color: Color) -> Self {
        if instanceColor == nil {
            let values = [CGFloat](repeating: 1, count: instanceMatrix.count * 3)
            instanceColor = InstancedBufferAttribute(
                TypedArray(values, kind: .float32),
                3,
            )
        }
        if let instanceColor {
            let offset = index * 3
            instanceColor.array.setElement(at: offset, color.r)
            instanceColor.array.setElement(at: offset + 1, color.g)
            instanceColor.array.setElement(at: offset + 2, color.b)
        }
        return self
    }

    /// Sets the local transformation matrix of the given instance.
    @discardableResult
    public func setMatrixAt(_ index: Int, _ matrix: Matrix4) -> Self {
        let elements = matrix.elements
        let offset = index * 16
        for i in 0..<16 {
            instanceMatrix.array.setElement(at: offset + i, elements[i])
        }
        return self
    }

    /// Sets the morph target weights of the given instance from a mesh.
    @discardableResult
    public func setMorphAt(_ index: Int, _ object: Mesh) -> Self {
        guard let objectInfluences = object.morphTargetInfluences else { return self }
        let len = objectInfluences.count + 1
        if morphTexture == nil {
            let values = [CGFloat](repeating: 0, count: len * count)
            morphTexture = DataTexture(
                TypedArray(values, kind: .float32),
                len,
                count,
                RedFormat,
                FloatType,
            )
        }
        guard let morphTexture,
            case .typedArray(let array?, _, _, _) = morphTexture.image
        else { return self }

        var morphInfluencesSum: CGFloat = 0
        for influence in objectInfluences {
            morphInfluencesSum += influence
        }
        let morphBaseInfluence: CGFloat = geometry.morphTargetsRelative ? 1 : 1 - morphInfluencesSum
        let dataIndex = len * index
        array.setElement(at: dataIndex, morphBaseInfluence)
        for (i, influence) in objectInfluences.enumerated() {
            array.setElement(at: dataIndex + 1 + i, influence)
        }
        return self
    }

    open override func updateMorphTargets() {}

    open override func raycast(
        _ raycaster: Raycaster,
        _ intersects: inout [Raycaster.Intersection],
    ) -> Bool {
        if boundingSphere == nil {
            computeBoundingSphere()
        }
        guard let geometrySphere = boundingSphere else { return true }
        var sphere = geometrySphere
        sphere.applyMatrix4(matrixWorld)
        if !raycaster.ray.intersectsSphere(sphere) { return true }

        let mesh = Mesh()
        mesh.geometry = geometry
        mesh.material = material
        mesh.materialArray = materialArray

        var localMatrix = Matrix4()
        var worldMatrix = Matrix4()
        for instanceId in 0..<count {
            getMatrixAt(instanceId, &localMatrix)
            worldMatrix.multiplyMatrices(matrixWorld, localMatrix)
            mesh.matrixWorld = worldMatrix
            var instanceIntersects: [Raycaster.Intersection] = []
            _ = mesh.raycast(raycaster, &instanceIntersects)
            for var intersection in instanceIntersects {
                intersection.instanceId = instanceId
                intersection.object = self
                intersects.append(intersection)
            }
        }
        return true
    }

    @discardableResult
    open override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        if let source = source as? InstancedMesh {
            instanceMatrix.copy(source.instanceMatrix)
            if let texture = source.morphTexture {
                morphTexture = texture.clone()
            } else {
                morphTexture = nil
            }
            if let color = source.instanceColor {
                instanceColor = color.clone()
            } else {
                instanceColor = nil
            }
            count = source.count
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

    open override func dispose() {
        super.dispose()
        instanceMatrix.dispose()
        instanceColor?.dispose()
        if let morphTexture {
            morphTexture.dispose()
            self.morphTexture = nil
        }
    }
}
