import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMath
import ThreeObjects

/// A convex hull builder using an incremental half-edge algorithm.
///
/// ```js
/// const hull = new ConvexHull().setFromPoints( points );
/// hull.containsPoint( origin );
/// ```
///
/// ```swift
/// let hull = ConvexHull().setFromPoints(points)
/// hull.containsPoint(origin)
/// ```
@MainActor
public final class ConvexHull {
    private static let visible = 0
    private static let deleted = 1

    public var tolerance: CGFloat = -1
    public var faces: [Face] = []
    public var newFaces: [Face] = []
    public var assigned = VertexList()
    public var unassigned = VertexList()
    public var vertices: [VertexNode] = []

    public init() {}

    /// Computes the hull from the given points when at least four are given.
    @discardableResult
    public func setFromPoints(_ points: [Vector3]) -> ConvexHull {
        if points.count >= 4 {
            makeEmpty()
            for point in points {
                vertices.append(VertexNode(point: point.clone()))
            }
            compute()
        }
        return self
    }

    /// Computes the hull from the visible geometry of an object hierarchy.
    @discardableResult
    public func setFromObject(_ object: Object3D) -> ConvexHull {
        var points: [Vector3] = []
        object.updateMatrixWorld(true)
        object.traverse { node in
            guard let geometry = (node as? Mesh)?.geometry else { return }
            guard let attribute = geometry.attributes["position"] as? BufferAttribute else { return }
            for index in 0..<attribute.count {
                var point = Vector3(attribute.getX(index), attribute.getY(index), attribute.getZ(index))
                point.applyMatrix4(node.matrixWorld)
                points.append(point)
            }
        }
        return setFromPoints(points)
    }

    /// Returns whether the point lies inside or on the hull boundary.
    public func containsPoint(_ point: Vector3) -> Bool {
        for face in faces where face.distanceToPoint(point) > tolerance {
            return false
        }
        return true
    }

    /// Intersects a ray with the convex hull and writes the hit point when present.
    public func intersectRay(_ ray: Ray, _ target: inout Vector3) -> Vector3? {
        var tNear = -CGFloat.infinity
        var tFar = CGFloat.infinity
        for face in faces {
            let vN = face.distanceToPoint(ray.origin)
            let vD = face.normal.dot(ray.direction)
            if vN > 0 && vD >= 0 { return nil }
            let t = vD != 0 ? -vN / vD : 0
            if t <= 0 { continue }
            if vD > 0 {
                tFar = min(t, tFar)
            } else {
                tNear = max(t, tNear)
            }
            if tNear > tFar { return nil }
        }
        let distance = tNear != -CGFloat.infinity ? tNear : tFar
        var hit = Vector3()
        ray.at(distance, &hit)
        target.copy(hit)
        return target
    }

    /// Returns whether a ray intersects the convex hull.
    public func intersectsRay(_ ray: Ray) -> Bool {
        var hit = Vector3()
        return intersectRay(ray, &hit) != nil
    }

    /// Clears the faces and vertices.
    @discardableResult
    public func makeEmpty() -> ConvexHull {
        faces = []
        vertices = []
        return self
    }

    private func addVertexToFace(_ vertex: VertexNode, _ face: Face) -> ConvexHull {
        vertex.face = face
        if let outside = face.outside {
            assigned.insertBefore(outside, vertex)
        } else {
            assigned.append(vertex)
        }
        face.outside = vertex
        return self
    }

    private func removeVertexFromFace(_ vertex: VertexNode, _ face: Face) {
        if vertex === face.outside {
            if let next = vertex.next, next.face === face {
                face.outside = next
            } else {
                face.outside = nil
            }
        }
        assigned.remove(vertex)
    }

    private func removeAllVerticesFromFace(_ face: Face) -> VertexNode? {
        guard let start = face.outside else { return nil }
        var end = start
        while let next = end.next, next.face === face {
            end = next
        }
        assigned.removeSubList(start, end)
        start.prev = nil
        end.next = nil
        face.outside = nil
        return start
    }

    private func deleteFaceVertices(_ face: Face, _ absorbingFace: Face?) {
        guard var vertex = removeAllVerticesFromFace(face) else { return }
        guard let absorbingFace else {
            unassigned.appendChain(vertex)
            return
        }
        while true {
            let nextVertex = vertex.next
            if absorbingFace.distanceToPoint(vertex.point) > tolerance {
                _ = addVertexToFace(vertex, absorbingFace)
            } else {
                unassigned.append(vertex)
            }
            guard let nextVertex else { break }
            vertex = nextVertex
        }
    }

    private func resolveUnassignedPoints(_ newFaces: [Face]) {
        guard !unassigned.isEmpty(), var vertex = unassigned.first() else { return }
        while true {
            let nextVertex = vertex.next
            var maxDistance = tolerance
            var maxFace: Face?
            for face in newFaces where face.mark == ConvexHull.visible {
                let distance = face.distanceToPoint(vertex.point)
                if distance > maxDistance {
                    maxDistance = distance
                    maxFace = face
                }
                if maxDistance > 1000 * tolerance { break }
            }
            if let maxFace {
                _ = addVertexToFace(vertex, maxFace)
            }
            guard let nextVertex else { break }
            vertex = nextVertex
        }
    }

    private func computeExtremes() -> (min: [VertexNode], max: [VertexNode]) {
        var min = Vector3()
        var max = Vector3()
        var minVertices: [VertexNode] = []
        var maxVertices: [VertexNode] = []
        for _ in 0..<3 {
            minVertices.append(vertices[0])
            maxVertices.append(vertices[0])
        }
        min.copy(vertices[0].point)
        max.copy(vertices[0].point)
        for vertex in vertices {
            let point = vertex.point
            if point.x < min.x {
                min.x = point.x
                minVertices[0] = vertex
            }
            if point.y < min.y {
                min.y = point.y
                minVertices[1] = vertex
            }
            if point.z < min.z {
                min.z = point.z
                minVertices[2] = vertex
            }
            if point.x > max.x {
                max.x = point.x
                maxVertices[0] = vertex
            }
            if point.y > max.y {
                max.y = point.y
                maxVertices[1] = vertex
            }
            if point.z > max.z {
                max.z = point.z
                maxVertices[2] = vertex
            }
        }
        tolerance =
            3 * CGFloat.ulpOfOne
            * (Swift.max(abs(min.x), abs(max.x)) + Swift.max(abs(min.y), abs(max.y))
                + Swift.max(abs(min.z), abs(max.z)))
        return (minVertices, maxVertices)
    }

    private func computeInitialHull() -> ConvexHull {
        let extremes = computeExtremes()
        let min = extremes.min
        let max = extremes.max

        var maxDistance: CGFloat = 0
        var index = 0
        for i in 0..<3 {
            let distance: CGFloat
            switch i {
            case 0: distance = max[0].point.x - min[0].point.x
            case 1: distance = max[1].point.y - min[1].point.y
            default: distance = max[2].point.z - min[2].point.z
            }
            if distance > maxDistance {
                maxDistance = distance
                index = i
            }
        }
        let v0 = min[index]
        let v1 = max[index]

        var v2: VertexNode?
        maxDistance = 0
        let line = Line3(v0.point, v1.point)
        var closestPoint = Vector3()
        for vertex in vertices where vertex !== v0 && vertex !== v1 {
            line.closestPointToPoint(vertex.point, true, &closestPoint)
            let distance = closestPoint.distanceToSquared(vertex.point)
            if distance > maxDistance {
                maxDistance = distance
                v2 = vertex
            }
        }
        guard let v2 else {
            return self
        }

        var v3: VertexNode?
        maxDistance = -1
        var plane = Plane()
        plane.setFromCoplanarPoints(v0.point, v1.point, v2.point)
        for vertex in vertices where vertex !== v0 && vertex !== v1 && vertex !== v2 {
            let distance = abs(plane.distanceToPoint(vertex.point))
            if distance > maxDistance {
                maxDistance = distance
                v3 = vertex
            }
        }
        guard let v3 else {
            return self
        }

        var builtFaces: [Face] = []
        if plane.distanceToPoint(v3.point) < 0 {
            builtFaces = [
                Face.create(v0, v1, v2),
                Face.create(v3, v1, v0),
                Face.create(v3, v2, v1),
                Face.create(v3, v0, v2),
            ]
            for i in 0..<3 {
                let j = (i + 1) % 3
                builtFaces[i + 1].getEdge(2)!.setTwin(builtFaces[0].getEdge(j)!)
                builtFaces[i + 1].getEdge(1)!.setTwin(builtFaces[j + 1].getEdge(0)!)
            }
        } else {
            builtFaces = [
                Face.create(v0, v2, v1),
                Face.create(v3, v0, v1),
                Face.create(v3, v1, v2),
                Face.create(v3, v2, v0),
            ]
            for i in 0..<3 {
                let j = (i + 1) % 3
                builtFaces[i + 1].getEdge(2)!.setTwin(builtFaces[0].getEdge((3 - i) % 3)!)
                builtFaces[i + 1].getEdge(0)!.setTwin(builtFaces[j + 1].getEdge(1)!)
            }
        }
        faces.append(contentsOf: builtFaces)

        for vertex in vertices where vertex !== v0 && vertex !== v1 && vertex !== v2 && vertex !== v3 {
            maxDistance = tolerance
            var maxFace: Face?
            for face in faces {
                let distance = face.distanceToPoint(vertex.point)
                if distance > maxDistance {
                    maxDistance = distance
                    maxFace = face
                }
            }
            if let maxFace {
                _ = addVertexToFace(vertex, maxFace)
            }
        }
        return self
    }

    private func reindexFaces() {
        faces = faces.filter { $0.mark == ConvexHull.visible }
    }

    private func nextVertexToAdd() -> VertexNode? {
        guard !assigned.isEmpty(), let first = assigned.first(), let eyeFace = first.face else { return nil }
        var eyeVertex: VertexNode?
        var maxDistance: CGFloat = 0
        var vertex: VertexNode? = eyeFace.outside
        while let current = vertex {
            let distance = eyeFace.distanceToPoint(current.point)
            if distance > maxDistance {
                maxDistance = distance
                eyeVertex = current
            }
            guard let next = current.next, next.face === eyeFace else { break }
            vertex = next
        }
        return eyeVertex
    }

    private func computeHorizon(_ eyePoint: Vector3, _ crossEdge: HalfEdge?, _ face: Face, _ horizon: inout [HalfEdge])
    {
        deleteFaceVertices(face, nil)
        face.mark = ConvexHull.deleted
        let cross: HalfEdge
        var edge: HalfEdge
        if let crossEdge {
            cross = crossEdge
            guard let next = crossEdge.next else { return }
            edge = next
        } else {
            guard let first = face.getEdge(0) else { return }
            cross = first
            edge = first
        }
        repeat {
            if let twinEdge = edge.twin {
                let oppositeFace = twinEdge.face
                if oppositeFace.mark == ConvexHull.visible {
                    if oppositeFace.distanceToPoint(eyePoint) > tolerance {
                        computeHorizon(eyePoint, twinEdge, oppositeFace, &horizon)
                    } else {
                        horizon.append(edge)
                    }
                }
            }
            guard let next = edge.next else { break }
            edge = next
        } while edge !== cross
    }

    private func addAdjoiningFace(_ eyeVertex: VertexNode, _ horizonEdge: HalfEdge) -> HalfEdge {
        let face = Face.create(eyeVertex, horizonEdge.tail()!, horizonEdge.head())
        faces.append(face)
        face.getEdge(-1)!.setTwin(horizonEdge.twin!)
        return face.getEdge(0)!
    }

    private func addNewFaces(_ eyeVertex: VertexNode, _ horizon: [HalfEdge]) {
        newFaces = []
        var firstSideEdge: HalfEdge?
        var previousSideEdge: HalfEdge?
        for horizonEdge in horizon {
            let sideEdge = addAdjoiningFace(eyeVertex, horizonEdge)
            if let first = firstSideEdge {
                _ = first
                sideEdge.next?.setTwin(previousSideEdge!)
            } else {
                firstSideEdge = sideEdge
            }
            newFaces.append(sideEdge.face)
            previousSideEdge = sideEdge
        }
        if let firstSideEdge {
            firstSideEdge.next?.setTwin(previousSideEdge!)
        }
    }

    private func addVertexToHull(_ eyeVertex: VertexNode) {
        var horizon: [HalfEdge] = []
        unassigned.clear()
        if let face = eyeVertex.face {
            removeVertexFromFace(eyeVertex, face)
            computeHorizon(eyeVertex.point, nil, face, &horizon)
        }
        addNewFaces(eyeVertex, horizon)
        resolveUnassignedPoints(newFaces)
    }

    private func cleanup() {
        assigned.clear()
        unassigned.clear()
        newFaces = []
    }

    private func compute() {
        _ = computeInitialHull()
        while let vertex = nextVertexToAdd() {
            addVertexToHull(vertex)
        }
        reindexFaces()
        cleanup()
    }
}
