import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath

/// A point cloud.
///
/// ```js
/// const geometry = new THREE.BufferGeometry();
/// geometry.setAttribute( 'position', new THREE.Float32BufferAttribute( vertices, 3 ) );
/// const material = new THREE.PointsMaterial( { color: 0xff0000 } );
/// const points = new THREE.Points( geometry, material );
/// ```
///
/// ```swift
/// let geometry = BufferGeometry()
/// geometry.setAttribute("position", Float32BufferAttribute(vertices, 3))
/// let material = PointsMaterial(parameters: .init(color: 0xff0000))
/// let points = Points(geometry, material)
/// ```
@MainActor
@ThreeFlag("isPoints")
open class Points: Object3D {
    /// The points geometry.
    public var geometry: BufferGeometry = BufferGeometry()

    /// The points material.
    public var material: Material = PointsMaterial()

    /// The points materials used for grouped geometry, or `nil` for a single material.
    public var materialArray: [Material]?

    /// A dictionary mapping morph target names to attribute indices.
    public var morphTargetDictionary: [String: Int]?

    /// The weights applied to the geometry morph targets.
    public var morphTargetInfluences: [CGFloat]?

    public required init() {
        super.init()
        type = "Points"
        updateMorphTargets()
    }

    /// Creates a point cloud with the given geometry and material.
    public convenience init(
        _ geometry: BufferGeometry,
        _ material: Material = PointsMaterial(),
    ) {
        self.init()
        self.geometry = geometry
        self.material = material
        self.materialArray = nil
        updateMorphTargets()
    }

    /// Creates a point cloud with the given geometry and material array.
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

    open override func intersectsFrustum(_ frustum: Any) -> Bool {
        if let frustum = frustum as? Frustum {
            return frustum.intersectsObject(self)
        }
        if let frustumArray = frustum as? FrustumArray {
            return frustumArray.intersectsObject(self)
        }
        return super.intersectsFrustum(frustum)
    }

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

    open override func raycast(
        _ raycaster: Raycaster,
        _ intersects: inout [Raycaster.Intersection],
    ) -> Bool {
        let threshold = raycaster.params.Points.threshold
        let drawRange = geometry.drawRange

        if geometry.boundingSphere == nil {
            geometry.computeBoundingSphere()
        }
        guard let geometrySphere = geometry.boundingSphere else { return true }
        var sphere = geometrySphere
        sphere.applyMatrix4(matrixWorld)
        sphere.radius += threshold
        if !raycaster.ray.intersectsSphere(sphere) { return true }

        var inverseMatrix = Matrix4()
        inverseMatrix.copy(matrixWorld)
        inverseMatrix.invert()
        var ray = raycaster.ray
        ray.applyMatrix4(inverseMatrix)

        let averageScale = (scale.x + scale.y + scale.z) / 3
        guard averageScale != 0 else { return true }
        let localThreshold = threshold / averageScale
        let localThresholdSq = localThreshold * localThreshold

        guard let positionAttribute = readableGeometryAttribute(geometry, "position") else {
            return true
        }

        let start = max(0, drawRange.start)
        let drawEnd =
            drawRange.count.isFinite
            ? drawRange.start + Int(drawRange.count)
            : Int.max

        func testPoint(_ point: Vector3, _ index: Int) {
            let rayPointDistanceSq = ray.distanceSqToPoint(point)
            if rayPointDistanceSq < localThresholdSq {
                var intersectPoint = Vector3()
                ray.closestPointToPoint(point, &intersectPoint)
                intersectPoint.applyMatrix4(matrixWorld)
                let distance = raycaster.ray.origin.distanceTo(intersectPoint)
                if distance < raycaster.near || distance > raycaster.far { return }
                var intersection = Raycaster.Intersection(
                    distance: distance,
                    point: intersectPoint,
                    object: self,
                )
                intersection.distanceToRay = rayPointDistanceSq.squareRoot()
                intersection.index = index
                intersects.append(intersection)
            }
        }

        if let index = geometry.index {
            let end = min(index.count, drawEnd)
            var i = start
            while i < end {
                let a = Int(index.getX(i))
                var position = Vector3()
                position.fromBufferAttribute(positionAttribute, a)
                testPoint(position, a)
                i += 1
            }
        } else {
            let end = min(positionAttribute.count, drawEnd)
            var position = Vector3()
            var i = start
            while i < end {
                position.fromBufferAttribute(positionAttribute, i)
                testPoint(position, i)
                i += 1
            }
        }
        return true
    }

    @discardableResult
    open override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        if let source = source as? Points {
            morphTargetInfluences = source.morphTargetInfluences
            morphTargetDictionary = source.morphTargetDictionary
            materialArray = source.materialArray
            material = source.material
            geometry = source.geometry
        }
        return self
    }
}
