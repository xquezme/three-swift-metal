import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath

/// A face of a convex hull half-edge structure.
///
/// ```js
/// const face = Face.create( a, b, c );
/// ```
///
/// ```swift
/// let face = Face.create(a, b, c)
/// ```
@MainActor
public final class Face {
    public var normal = Vector3()
    public var midpoint = Vector3()
    public var area: CGFloat = 0
    public var constant: CGFloat = 0
    public var outside: VertexNode?
    public var mark: Int = 0
    public var edge: HalfEdge?

    public init() {}

    /// Creates a face from three vertex nodes and computes its plane.
    public static func create(_ a: VertexNode, _ b: VertexNode, _ c: VertexNode) -> Face {
        let face = Face()
        let e0 = HalfEdge(vertex: a, face: face)
        let e1 = HalfEdge(vertex: b, face: face)
        let e2 = HalfEdge(vertex: c, face: face)
        e0.next = e1
        e2.prev = e1
        e1.next = e2
        e0.prev = e2
        e2.next = e0
        e1.prev = e0
        face.edge = e0
        return face.compute()
    }

    /// Returns the edge at the given index around the face.
    public func getEdge(_ i: Int) -> HalfEdge? {
        var edge = self.edge
        var index = i
        while index > 0 {
            edge = edge?.next
            index -= 1
        }
        while index < 0 {
            edge = edge?.prev
            index += 1
        }
        return edge
    }

    @discardableResult
    public func compute() -> Face {
        guard let edge, let a = edge.tail(), let b = edge.head() as VertexNode?, let c = edge.next?.head() else {
            return self
        }
        var triangle = Triangle()
        triangle.set(a.point, b.point, c.point)
        triangle.getNormal(&normal)
        triangle.getMidpoint(&midpoint)
        area = triangle.getArea()
        constant = normal.dot(midpoint)
        return self
    }

    /// Returns the signed distance from a point to the face plane.
    public func distanceToPoint(_ point: Vector3) -> CGFloat {
        normal.dot(point) - constant
    }
}

/// A directed half-edge linking a vertex to its face.
@MainActor
public final class HalfEdge {
    public var vertex: VertexNode
    public var prev: HalfEdge?
    public var next: HalfEdge?
    public var twin: HalfEdge?
    public var face: Face

    public init(vertex: VertexNode, face: Face) {
        self.vertex = vertex
        self.face = face
    }

    /// Returns the destination vertex.
    public func head() -> VertexNode { vertex }

    /// Returns the origin vertex, or `nil` for an unlinked edge.
    public func tail() -> VertexNode? { prev?.vertex }

    /// Returns the straight-line edge length, or `-1` when unlinked.
    public func length() -> CGFloat {
        guard let head = head() as VertexNode?, let tail = tail() else { return -1 }
        return tail.point.distanceTo(head.point)
    }

    /// Returns the squared straight-line edge length, or `-1` when unlinked.
    public func lengthSquared() -> CGFloat {
        guard let tail = tail() else { return -1 }
        return tail.point.distanceToSquared(head().point)
    }

    /// Links this edge and the given edge as twins.
    @discardableResult
    public func setTwin(_ edge: HalfEdge) -> HalfEdge {
        twin = edge
        edge.twin = self
        return self
    }
}

/// A vertex node in a convex hull doubly linked list.
@MainActor
public final class VertexNode {
    public var point: Vector3
    public var prev: VertexNode?
    public var next: VertexNode?
    public var face: Face?

    public init(point: Vector3 = Vector3(0, 0, 0)) {
        self.point = point
    }
}

/// A doubly linked list of convex hull vertex nodes.
@MainActor
public final class VertexList {
    public var head: VertexNode?
    public var tail: VertexNode?

    public init() {}

    public func first() -> VertexNode? { head }
    public func last() -> VertexNode? { tail }

    @discardableResult
    public func clear() -> VertexList {
        head = nil
        tail = nil
        return self
    }

    @discardableResult
    public func insertBefore(_ target: VertexNode, _ vertex: VertexNode) -> VertexList {
        vertex.prev = target.prev
        vertex.next = target
        if let prev = vertex.prev { prev.next = vertex } else { head = vertex }
        target.prev = vertex
        return self
    }

    @discardableResult
    public func insertAfter(_ target: VertexNode, _ vertex: VertexNode) -> VertexList {
        vertex.prev = target
        vertex.next = target.next
        if let next = vertex.next { next.prev = vertex } else { tail = vertex }
        target.next = vertex
        return self
    }

    @discardableResult
    public func append(_ vertex: VertexNode) -> VertexList {
        if head == nil { head = vertex } else { tail?.next = vertex }
        vertex.prev = tail
        vertex.next = nil
        tail = vertex
        return self
    }

    @discardableResult
    public func appendChain(_ vertex: VertexNode) -> VertexList {
        var current = vertex
        if head == nil { head = vertex } else { tail?.next = vertex }
        vertex.prev = tail
        while let next = current.next { current = next }
        tail = current
        return self
    }

    @discardableResult
    public func remove(_ vertex: VertexNode) -> VertexList {
        if let prev = vertex.prev { prev.next = vertex.next } else { head = vertex.next }
        if let next = vertex.next { next.prev = vertex.prev } else { tail = vertex.prev }
        return self
    }

    @discardableResult
    public func removeSubList(_ a: VertexNode, _ b: VertexNode) -> VertexList {
        if let prev = a.prev { prev.next = b.next } else { head = b.next }
        if let next = b.next { next.prev = a.prev } else { tail = a.prev }
        return self
    }

    /// Returns whether the list is empty.
    public func isEmpty() -> Bool { head == nil }
}
