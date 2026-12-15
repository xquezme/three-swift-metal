import CoreGraphics
import Foundation

/// An implementation of the earcut polygon triangulation algorithm.
///
/// The implementation uses the mapbox/earcut algorithm used by
/// Three.js. Faces are returned as a flat array of vertex index triples.
///
/// ```js
/// const triangles = THREE.Earcut.triangulate( [ 0, 0, 1, 0, 0, 1 ] );
/// ```
///
/// ```swift
/// let triangles = Earcut.triangulate([0, 0, 1, 0, 0, 1])
/// ```
public enum Earcut: Sendable {
    /// Triangulates 2D points and optional holes.
    ///
    /// - Parameters:
    ///   - data: Flat array of point coordinates.
    ///   - holeIndices: Starting vertex index of each hole in `data`.
    ///   - dim: Number of coordinates per vertex.
    /// - Returns: Vertex indices grouped in triples, one triple per triangle.
    public static func triangulate(
        _ data: [CGFloat],
        _ holeIndices: [Int] = [],
        _ dim: Int = 2,
    ) -> [Int] {
        let context = EarcutContext(data: data, holeIndices: holeIndices, dim: dim)
        defer { context.release() }
        return context.run()
    }
}

private final class EarcutNode {
    let i: Int
    let x: CGFloat
    let y: CGFloat
    var prev: EarcutNode!
    var next: EarcutNode!
    var z: Int32 = 0
    var prevZ: EarcutNode?
    var nextZ: EarcutNode?
    var steiner: Bool = false

    init(_ i: Int, _ x: CGFloat, _ y: CGFloat) {
        self.i = i
        self.x = x
        self.y = y
    }
}

private final class EarcutContext {
    let data: [CGFloat]
    let holeIndices: [Int]
    let dim: Int
    var nodes: [EarcutNode] = []

    init(data: [CGFloat], holeIndices: [Int], dim: Int) {
        self.data = data
        self.holeIndices = holeIndices
        self.dim = dim
    }

    func release() {
        for node in nodes {
            node.prev = nil
            node.next = nil
            node.prevZ = nil
            node.nextZ = nil
        }
        nodes.removeAll()
    }

    func run() -> [Int] {
        let hasHoles = !holeIndices.isEmpty
        let outerLen = hasHoles ? holeIndices[0] * dim : data.count
        guard var outerNode = linkedList(data, 0, outerLen, dim, true) else {
            return []
        }
        var triangles: [Int] = []

        if outerNode.next === outerNode.prev {
            return triangles
        }

        var minX: CGFloat = 0
        var minY: CGFloat = 0
        var invSize: CGFloat = 0

        if hasHoles {
            outerNode = eliminateHoles(outerNode)
        }

        if data.count > 80 * dim {
            minX = data[0]
            minY = data[1]
            var maxX = minX
            var maxY = minY

            var i = dim
            while i < outerLen {
                let x = data[i]
                let y = data[i + 1]
                if x < minX { minX = x }
                if y < minY { minY = y }
                if x > maxX { maxX = x }
                if y > maxY { maxY = y }
                i += dim
            }

            invSize = Swift.max(maxX - minX, maxY - minY)
            invSize = invSize != 0 ? 32767 / invSize : 0
        }

        earcutLinked(&triangles, outerNode, minX, minY, invSize, 0)
        return triangles
    }

    private func createNode(_ i: Int, _ x: CGFloat, _ y: CGFloat) -> EarcutNode {
        let node = EarcutNode(i, x, y)
        nodes.append(node)
        return node
    }

    private func insertNode(_ i: Int, _ x: CGFloat, _ y: CGFloat, _ last: EarcutNode?) -> EarcutNode {
        let p = createNode(i, x, y)
        if let last {
            p.next = last.next
            p.prev = last
            last.next.prev = p
            last.next = p
        } else {
            p.prev = p
            p.next = p
        }
        return p
    }

    private func removeNode(_ p: EarcutNode) {
        p.next.prev = p.prev
        p.prev.next = p.next
        if let prevZ = p.prevZ {
            prevZ.nextZ = p.nextZ
        }
        if let nextZ = p.nextZ {
            nextZ.prevZ = p.prevZ
        }
    }

    private func linkedList(
        _ data: [CGFloat],
        _ start: Int,
        _ end: Int,
        _ dim: Int,
        _ clockwise: Bool,
    ) -> EarcutNode? {
        var last: EarcutNode?

        if clockwise == (signedArea(data, start, end, dim) > 0) {
            var i = start
            while i < end {
                last = insertNode(i / dim, data[i], data[i + 1], last)
                i += dim
            }
        } else {
            var i = end - dim
            while i >= start {
                last = insertNode(i / dim, data[i], data[i + 1], last)
                i -= dim
            }
        }

        if let last, equals(last, last.next) {
            removeNode(last)
            let next = last.next!
            return next
        }

        return last
    }

    private func filterPoints(_ start: EarcutNode?, _ endNode: EarcutNode? = nil) -> EarcutNode? {
        guard let start else { return nil }
        var end = endNode ?? start
        var p = start
        var again: Bool
        repeat {
            again = false

            if !p.steiner, equals(p, p.next) || area(p.prev, p, p.next) == 0 {
                removeNode(p)
                p = p.prev
                end = p
                if p === p.next { break }
                again = true
            } else {
                p = p.next
            }
        } while again || p !== end

        return end
    }

    private func earcutLinked(
        _ triangles: inout [Int],
        _ startEar: EarcutNode?,
        _ minX: CGFloat,
        _ minY: CGFloat,
        _ invSize: CGFloat,
        _ pass: Int,
    ) {
        guard var ear = startEar else { return }

        if pass == 0 && invSize != 0 {
            indexCurve(ear, minX, minY, invSize)
        }

        var stop = ear

        while ear.prev !== ear.next {
            let prev = ear.prev!
            let next = ear.next!

            if invSize != 0 ? isEarHashed(ear, minX, minY, invSize) : isEar(ear) {
                triangles.append(prev.i)
                triangles.append(ear.i)
                triangles.append(next.i)

                removeNode(ear)

                ear = next.next
                stop = next.next

                continue
            }

            ear = next

            if ear === stop {
                if pass == 0 {
                    earcutLinked(&triangles, filterPoints(ear), minX, minY, invSize, 1)
                } else if pass == 1 {
                    let cured = cureLocalIntersections(filterPoints(ear), &triangles)
                    earcutLinked(&triangles, cured, minX, minY, invSize, 2)
                } else if pass == 2 {
                    splitEarcut(ear, &triangles, minX, minY, invSize)
                }
                break
            }
        }
    }

    private func isEar(_ ear: EarcutNode) -> Bool {
        let a = ear.prev!
        let b = ear
        let c = ear.next!

        if area(a, b, c) >= 0 { return false }

        let ax = a.x
        let bx = b.x
        let cx = c.x
        let ay = a.y
        let by = b.y
        let cy = c.y

        let x0 = Swift.min(ax, bx, cx)
        let y0 = Swift.min(ay, by, cy)
        let x1 = Swift.max(ax, bx, cx)
        let y1 = Swift.max(ay, by, cy)

        var p = c.next!
        while p !== a {
            if p.x >= x0, p.x <= x1, p.y >= y0, p.y <= y1,
                pointInTriangleExceptFirst(ax, ay, bx, by, cx, cy, p.x, p.y),
                area(p.prev, p, p.next) >= 0
            {
                return false
            }
            p = p.next!
        }

        return true
    }

    private func isEarHashed(
        _ ear: EarcutNode,
        _ minX: CGFloat,
        _ minY: CGFloat,
        _ invSize: CGFloat,
    ) -> Bool {
        let a = ear.prev!
        let b = ear
        let c = ear.next!

        if area(a, b, c) >= 0 { return false }

        let ax = a.x
        let bx = b.x
        let cx = c.x
        let ay = a.y
        let by = b.y
        let cy = c.y

        let x0 = Swift.min(ax, bx, cx)
        let y0 = Swift.min(ay, by, cy)
        let x1 = Swift.max(ax, bx, cx)
        let y1 = Swift.max(ay, by, cy)

        let minZ = zOrder(x0, y0, minX, minY, invSize)
        let maxZ = zOrder(x1, y1, minX, minY, invSize)

        var p = ear.prevZ
        var n = ear.nextZ

        while let pNode = p, let nNode = n, pNode.z >= minZ, nNode.z <= maxZ {
            if pNode.x >= x0, pNode.x <= x1, pNode.y >= y0, pNode.y <= y1,
                pNode !== a, pNode !== c,
                pointInTriangleExceptFirst(ax, ay, bx, by, cx, cy, pNode.x, pNode.y),
                area(pNode.prev, pNode, pNode.next) >= 0
            {
                return false
            }
            p = pNode.prevZ

            if nNode.x >= x0, nNode.x <= x1, nNode.y >= y0, nNode.y <= y1,
                nNode !== a, nNode !== c,
                pointInTriangleExceptFirst(ax, ay, bx, by, cx, cy, nNode.x, nNode.y),
                area(nNode.prev, nNode, nNode.next) >= 0
            {
                return false
            }
            n = nNode.nextZ
        }

        while let pNode = p, pNode.z >= minZ {
            if pNode.x >= x0, pNode.x <= x1, pNode.y >= y0, pNode.y <= y1,
                pNode !== a, pNode !== c,
                pointInTriangleExceptFirst(ax, ay, bx, by, cx, cy, pNode.x, pNode.y),
                area(pNode.prev, pNode, pNode.next) >= 0
            {
                return false
            }
            p = pNode.prevZ
        }

        while let nNode = n, nNode.z <= maxZ {
            if nNode.x >= x0, nNode.x <= x1, nNode.y >= y0, nNode.y <= y1,
                nNode !== a, nNode !== c,
                pointInTriangleExceptFirst(ax, ay, bx, by, cx, cy, nNode.x, nNode.y),
                area(nNode.prev, nNode, nNode.next) >= 0
            {
                return false
            }
            n = nNode.nextZ
        }

        return true
    }

    private func cureLocalIntersections(
        _ startNode: EarcutNode?,
        _ triangles: inout [Int],
    ) -> EarcutNode? {
        guard let startNode else { return nil }
        var p = startNode
        var start = startNode
        repeat {
            let a = p.prev!
            let b = p.next.next!

            if !equals(a, b), intersects(a, p, p.next, b),
                locallyInside(a, b), locallyInside(b, a)
            {
                triangles.append(a.i)
                triangles.append(p.i)
                triangles.append(b.i)

                removeNode(p)
                removeNode(p.next)

                p = b
                start = b
            }
            p = p.next
        } while p !== start

        return filterPoints(p)
    }

    private func splitEarcut(
        _ startNode: EarcutNode,
        _ triangles: inout [Int],
        _ minX: CGFloat,
        _ minY: CGFloat,
        _ invSize: CGFloat,
    ) {
        var a = startNode
        repeat {
            var b = a.next.next!
            while b !== a.prev {
                if a.i != b.i, isValidDiagonal(a, b) {
                    var c = splitPolygon(a, b)

                    a = filterPoints(a, a.next) ?? a
                    c = filterPoints(c, c.next) ?? c

                    earcutLinked(&triangles, a, minX, minY, invSize, 0)
                    earcutLinked(&triangles, c, minX, minY, invSize, 0)
                    return
                }
                b = b.next!
            }
            a = a.next
        } while a !== startNode
    }

    private func eliminateHoles(_ outerNode: EarcutNode) -> EarcutNode {
        var queue: [EarcutNode] = []

        for i in 0..<holeIndices.count {
            let start = holeIndices[i] * dim
            let end = i < holeIndices.count - 1 ? holeIndices[i + 1] * dim : data.count
            guard let list = linkedList(data, start, end, dim, false) else { continue }
            if list === list.next {
                list.steiner = true
            }
            queue.append(getLeftmost(list))
        }

        queue.sort { compareXYSlope($0, $1) < 0 }

        var outer = outerNode
        for hole in queue {
            outer = eliminateHole(hole, outer)
        }
        return outer
    }

    private func compareXYSlope(_ a: EarcutNode, _ b: EarcutNode) -> CGFloat {
        var result = a.x - b.x
        if result == 0 {
            result = a.y - b.y
            if result == 0 {
                let aSlope = (a.next.y - a.y) / (a.next.x - a.x)
                let bSlope = (b.next.y - b.y) / (b.next.x - b.x)
                result = aSlope - bSlope
            }
        }
        return result
    }

    private func eliminateHole(_ hole: EarcutNode, _ outerNode: EarcutNode) -> EarcutNode {
        guard let bridge = findHoleBridge(hole, outerNode) else {
            return outerNode
        }

        let bridgeReverse = splitPolygon(bridge, hole)

        _ = filterPoints(bridgeReverse, bridgeReverse.next)
        return filterPoints(bridge, bridge.next) ?? bridge
    }

    private func findHoleBridge(_ hole: EarcutNode, _ outerNode: EarcutNode) -> EarcutNode? {
        var p = outerNode
        let hx = hole.x
        let hy = hole.y
        var qx = -CGFloat.infinity
        var m: EarcutNode?

        if equals(hole, p) { return p }
        repeat {
            if equals(hole, p.next) {
                return p.next
            } else if hy <= p.y, hy >= p.next.y, p.next.y != p.y {
                let x = p.x + (hy - p.y) * (p.next.x - p.x) / (p.next.y - p.y)
                if x <= hx, x > qx {
                    qx = x
                    m = p.x < p.next.x ? p : p.next
                    if x == hx { return m }
                }
            }
            p = p.next
        } while p !== outerNode

        guard let first = m else { return nil }

        let stop = first
        let mx = first.x
        let my = first.y
        var tanMin = CGFloat.infinity
        var best = first

        p = first
        repeat {
            if hx >= p.x, p.x >= mx, hx != p.x,
                pointInTriangle(
                    hy < my ? hx : qx,
                    hy,
                    mx,
                    my,
                    hy < my ? qx : hx,
                    hy,
                    p.x,
                    p.y,
                )
            {
                let tan = abs(hy - p.y) / (hx - p.x)
                if locallyInside(p, hole),
                    tan < tanMin
                        || (tan == tanMin && (p.x > best.x || (p.x == best.x && sectorContainsSector(best, p))))
                {
                    best = p
                    tanMin = tan
                }
            }
            p = p.next
        } while p !== stop

        return best
    }

    private func sectorContainsSector(_ m: EarcutNode, _ p: EarcutNode) -> Bool {
        area(m.prev, m, p.prev) < 0 && area(p.next, m, m.next) < 0
    }

    private func indexCurve(
        _ start: EarcutNode,
        _ minX: CGFloat,
        _ minY: CGFloat,
        _ invSize: CGFloat,
    ) {
        var p = start
        repeat {
            if p.z == 0 {
                p.z = zOrder(p.x, p.y, minX, minY, invSize)
            }
            p.prevZ = p.prev
            p.nextZ = p.next
            p = p.next
        } while p !== start

        p.prevZ?.nextZ = nil
        p.prevZ = nil

        _ = sortLinked(p)
    }

    private func sortLinked(_ startList: EarcutNode?) -> EarcutNode? {
        var list = startList
        var inSize = 1
        var numMerges = 0

        repeat {
            var p = list
            list = nil
            var tail: EarcutNode?
            numMerges = 0

            while p != nil {
                numMerges += 1
                var q = p
                var pSize = 0
                var index = 0
                while index < inSize {
                    pSize += 1
                    q = q?.nextZ
                    if q == nil { break }
                    index += 1
                }
                var qSize = inSize

                while pSize > 0 || (qSize > 0 && q != nil) {
                    let e: EarcutNode
                    if pSize != 0, qSize == 0 || q == nil || p!.z <= q!.z {
                        e = p!
                        p = p?.nextZ
                        pSize -= 1
                    } else {
                        e = q!
                        q = q?.nextZ
                        qSize -= 1
                    }

                    if let tailNode = tail {
                        tailNode.nextZ = e
                    } else {
                        list = e
                    }

                    e.prevZ = tail
                    tail = e
                }

                p = q
            }

            tail?.nextZ = nil
            inSize *= 2
        } while numMerges > 1

        return list
    }

    private func zOrder(
        _ x: CGFloat,
        _ y: CGFloat,
        _ minX: CGFloat,
        _ minY: CGFloat,
        _ invSize: CGFloat,
    ) -> Int32 {
        var xInt = toInt32((x - minX) * invSize)
        var yInt = toInt32((y - minY) * invSize)

        xInt = (xInt | (xInt << 8)) & 0x00FF_00FF
        xInt = (xInt | (xInt << 4)) & 0x0F0F_0F0F
        xInt = (xInt | (xInt << 2)) & 0x3333_3333
        xInt = (xInt | (xInt << 1)) & 0x5555_5555

        yInt = (yInt | (yInt << 8)) & 0x00FF_00FF
        yInt = (yInt | (yInt << 4)) & 0x0F0F_0F0F
        yInt = (yInt | (yInt << 2)) & 0x3333_3333
        yInt = (yInt | (yInt << 1)) & 0x5555_5555

        return xInt | (yInt << 1)
    }

    private func toInt32(_ value: CGFloat) -> Int32 {
        guard value.isFinite else { return 0 }
        let truncated = Double(value.rounded(.towardZero))
        var reduced = truncated.truncatingRemainder(dividingBy: 4_294_967_296)
        if reduced < 0 { reduced += 4_294_967_296 }
        if reduced >= 2_147_483_648 { reduced -= 4_294_967_296 }
        return Int32(reduced)
    }

    private func getLeftmost(_ start: EarcutNode) -> EarcutNode {
        var p = start
        var leftmost = start
        repeat {
            if p.x < leftmost.x || (p.x == leftmost.x && p.y < leftmost.y) {
                leftmost = p
            }
            p = p.next
        } while p !== start
        return leftmost
    }

    private func pointInTriangle(
        _ ax: CGFloat,
        _ ay: CGFloat,
        _ bx: CGFloat,
        _ by: CGFloat,
        _ cx: CGFloat,
        _ cy: CGFloat,
        _ px: CGFloat,
        _ py: CGFloat,
    ) -> Bool {
        (cx - px) * (ay - py) >= (ax - px) * (cy - py)
            && (ax - px) * (by - py) >= (bx - px) * (ay - py)
            && (bx - px) * (cy - py) >= (cx - px) * (by - py)
    }

    private func pointInTriangleExceptFirst(
        _ ax: CGFloat,
        _ ay: CGFloat,
        _ bx: CGFloat,
        _ by: CGFloat,
        _ cx: CGFloat,
        _ cy: CGFloat,
        _ px: CGFloat,
        _ py: CGFloat,
    ) -> Bool {
        !(ax == px && ay == py) && pointInTriangle(ax, ay, bx, by, cx, cy, px, py)
    }

    private func isValidDiagonal(_ a: EarcutNode, _ b: EarcutNode) -> Bool {
        guard a.next.i != b.i, a.prev.i != b.i, !intersectsPolygon(a, b) else {
            return false
        }
        let local =
            locallyInside(a, b)
            && locallyInside(b, a)
            && middleInside(a, b)
            && (area(a.prev, a, b.prev) != 0 || area(a, b.prev, b) != 0)
        let zeroLength =
            equals(a, b)
            && area(a.prev, a, a.next) > 0
            && area(b.prev, b, b.next) > 0
        return local || zeroLength
    }

    private func area(_ p: EarcutNode, _ q: EarcutNode, _ r: EarcutNode) -> CGFloat {
        (q.y - p.y) * (r.x - q.x) - (q.x - p.x) * (r.y - q.y)
    }

    private func equals(_ p1: EarcutNode, _ p2: EarcutNode) -> Bool {
        p1.x == p2.x && p1.y == p2.y
    }

    private func intersects(
        _ p1: EarcutNode,
        _ q1: EarcutNode,
        _ p2: EarcutNode,
        _ q2: EarcutNode,
    ) -> Bool {
        let o1 = sign(area(p1, q1, p2))
        let o2 = sign(area(p1, q1, q2))
        let o3 = sign(area(p2, q2, p1))
        let o4 = sign(area(p2, q2, q1))

        if o1 != o2 && o3 != o4 { return true }

        if o1 == 0 && onSegment(p1, p2, q1) { return true }
        if o2 == 0 && onSegment(p1, q2, q1) { return true }
        if o3 == 0 && onSegment(p2, p1, q2) { return true }
        if o4 == 0 && onSegment(p2, q1, q2) { return true }

        return false
    }

    private func onSegment(_ p: EarcutNode, _ q: EarcutNode, _ r: EarcutNode) -> Bool {
        q.x <= Swift.max(p.x, r.x) && q.x >= Swift.min(p.x, r.x)
            && q.y <= Swift.max(p.y, r.y) && q.y >= Swift.min(p.y, r.y)
    }

    private func sign(_ num: CGFloat) -> Int {
        num > 0 ? 1 : num < 0 ? -1 : 0
    }

    private func intersectsPolygon(_ a: EarcutNode, _ b: EarcutNode) -> Bool {
        var p = a
        repeat {
            if p.i != a.i, p.next.i != a.i, p.i != b.i, p.next.i != b.i,
                intersects(p, p.next, a, b)
            {
                return true
            }
            p = p.next
        } while p !== a
        return false
    }

    private func locallyInside(_ a: EarcutNode, _ b: EarcutNode) -> Bool {
        if area(a.prev, a, a.next) < 0 {
            return area(a, b, a.next) >= 0 && area(a, a.prev, b) >= 0
        } else {
            return area(a, b, a.prev) < 0 || area(a, a.next, b) < 0
        }
    }

    private func middleInside(_ a: EarcutNode, _ b: EarcutNode) -> Bool {
        var p = a
        var inside = false
        let px = (a.x + b.x) / 2
        let py = (a.y + b.y) / 2
        repeat {
            if (p.y > py) != (p.next.y > py), p.next.y != p.y,
                px < (p.next.x - p.x) * (py - p.y) / (p.next.y - p.y) + p.x
            {
                inside.toggle()
            }
            p = p.next
        } while p !== a
        return inside
    }

    private func splitPolygon(_ a: EarcutNode, _ b: EarcutNode) -> EarcutNode {
        let a2 = createNode(a.i, a.x, a.y)
        let b2 = createNode(b.i, b.x, b.y)
        let an = a.next!
        let bp = b.prev!

        a.next = b
        b.prev = a

        a2.next = an
        an.prev = a2

        b2.next = a2
        a2.prev = b2

        bp.next = b2
        b2.prev = bp

        return b2
    }

    private func signedArea(_ data: [CGFloat], _ start: Int, _ end: Int, _ dim: Int) -> CGFloat {
        var sum: CGFloat = 0
        var i = start
        var j = end - dim
        while i < end {
            sum += (data[j] - data[i]) * (data[i + 1] + data[j + 1])
            j = i
            i += dim
        }
        return sum
    }
}
