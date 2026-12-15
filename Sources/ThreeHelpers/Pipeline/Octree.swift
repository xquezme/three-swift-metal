import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeObjects

public struct OctreeCollision: Sendable {
    public let normal: Vector3
    public let depth: CGFloat
}

public struct OctreeRayResult: Sendable {
    public let distance: CGFloat
    public let triangle: Triangle
    public let position: Vector3
}

/// Spatial octree for triangle meshes.
///
/// ```js
/// const octree = new Octree();
/// octree.fromGraphNode( mesh );
/// ```
///
/// ```swift
/// let octree = Octree()
/// octree.fromGraphNode(mesh)
/// ```
@MainActor
public final class Octree {
    public var box: Box3?
    public var bounds = Box3()
    public let layers = Layers()
    public var trianglesPerLeaf = 8
    public var maxLevel = 16
    public var subTrees: [Octree] = []
    public var triangles: [Triangle] = []

    public init(box: Box3? = nil) {
        self.box = box
    }

    @discardableResult
    public func addTriangle(_ triangle: Triangle) -> Octree {
        let points = [triangle.a, triangle.b, triangle.c]
        for point in points {
            bounds.min.x = min(bounds.min.x, point.x)
            bounds.min.y = min(bounds.min.y, point.y)
            bounds.min.z = min(bounds.min.z, point.z)
            bounds.max.x = max(bounds.max.x, point.x)
            bounds.max.y = max(bounds.max.y, point.y)
            bounds.max.z = max(bounds.max.z, point.z)
        }
        triangles.append(triangle)
        return self
    }

    @discardableResult
    public func calcBox() -> Octree {
        box = bounds.clone()
        if box != nil {
            box!.min.x -= 0.01
            box!.min.y -= 0.01
            box!.min.z -= 0.01
        }
        return self
    }

    @discardableResult
    public func split(level: Int) -> Octree {
        guard let box else { return self }
        var size = box.max.clone()
        size.sub(box.min)
        size.multiplyScalar(0.5)
        let halfSize = size
        var children: [Octree] = []
        for x in 0..<2 {
            for y in 0..<2 {
                for z in 0..<2 {
                    var childBox = Box3()
                    childBox.min.copy(box.min)
                    var offset = Vector3(CGFloat(x), CGFloat(y), CGFloat(z))
                    offset.multiply(halfSize)
                    childBox.min.add(offset)
                    childBox.max.copy(childBox.min)
                    childBox.max.add(halfSize)
                    let child = Octree(box: childBox)
                    child.trianglesPerLeaf = trianglesPerLeaf
                    child.maxLevel = maxLevel
                    children.append(child)
                }
            }
        }
        let sourceTriangles = triangles
        triangles.removeAll(keepingCapacity: true)
        for triangle in sourceTriangles {
            for child in children {
                if let childBox = child.box, childBox.intersectsTriangle(triangle) {
                    child.triangles.append(triangle)
                }
            }
        }
        for child in children {
            if child.triangles.count > trianglesPerLeaf && level < maxLevel {
                child.split(level: level + 1)
            }
            if !child.triangles.isEmpty || !child.subTrees.isEmpty {
                subTrees.append(child)
            }
        }
        return self
    }

    @discardableResult
    public func build() -> Octree {
        calcBox()
        split(level: 0)
        return self
    }

    public func getRayTriangles(_ ray: Ray, _ result: inout [Triangle]) {
        for subtree in subTrees {
            guard let subtreeBox = subtree.box, ray.intersectsBox(subtreeBox) else { continue }
            if !subtree.triangles.isEmpty {
                result.append(contentsOf: subtree.triangles)
            } else {
                subtree.getRayTriangles(ray, &result)
            }
        }
    }

    public func rayIntersect(_ ray: Ray) -> OctreeRayResult? {
        var candidates: [Triangle] = []
        getRayTriangles(ray, &candidates)
        var best: OctreeRayResult?
        for triangle in candidates {
            var target = Vector3()
            guard
                let hit = ray.intersectTriangle(
                    triangle.a,
                    triangle.b,
                    triangle.c,
                    true,
                    &target,
                )
            else { continue }
            var delta = hit.clone()
            delta.sub(ray.origin)
            let distance = delta.length()
            if best == nil || distance < best!.distance {
                var position = hit.clone()
                position.add(ray.origin)
                best = OctreeRayResult(
                    distance: distance,
                    triangle: triangle,
                    position: position,
                )
            }
        }
        return best
    }

    @discardableResult
    public func fromGraphNode(_ group: Object3D) -> Octree {
        group.updateWorldMatrix(true, true)
        group.traverse { object in
            guard let mesh = object as? Mesh, layers.test(mesh.layers) else { return }
            var geometry = mesh.geometry
            var temporary = false
            if geometry.getIndex() != nil {
                geometry = geometry.toNonIndexed()
                temporary = true
            }
            guard let position = geometry.getAttribute("position") as? BufferAttribute else {
                if temporary { geometry.dispose() }
                return
            }
            for index in stride(from: 0, to: position.count - 2, by: 3) {
                var a = Vector3(position.getX(index), position.getY(index), position.getZ(index))
                var b = Vector3(position.getX(index + 1), position.getY(index + 1), position.getZ(index + 1))
                var c = Vector3(position.getX(index + 2), position.getY(index + 2), position.getZ(index + 2))
                a.applyMatrix4(mesh.matrixWorld)
                b.applyMatrix4(mesh.matrixWorld)
                c.applyMatrix4(mesh.matrixWorld)
                addTriangle(Triangle(a, b, c))
            }
            if temporary { geometry.dispose() }
        }
        build()
        return self
    }

    public func getSphereTriangles(_ sphere: Sphere, _ result: inout [Triangle]) {
        for subtree in subTrees {
            guard let subtreeBox = subtree.box, subtreeBox.intersectsSphere(sphere) else { continue }
            if !subtree.triangles.isEmpty {
                result.append(contentsOf: subtree.triangles)
            } else {
                subtree.getSphereTriangles(sphere, &result)
            }
        }
    }

    public func getBoxTriangles(_ target: Box3, _ result: inout [Triangle]) {
        for subtree in subTrees {
            guard let subtreeBox = subtree.box, subtreeBox.intersectsBox(target) else { continue }
            if !subtree.triangles.isEmpty {
                result.append(contentsOf: subtree.triangles)
            } else {
                subtree.getBoxTriangles(target, &result)
            }
        }
    }

    public func boxIntersect(_ target: Box3) -> OctreeCollision? {
        guard let box, box.intersectsBox(target) else { return nil }
        var collisionVector = Vector3()
        box.getCenter(&collisionVector)
        var targetCenter = Vector3()
        target.getCenter(&targetCenter)
        collisionVector.sub(targetCenter)
        let depth = collisionVector.length()
        guard depth > 0 else { return nil }
        collisionVector.normalize()
        return OctreeCollision(normal: collisionVector, depth: depth)
    }

    public func sphereIntersect(_ sphere: Sphere) -> OctreeCollision? {
        var candidates: [Triangle] = []
        getSphereTriangles(sphere, &candidates)
        var best: OctreeCollision?
        for triangle in candidates {
            var closest = Vector3()
            triangle.closestPointToPoint(sphere.center, &closest)
            var delta = sphere.center.clone()
            delta.sub(closest)
            let distance = delta.length()
            guard distance <= sphere.radius else { continue }
            let depth = sphere.radius - distance
            if best == nil || depth > best!.depth {
                if distance > 0 {
                    delta.normalize()
                } else {
                    var normalTarget = Vector3()
                    let normal = triangle.getNormal(&normalTarget)
                    delta.copy(normal)
                }
                best = OctreeCollision(normal: delta, depth: depth)
            }
        }
        return best
    }

    public func getCapsuleTriangles(_ capsule: Capsule, _ result: inout [Triangle]) {
        for subtree in subTrees {
            guard let subtreeBox = subtree.box, capsule.intersectsBox(subtreeBox) else { continue }
            if !subtree.triangles.isEmpty {
                result.append(contentsOf: subtree.triangles)
            } else {
                subtree.getCapsuleTriangles(capsule, &result)
            }
        }
    }

    public func capsuleIntersect(_ capsule: Capsule) -> OctreeCollision? {
        var best: OctreeCollision?
        let samples = 8
        for sample in 0...samples {
            let t = CGFloat(sample) / CGFloat(samples)
            var center = capsule.start.clone()
            var delta = capsule.end.clone()
            delta.sub(capsule.start)
            delta.multiplyScalar(t)
            center.add(delta)
            let sphere = Sphere(center, capsule.radius)
            if let collision = sphereIntersect(sphere), collision.depth > (best?.depth ?? -CGFloat.infinity) {
                best = collision
            }
        }
        return best
    }

    @discardableResult
    public func clear() -> Octree {
        box = nil
        bounds.makeEmpty()
        subTrees.removeAll()
        triangles.removeAll()
        return self
    }
}
