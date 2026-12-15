import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath

/// A continuous line connecting consecutive vertices.
///
/// ```js
/// const material = new THREE.LineBasicMaterial( { color: 0x0000ff } );
/// const points = [
///   new THREE.Vector3( - 10, 0, 0 ),
///   new THREE.Vector3( 0, 10, 0 ),
///   new THREE.Vector3( 10, 0, 0 )
/// ];
/// const geometry = new THREE.BufferGeometry().setFromPoints( points );
/// const line = new THREE.Line( geometry, material );
/// scene.add( line );
/// ```
///
/// ```swift
/// let material = LineBasicMaterial(parameters: .init(color: 0x0000ff))
/// let points = [
///     Vector3(-10, 0, 0),
///     Vector3(0, 10, 0),
///     Vector3(10, 0, 0),
/// ]
/// let geometry = BufferGeometry().setFromPoints(points)
/// let line = Line(geometry, material)
/// scene.add(line)
/// ```
@MainActor
@ThreeFlag("isLine")
open class Line: Object3D {
    /// The line geometry.
    public var geometry: BufferGeometry = BufferGeometry()

    /// The line material.
    public var material: Material = LineBasicMaterial()

    /// The line materials used for grouped geometry, or `nil` for a single material.
    public var materialArray: [Material]?

    /// A dictionary mapping morph target names to attribute indices.
    public var morphTargetDictionary: [String: Int]?

    /// The weights applied to the geometry morph targets.
    public var morphTargetInfluences: [CGFloat]?

    public required init() {
        super.init()
        type = "Line"
        updateMorphTargets()
    }

    /// Creates a line with the given geometry and material.
    public convenience init(
        _ geometry: BufferGeometry,
        _ material: Material = LineBasicMaterial(),
    ) {
        self.init()
        self.geometry = geometry
        self.material = material
        self.materialArray = nil
        updateMorphTargets()
    }

    /// Creates a line with the given geometry and material array.
    public convenience init(_ geometry: BufferGeometry, _ materials: [Material]) {
        self.init()
        self.geometry = geometry
        self.materialArray = materials
        updateMorphTargets()
    }

    /// Computes cumulative distances along the line for dashed line rendering.
    @discardableResult
    public func computeLineDistances() -> Self {
        if geometry.index == nil,
            let positionAttribute = readableGeometryAttribute(geometry, "position")
        {
            var lineDistances: [CGFloat] = [0]
            var vStart = Vector3()
            var vEnd = Vector3()
            if positionAttribute.count > 1 {
                for i in 1..<positionAttribute.count {
                    vStart.fromBufferAttribute(positionAttribute, i - 1)
                    vEnd.fromBufferAttribute(positionAttribute, i)
                    lineDistances.append(lineDistances[i - 1] + vStart.distanceTo(vEnd))
                }
            }
            geometry.setAttribute(
                "lineDistance",
                Float32BufferAttribute(lineDistances, 1),
            )
        }
        return self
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
        let threshold = raycaster.params.Line.threshold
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

        let step = self is LineSegments ? 2 : 1
        let closesLoop = self is LineLoop
        let start = max(0, drawRange.start)
        let drawEnd =
            drawRange.count.isFinite
            ? drawRange.start + Int(drawRange.count)
            : Int.max

        guard let positionAttribute = readableGeometryAttribute(geometry, "position") else {
            return true
        }

        func checkSegment(_ a: Int, _ b: Int, _ index: Int) {
            var vStart = Vector3()
            var vEnd = Vector3()
            vStart.fromBufferAttribute(positionAttribute, a)
            vEnd.fromBufferAttribute(positionAttribute, b)

            var pointOnRay = Vector3()
            var pointOnSegment = Vector3()
            let distSq = ray.distanceSqToSegment(
                vStart,
                vEnd,
                &pointOnRay,
                &pointOnSegment,
            )
            if distSq > localThresholdSq { return }

            pointOnRay.applyMatrix4(matrixWorld)
            let distance = raycaster.ray.origin.distanceTo(pointOnRay)
            if distance < raycaster.near || distance > raycaster.far { return }

            pointOnSegment.applyMatrix4(matrixWorld)
            var intersection = Raycaster.Intersection(
                distance: distance,
                point: pointOnSegment,
                object: self,
            )
            intersection.index = index
            intersects.append(intersection)
        }

        if let indexAttribute = geometry.index {
            let end = min(indexAttribute.count, drawEnd)
            var i = start
            while i < end - 1 {
                checkSegment(
                    Int(indexAttribute.getX(i)),
                    Int(indexAttribute.getX(i + 1)),
                    i,
                )
                i += step
            }
            if closesLoop, end > start {
                checkSegment(
                    Int(indexAttribute.getX(end - 1)),
                    Int(indexAttribute.getX(start)),
                    end - 1,
                )
            }
        } else {
            let end = min(positionAttribute.count, drawEnd)
            var i = start
            while i < end - 1 {
                checkSegment(i, i + 1, i)
                i += step
            }
            if closesLoop, end > start {
                checkSegment(end - 1, start, end - 1)
            }
        }
        return true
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

    @discardableResult
    open override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        if let source = source as? Line {
            morphTargetInfluences = source.morphTargetInfluences
            morphTargetDictionary = source.morphTargetDictionary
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
