import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath

/// A triangular polygon mesh based object.
///
/// ```js
/// const geometry = new THREE.BoxGeometry( 1, 1, 1 );
/// const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
/// const mesh = new THREE.Mesh( geometry, material );
/// scene.add( mesh );
/// ```
///
/// ```swift
/// let geometry = BoxGeometry(1, 1, 1)
/// let material = MeshBasicMaterial(parameters: .init(color: 0xffff00))
/// let mesh = Mesh(geometry, material)
/// scene.add(mesh)
/// ```
@MainActor
@ThreeFlag("isMesh")
open class Mesh: Object3D {
    /// The mesh geometry.
    public var geometry: BufferGeometry = BufferGeometry()

    /// The mesh material.
    public var material: Material = MeshBasicMaterial()

    /// The mesh materials used for grouped geometry, or `nil` for a single material.
    ///
    /// This is the Swift representation of Three.js `material = [ ... ]`.
    public var materialArray: [Material]?

    /// A dictionary mapping morph target names to attribute indices.
    public var morphTargetDictionary: [String: Int]?

    /// The weights applied to the geometry morph targets.
    public var morphTargetInfluences: [CGFloat]?

    /// The number of instances of this mesh.
    public var count: Int = 1

    public required init() {
        super.init()
        type = "Mesh"
        updateMorphTargets()
    }

    /// Creates a mesh with the given geometry and material.
    public convenience init(
        _ geometry: BufferGeometry,
        _ material: Material = MeshBasicMaterial(),
    ) {
        self.init()
        self.geometry = geometry
        self.material = material
        self.materialArray = nil
        updateMorphTargets()
    }

    /// Creates a mesh with the given geometry and material array.
    public convenience init(_ geometry: BufferGeometry, _ materials: [Material]) {
        self.init()
        self.geometry = geometry
        self.materialArray = materials
        updateMorphTargets()
    }

    /// Sets the morph target dictionary and influences from the geometry.
    public func updateMorphTargets() {
        let morphAttributes = geometry.morphAttributes
        guard let key = morphAttributes.keys.first, let morphAttribute = morphAttributes[key] else {
            return
        }

        var influences: [CGFloat] = []
        var dictionary: [String: Int] = [:]
        for (index, attribute) in morphAttribute.enumerated() {
            let name = attribute.name.isEmpty ? String(index) : attribute.name
            influences.append(0)
            dictionary[name] = index
        }
        morphTargetInfluences = influences
        morphTargetDictionary = dictionary
    }

    /// Returns the local-space position of the vertex at the given index,
    /// accounting for the current morph target state.
    @discardableResult
    open func getVertexPosition(_ index: Int, _ target: inout Vector3) -> Vector3 {
        guard let position = readableGeometryAttribute(geometry, "position") else {
            return target
        }
        target.fromBufferAttribute(position, index)

        let morphPosition = geometry.morphAttributes["position"]
        guard let morphPosition, let influences = morphTargetInfluences else {
            return target
        }

        var morphA = Vector3()
        for i in 0..<morphPosition.count {
            guard i < influences.count else { break }
            let influence = influences[i]
            if influence == 0 { continue }
            guard let readable = morphPosition[i] as? any BufferAttributeReadable else { continue }
            var temp = Vector3()
            temp.fromBufferAttribute(readable, index)
            if geometry.morphTargetsRelative {
                morphA.addScaledVector(temp, influence)
            } else {
                temp.sub(target)
                morphA.addScaledVector(temp, influence)
            }
        }
        target.add(morphA)
        return target
    }

    /// Returns `true` if this mesh intersects the given frustum.
    open override func intersectsFrustum(_ frustum: Any) -> Bool {
        if let frustum = frustum as? Frustum {
            return frustum.intersectsObject(self)
        }
        if let frustumArray = frustum as? FrustumArray {
            return frustumArray.intersectsObject(self)
        }
        return super.intersectsFrustum(frustum)
    }

    open override var boundsIsMesh: Bool { true }

    open override var boundsGeometryBoundingBox: Box3? {
        if geometry.boundingBox == nil {
            geometry.computeBoundingBox()
        }
        return geometry.boundingBox
    }

    open override var boundsGeometryBoundingSphere: Sphere? {
        if geometry.boundingSphere == nil {
            geometry.computeBoundingSphere()
        }
        return geometry.boundingSphere
    }

    open override var boundsPositionAttribute: (any BufferAttributeReadable)? {
        readableGeometryAttribute(geometry, "position")
    }

    @discardableResult
    open override func boundsVertexPosition(_ index: Int, _ target: inout Vector3) -> Vector3 {
        getVertexPosition(index, &target)
    }

    /// Computes the intersections between a cast ray and this mesh.
    open override func raycast(
        _ raycaster: Raycaster,
        _ intersects: inout [Raycaster.Intersection],
    ) -> Bool {
        let matrixWorld = matrixWorld

        if geometry.boundingSphere == nil {
            geometry.computeBoundingSphere()
        }
        guard let geometrySphere = geometry.boundingSphere else { return true }
        var sphere = geometrySphere
        sphere.applyMatrix4(matrixWorld)

        var ray = raycaster.ray
        ray.recast(raycaster.near)
        var sphereHitAt = Vector3()
        if !sphere.containsPoint(ray.origin) {
            if ray.intersectSphere(sphere, &sphereHitAt) == nil { return true }
            let distanceSquared = ray.origin.distanceToSquared(sphereHitAt)
            let maxDistance = raycaster.far - raycaster.near
            if distanceSquared > maxDistance * maxDistance { return true }
        }

        var inverseMatrix = Matrix4()
        inverseMatrix.copy(matrixWorld)
        inverseMatrix.invert()
        var localRay = raycaster.ray
        localRay.applyMatrix4(inverseMatrix)

        if let boundingBox = geometry.boundingBox, !localRay.intersectsBox(boundingBox) {
            return true
        }

        computeIntersections(raycaster, &intersects, localRay)
        return true
    }

    func checkIntersection(
        _ material: Material,
        _ raycaster: Raycaster,
        _ ray: Ray,
        _ pA: Vector3,
        _ pB: Vector3,
        _ pC: Vector3,
        _ point: inout Vector3,
    ) -> Raycaster.Intersection? {
        let hit: Vector3?
        if material.side == BackSide {
            hit = ray.intersectTriangle(pC, pB, pA, true, &point)
        } else {
            hit = ray.intersectTriangle(pA, pB, pC, material.side == FrontSide, &point)
        }
        guard hit != nil else { return nil }

        var worldPoint = point
        worldPoint.applyMatrix4(matrixWorld)
        let distance = raycaster.ray.origin.distanceTo(worldPoint)
        if distance < raycaster.near || distance > raycaster.far { return nil }

        return Raycaster.Intersection(distance: distance, point: worldPoint, object: self)
    }

    private func checkGeometryIntersection(
        _ material: Material,
        _ raycaster: Raycaster,
        _ ray: Ray,
        _ uv: (any BufferAttributeReadable)?,
        _ uv1: (any BufferAttributeReadable)?,
        _ normal: (any BufferAttributeReadable)?,
        _ a: Int,
        _ b: Int,
        _ c: Int,
    ) -> Raycaster.Intersection? {
        var vA = Vector3()
        var vB = Vector3()
        var vC = Vector3()
        getVertexPosition(a, &vA)
        getVertexPosition(b, &vB)
        getVertexPosition(c, &vC)

        var intersectionPoint = Vector3()
        guard
            var intersection = checkIntersection(
                material,
                raycaster,
                ray,
                vA,
                vB,
                vC,
                &intersectionPoint,
            )
        else { return nil }

        var barycoord = Vector3()
        let hasBarycoord = Triangle.getBarycoord(intersectionPoint, vA, vB, vC, &barycoord) != nil
        if hasBarycoord {
            if let uv {
                intersection.uv = interpolateVector2(uv, a, b, c, barycoord)
            }
            if let uv1 {
                intersection.uv1 = interpolateVector2(uv1, a, b, c, barycoord)
            }
            if let normal {
                var interpolated = Vector3()
                interpolated.set(
                    normal.getX(a) * barycoord.x + normal.getX(b) * barycoord.y + normal.getX(c) * barycoord.z,
                    normal.getY(a) * barycoord.x + normal.getY(b) * barycoord.y + normal.getY(c) * barycoord.z,
                    normal.getZ(a) * barycoord.x + normal.getZ(b) * barycoord.y + normal.getZ(c) * barycoord.z,
                )
                if interpolated.dot(ray.direction) > 0 {
                    interpolated.multiplyScalar(-1)
                }
                intersection.normal = interpolated
            }
            intersection.barycoord = barycoord
        }

        var faceNormal = Vector3()
        Triangle.getNormal(vA, vB, vC, &faceNormal)
        intersection.face = BufferGeometry.Face(
            a: a,
            b: b,
            c: c,
            normal: faceNormal,
            materialIndex: 0,
        )
        return intersection
    }

    private func interpolateVector2(
        _ attribute: any BufferAttributeReadable,
        _ a: Int,
        _ b: Int,
        _ c: Int,
        _ barycoord: Vector3,
    ) -> Vector2 {
        var result = Vector2()
        result.x =
            attribute.getX(a) * barycoord.x
            + attribute.getX(b) * barycoord.y
            + attribute.getX(c) * barycoord.z
        result.y =
            attribute.getY(a) * barycoord.x
            + attribute.getY(b) * barycoord.y
            + attribute.getY(c) * barycoord.z
        return result
    }

    func computeIntersections(
        _ raycaster: Raycaster,
        _ intersects: inout [Raycaster.Intersection],
        _ rayLocalSpace: Ray,
    ) {
        let geometry = self.geometry
        guard let position = readableGeometryAttribute(geometry, "position") else { return }

        let index = geometry.index
        let uv = readableGeometryAttribute(geometry, "uv")
        let uv1 = readableGeometryAttribute(geometry, "uv1")
        let normal = readableGeometryAttribute(geometry, "normal")
        let groups = geometry.groups
        let drawRange = geometry.drawRange
        let drawStart = drawRange.start
        let drawCount = drawRange.count
        let drawEnd = drawCount.isFinite ? drawStart + Int(drawCount) : Int.max

        func checkRange(
            _ start: Int,
            _ end: Int,
            _ material: Material,
            _ materialIndex: Int?,
        ) {
            var i = start
            while i + 2 < end {
                let a: Int
                let b: Int
                let c: Int
                if let index {
                    a = Int(index.getX(i))
                    b = Int(index.getX(i + 1))
                    c = Int(index.getX(i + 2))
                } else {
                    a = i
                    b = i + 1
                    c = i + 2
                }
                if let intersection = checkGeometryIntersection(
                    material,
                    raycaster,
                    rayLocalSpace,
                    uv,
                    uv1,
                    normal,
                    a,
                    b,
                    c,
                ) {
                    var hit = intersection
                    hit.faceIndex = i / 3
                    if let materialIndex, let face = hit.face as? BufferGeometry.Face {
                        hit.face = BufferGeometry.Face(
                            a: face.a,
                            b: face.b,
                            c: face.c,
                            normal: face.normal,
                            materialIndex: materialIndex,
                        )
                    }
                    intersects.append(hit)
                }
                i += 3
            }
        }

        if let index {
            if let materialArray {
                for group in groups {
                    guard group.materialIndex >= 0, group.materialIndex < materialArray.count else { continue }
                    let start = max(group.start, drawStart)
                    let end = min(index.count, min(group.start + group.count, drawEnd))
                    checkRange(start, end, materialArray[group.materialIndex], group.materialIndex)
                }
            } else {
                let start = max(0, drawStart)
                let end = min(index.count, drawEnd)
                checkRange(start, end, material, nil)
            }
        } else {
            if let materialArray {
                for group in groups {
                    guard group.materialIndex >= 0, group.materialIndex < materialArray.count else { continue }
                    let start = max(group.start, drawStart)
                    let end = min(position.count, min(group.start + group.count, drawEnd))
                    checkRange(start, end, materialArray[group.materialIndex], group.materialIndex)
                }
            } else {
                let start = max(0, drawStart)
                let end = min(position.count, drawEnd)
                checkRange(start, end, material, nil)
            }
        }
    }

    @discardableResult
    open override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)

        if let source = source as? Mesh {
            if let influences = source.morphTargetInfluences {
                morphTargetInfluences = influences
            } else {
                morphTargetInfluences = nil
            }
            if let dictionary = source.morphTargetDictionary {
                morphTargetDictionary = dictionary
            } else {
                morphTargetDictionary = nil
            }
            if let materials = source.materialArray {
                materialArray = materials
            } else {
                materialArray = nil
            }
            material = source.material
            geometry = source.geometry
        }
        return self
    }
}
