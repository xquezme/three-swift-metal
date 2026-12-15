import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMath

/// A surface sampler that picks weighted random points on a mesh.
///
/// ```js
/// const sampler = new MeshSurfaceSampler( mesh ).build();
/// sampler.sample( position );
/// ```
///
/// ```swift
/// let sampler = MeshSurfaceSampler(mesh).build()
/// var position = Vector3()
/// sampler.sample(&position)
/// ```
@MainActor
open class MeshSurfaceSampler {
    /// The geometry sampled by this instance.
    public let geometry: BufferGeometry
    /// The random number generator used for sampling.
    public var randomFunction: () -> CGFloat
    /// The geometry index attribute, if indexed.
    public let indexAttribute: BufferAttribute?
    /// The position attribute.
    public let positionAttribute: BufferAttribute?
    /// The normal attribute, if present.
    public let normalAttribute: BufferAttribute?
    /// The color attribute, if present.
    public let colorAttribute: BufferAttribute?
    /// The UV attribute, if present.
    public let uvAttribute: BufferAttribute?
    /// The optional per-vertex weight attribute.
    public var weightAttribute: BufferAttribute?
    /// The cumulative face weight distribution built by `build()`.
    public var distribution: [CGFloat]?

    private var face = Triangle()
    private var color = Vector3()
    private var uva = Vector2()
    private var uvb = Vector2()
    private var uvc = Vector2()

    public init(_ mesh: Mesh) {
        geometry = mesh.geometry
        randomFunction = { CGFloat.random(in: 0...1) }
        indexAttribute = geometry.index
        positionAttribute = geometry.getAttribute("position") as? BufferAttribute
        normalAttribute = geometry.getAttribute("normal") as? BufferAttribute
        colorAttribute = geometry.getAttribute("color") as? BufferAttribute
        uvAttribute = geometry.getAttribute("uv") as? BufferAttribute
        weightAttribute = nil
        distribution = nil
    }

    /// Uses a named geometry attribute to weight the face distribution.
    @discardableResult
    public func setWeightAttribute(_ name: String?) -> Self {
        if let name {
            weightAttribute = geometry.getAttribute(name) as? BufferAttribute
        } else {
            weightAttribute = nil
        }
        return self
    }

    /// Builds the cumulative face-weight distribution.
    @discardableResult
    public func build() -> Self {
        guard let positionAttribute else {
            distribution = []
            return self
        }
        let totalFaces = indexAttribute.map { $0.count / 3 } ?? (positionAttribute.count / 3)
        var faceWeights = [CGFloat](repeating: 1, count: totalFaces)
        for i in 0..<totalFaces {
            var i0 = 3 * i
            var i1 = 3 * i + 1
            var i2 = 3 * i + 2
            if let indexAttribute {
                i0 = Int(indexAttribute.getX(i0))
                i1 = Int(indexAttribute.getX(i1))
                i2 = Int(indexAttribute.getX(i2))
            }
            var faceWeight: CGFloat = 1
            if let weightAttribute {
                faceWeight = weightAttribute.getX(i0) + weightAttribute.getX(i1) + weightAttribute.getX(i2)
            }
            face.a.fromBufferAttribute(positionAttribute, i0)
            face.b.fromBufferAttribute(positionAttribute, i1)
            face.c.fromBufferAttribute(positionAttribute, i2)
            faceWeight *= face.getArea()
            faceWeights[i] = faceWeight
        }
        var distribution = [CGFloat](repeating: 0, count: totalFaces)
        var cumulativeTotal: CGFloat = 0
        for i in 0..<totalFaces {
            cumulativeTotal += faceWeights[i]
            distribution[i] = cumulativeTotal
        }
        self.distribution = distribution
        return self
    }

    /// Replaces the random number generator used for sampling.
    @discardableResult
    public func setRandomGenerator(_ randomFunction: @escaping () -> CGFloat) -> Self {
        self.randomFunction = randomFunction
        return self
    }

    /// Samples a point into the target position.
    @discardableResult
    public func sample(_ targetPosition: inout Vector3) -> Self {
        let faceIndex = sampleFaceIndex()
        var normal: Vector3? = nil
        var color: Color? = nil
        var uv: Vector2? = nil
        sampleFace(faceIndex, &targetPosition, &normal, &color, &uv)
        return self
    }

    /// Samples a point and normal into the target values.
    @discardableResult
    public func sample(_ targetPosition: inout Vector3, _ targetNormal: inout Vector3) -> Self {
        let faceIndex = sampleFaceIndex()
        var normal: Vector3? = targetNormal
        var color: Color? = nil
        var uv: Vector2? = nil
        sampleFace(faceIndex, &targetPosition, &normal, &color, &uv)
        if let normal { targetNormal = normal }
        return self
    }

    /// Samples a point, normal, and color into the target values.
    @discardableResult
    public func sample(
        _ targetPosition: inout Vector3,
        _ targetNormal: inout Vector3,
        _ targetColor: inout Color,
    ) -> Self {
        let faceIndex = sampleFaceIndex()
        var normal: Vector3? = targetNormal
        var color: Color? = targetColor
        var uv: Vector2? = nil
        sampleFace(faceIndex, &targetPosition, &normal, &color, &uv)
        if let normal { targetNormal = normal }
        if let color { targetColor = color }
        return self
    }

    /// Samples a point, normal, color, and UV into the target values.
    @discardableResult
    public func sample(
        _ targetPosition: inout Vector3,
        _ targetNormal: inout Vector3,
        _ targetColor: inout Color,
        _ targetUV: inout Vector2,
    ) -> Self {
        let faceIndex = sampleFaceIndex()
        var normal: Vector3? = targetNormal
        var color: Color? = targetColor
        var uv: Vector2? = targetUV
        sampleFace(faceIndex, &targetPosition, &normal, &color, &uv)
        if let normal { targetNormal = normal }
        if let color { targetColor = color }
        if let uv { targetUV = uv }
        return self
    }

    private func sampleFaceIndex() -> Int {
        let distribution = self.distribution ?? []
        guard let last = distribution.last, last > 0 else { return 0 }
        return binarySearch(randomFunction() * last, distribution)
    }

    private func binarySearch(_ x: CGFloat, _ dist: [CGFloat]) -> Int {
        var start = 0
        var end = dist.count - 1
        var index = -1
        while start <= end {
            let mid = Int(ceil(CGFloat(start + end) / 2))
            if mid == 0 || (dist[mid - 1] <= x && dist[mid] > x) {
                index = mid
                break
            } else if x < dist[mid] {
                end = mid - 1
            } else {
                start = mid + 1
            }
        }
        return max(0, index)
    }

    private func sampleFace(
        _ faceIndex: Int,
        _ targetPosition: inout Vector3,
        _ targetNormal: inout Vector3?,
        _ targetColor: inout Color?,
        _ targetUV: inout Vector2?,
    ) {
        guard let positionAttribute else { return }
        var u = randomFunction()
        var v = randomFunction()
        if u + v > 1 {
            u = 1 - u
            v = 1 - v
        }
        var i0 = faceIndex * 3
        var i1 = faceIndex * 3 + 1
        var i2 = faceIndex * 3 + 2
        if let indexAttribute {
            i0 = Int(indexAttribute.getX(i0))
            i1 = Int(indexAttribute.getX(i1))
            i2 = Int(indexAttribute.getX(i2))
        }
        face.a.fromBufferAttribute(positionAttribute, i0)
        face.b.fromBufferAttribute(positionAttribute, i1)
        face.c.fromBufferAttribute(positionAttribute, i2)
        targetPosition.set(0, 0, 0)
        targetPosition.addScaledVector(face.a, u)
        targetPosition.addScaledVector(face.b, v)
        targetPosition.addScaledVector(face.c, 1 - (u + v))
        if let normalAttribute {
            if targetNormal != nil {
                face.a.fromBufferAttribute(normalAttribute, i0)
                face.b.fromBufferAttribute(normalAttribute, i1)
                face.c.fromBufferAttribute(normalAttribute, i2)
                var normal = Vector3(0, 0, 0)
                normal.addScaledVector(face.a, u)
                normal.addScaledVector(face.b, v)
                normal.addScaledVector(face.c, 1 - (u + v))
                normal.normalize()
                targetNormal = normal
            }
        } else if targetNormal != nil {
            face.a.fromBufferAttribute(positionAttribute, i0)
            face.b.fromBufferAttribute(positionAttribute, i1)
            face.c.fromBufferAttribute(positionAttribute, i2)
            var normal = Vector3()
            face.getNormal(&normal)
            targetNormal = normal
        }
        if let colorAttribute, targetColor != nil {
            face.a.fromBufferAttribute(colorAttribute, i0)
            face.b.fromBufferAttribute(colorAttribute, i1)
            face.c.fromBufferAttribute(colorAttribute, i2)
            color.set(0, 0, 0)
            color.addScaledVector(face.a, u)
            color.addScaledVector(face.b, v)
            color.addScaledVector(face.c, 1 - (u + v))
            if var target = targetColor {
                target.r = color.x
                target.g = color.y
                target.b = color.z
                targetColor = target
            }
        }
        if let uvAttribute, targetUV != nil {
            uva.fromBufferAttribute(uvAttribute, i0)
            uvb.fromBufferAttribute(uvAttribute, i1)
            uvc.fromBufferAttribute(uvAttribute, i2)
            var uv = Vector2(0, 0)
            uv.addScaledVector(uva, u)
            uv.addScaledVector(uvb, v)
            uv.addScaledVector(uvc, 1 - (u + v))
            targetUV = uv
        }
    }
}
