import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMath

/// A mutable sculpting mesh storing vertex, normal, triangle, and face arrays.
///
/// ```js
/// const mesh = new SculptorMesh();
/// mesh.initFromGeometry( geometry );
/// ```
///
/// ```swift
/// let mesh = SculptorMesh()
/// mesh.initFromGeometry(geometry)
/// ```
@MainActor
public final class SculptorMesh {
    public var vertices: [CGFloat] = []
    public var normals: [CGFloat] = []
    public var renderNormals: [CGFloat] = []
    public var faces: [Int] = []
    public var triangles: [Int] = []
    public var verticesRingVert: [Int] = []
    public var verticesRingFace: [Int] = []
    public var verticesOnEdge: [Int] = []
    public var verticesTagFlags: [Int] = []
    public var verticesSculptFlags: [Int] = []
    public var faceNormals: [CGFloat] = []
    public var faceBoxes: [CGFloat] = []
    public var faceCenters: [CGFloat] = []
    public var facePosInLeaf: [Int] = []
    public var faceLeaf: [Int] = []
    public var facesTagFlags: [Int] = []
    public var topologyVersion = 0
    public var sculptFlag = 0
    public var tagFlag = 0

    private var nbVertices = 0
    private var nbFaces = 0
    var ringVert: [[Int]] = []
    var ringFace: [[Int]] = []
    var leafFaces: [[Int]] = []

    public init() {}

    public func getNbVertices() -> Int { nbVertices }
    public func getNbFaces() -> Int { nbFaces }
    public func getNbTriangles() -> Int { nbFaces }
    public func getVertices() -> [CGFloat] { vertices }
    public func getNormals() -> [CGFloat] { normals }
    public func getRenderNormals() -> [CGFloat] { renderNormals }
    public func getFaces() -> [Int] { faces }
    public func getTriangles() -> [Int] { triangles }
    public func getVerticesRingVert() -> [Int] { verticesRingVert }
    public func getVerticesRingFace() -> [Int] { verticesRingFace }
    public func getVerticesOnEdge() -> [Int] { verticesOnEdge }
    public func getVerticesTagFlags() -> [Int] { verticesTagFlags }
    public func getVerticesSculptFlags() -> [Int] { verticesSculptFlags }
    public func getFaceNormals() -> [CGFloat] { faceNormals }
    public func getFaceBoxes() -> [CGFloat] { faceBoxes }
    public func getFaceCenters() -> [CGFloat] { faceCenters }
    public func getFacePosInLeaf() -> [Int] { facePosInLeaf }
    public func getFaceLeaf() -> [Int] { faceLeaf }
    public func getFacesTagFlags() -> [Int] { facesTagFlags }
    public func getTopologyVersion() -> Int { topologyVersion }
    public func getSculptFlag() -> Int { sculptFlag }
    public func nextTagFlag() -> Int {
        tagFlag += 1
        return tagFlag
    }
    public func nextSculptFlag() -> Int {
        sculptFlag += 1
        return sculptFlag
    }

    public func addNbVertice(_ nb: Int) {
        nbVertices += nb
        if nbVertices < 0 { nbVertices = 0 }
        if nb > 0 {
            ensureVertexCapacity(nbVertices)
            while ringVert.count < nbVertices {
                ringVert.append([])
                ringFace.append([])
            }
            if verticesRingVert.count < nbVertices {
                verticesRingVert.append(contentsOf: [Int](repeating: 0, count: nbVertices - verticesRingVert.count))
                verticesRingFace.append(contentsOf: [Int](repeating: 0, count: nbVertices - verticesRingFace.count))
            }
        } else if nb < 0 {
            if ringVert.count > nbVertices {
                let removeCount = ringVert.count - nbVertices
                ringVert.removeLast(removeCount)
                ringFace.removeLast(min(removeCount, ringFace.count))
            }
            if verticesRingVert.count > nbVertices {
                verticesRingVert.removeLast(verticesRingVert.count - nbVertices)
                verticesRingFace.removeLast(verticesRingFace.count - nbVertices)
            }
        }
    }

    public func addNbFace(_ nb: Int) {
        nbFaces += nb
        if nbFaces < 0 { nbFaces = 0 }
        if nb > 0 { ensureFaceCapacity(nbFaces) }
        topologyVersion += 1
    }

    public func markTopologyChanged() { topologyVersion += 1 }

    /// Initializes mesh arrays from a BufferGeometry.
    public func initFromGeometry(_ geometry: BufferGeometry) {
        guard let position = geometry.attributes["position"] as? BufferAttribute else { return }
        vertices = (0..<position.count).flatMap { [position.getX($0), position.getY($0), position.getZ($0)] }
        if let index = geometry.index {
            triangles = (0..<index.count).map { Int(index.getX($0)) }
        } else {
            triangles = Array(0..<position.count)
        }
        let vertexCount = vertices.count / 3
        let faceCount = triangles.count / 3
        nbVertices = vertexCount
        nbFaces = faceCount
        var f: [Int] = []
        f.reserveCapacity(faceCount * 4)
        var t = 0
        while t + 2 < triangles.count {
            f.append(triangles[t])
            f.append(triangles[t + 1])
            f.append(triangles[t + 2])
            f.append(Int(SculptorUtils.TRI_INDEX))
            t += 3
        }
        faces = f
        triangles = [Int](repeating: 0, count: faceCount * 3)
        normals = [CGFloat](repeating: 0, count: vertexCount * 3)
        renderNormals = [CGFloat](repeating: 0, count: vertexCount * 3)
        verticesOnEdge = [Int](repeating: 0, count: vertexCount)
        verticesRingVert = [Int](repeating: 0, count: vertexCount)
        verticesRingFace = [Int](repeating: 0, count: vertexCount)
        verticesTagFlags = [Int](repeating: 0, count: vertexCount)
        verticesSculptFlags = [Int](repeating: 0, count: vertexCount)
        facesTagFlags = [Int](repeating: 0, count: faceCount)
        faceNormals = [CGFloat](repeating: 0, count: faceCount * 3)
        faceCenters = [CGFloat](repeating: 0, count: faceCount * 3)
        faceBoxes = [CGFloat](repeating: 0, count: faceCount * 6)
        facePosInLeaf = Array(0..<faceCount)
        faceLeaf = [Int](repeating: 0, count: faceCount)
        leafFaces = [Array(0..<faceCount)]
        initTopology()
        topologyVersion = 0
        tagFlag = 0
        sculptFlag = 0
        markTopologyChanged()
        updateRenderTriangles(Array(0..<faceCount))
        updateGeometry(Array(0..<faceCount), Array(0..<vertexCount))
    }

    private func initTopology() {
        ringVert = [[Int]](repeating: [], count: nbVertices)
        ringFace = [[Int]](repeating: [], count: nbVertices)
        for face in 0..<nbFaces {
            let base = face * 4
            guard base + 2 < faces.count else { continue }
            for k in 0..<3 {
                let vertex = faces[base + k]
                if vertex >= 0 && vertex < nbVertices {
                    ringFace[vertex].append(face)
                }
            }
        }
        ensureVertexCapacity(max(nbVertices, 1))
        for vertex in 0..<nbVertices {
            computeRingVertices(vertex)
            verticesOnEdge[vertex] = ringVert[vertex].count != ringFace[vertex].count ? 1 : 0
        }
    }

    func computeRingVertices(_ iVert: Int) {
        guard iVert >= 0 && iVert < ringVert.count && iVert < ringFace.count else { return }
        let flag = nextTagFlag()
        var ring: [Int] = []
        for face in ringFace[iVert] {
            let base = face * 4
            guard base + 2 < faces.count else { continue }
            var iVer1 = faces[base]
            var iVer2 = faces[base + 1]
            if iVer1 == iVert { iVer1 = faces[base + 2] } else if iVer2 == iVert { iVer2 = faces[base + 2] }
            if iVer1 >= 0 && iVer1 < verticesTagFlags.count && verticesTagFlags[iVer1] != flag {
                verticesTagFlags[iVer1] = flag
                ring.append(iVer1)
            }
            if iVer2 >= 0 && iVer2 < verticesTagFlags.count && verticesTagFlags[iVer2] != flag {
                verticesTagFlags[iVer2] = flag
                ring.append(iVer2)
            }
        }
        ringVert[iVert] = ring
    }

    /// Returns unique vertices referenced by the given faces.
    public func getVerticesFromFaces(_ iFaces: [Int]) -> [Int] {
        var seen = Set<Int>()
        var result: [Int] = []
        for face in iFaces {
            let base = face * 4
            guard base + 2 < faces.count else { continue }
            for i in 0..<3 {
                let vertex = faces[base + i]
                if seen.insert(vertex).inserted { result.append(vertex) }
            }
        }
        return result
    }

    /// Returns faces that reference any vertex in `iVerts`.
    public func getFacesFromVertices(_ iVerts: [Int]) -> [Int] {
        var seen = Set<Int>()
        var result: [Int] = []
        for vertex in iVerts where vertex >= 0 && vertex < ringFace.count {
            for face in ringFace[vertex] {
                if seen.insert(face).inserted { result.append(face) }
            }
        }
        return result
    }

    /// Expands a face selection by a number of vertex/face rings.
    public func expandsFaces(_ iFaces: [Int], _ nRing: Int) -> [Int] {
        var result = iFaces
        var seen = Set(result)
        var begin = 0
        var end = result.count
        var remaining = nRing
        while remaining > 0 {
            remaining -= 1
            var nextEnd = end
            var i = begin
            while i < end {
                let face = result[i]
                let base = face * 4
                if base + 2 < faces.count {
                    for k in 0..<3 {
                        let vertex = faces[base + k]
                        if vertex >= 0 && vertex < ringFace.count {
                            for neighbor in ringFace[vertex] where seen.insert(neighbor).inserted {
                                result.append(neighbor)
                                nextEnd += 1
                            }
                        }
                    }
                }
                i += 1
            }
            begin = end
            end = nextEnd
        }
        return result
    }

    /// Expands a vertex selection by a number of face rings.
    public func expandsVertices(_ iVerts: [Int], _ nRing: Int) -> [Int] {
        var result = iVerts
        var seen = Set(result)
        var begin = 0
        var end = result.count
        var remaining = nRing
        while remaining > 0 {
            remaining -= 1
            var nextEnd = end
            var i = begin
            while i < end {
                let vertex = result[i]
                if vertex >= 0 && vertex < ringVert.count {
                    for neighbor in ringVert[vertex] where seen.insert(neighbor).inserted {
                        result.append(neighbor)
                        nextEnd += 1
                    }
                }
                i += 1
            }
            begin = end
            end = nextEnd
        }
        return result
    }

    public func updateRenderTriangles(_ iFaces: [Int]) {
        for face in iFaces {
            let idt = face * 3
            let idf = face * 4
            guard idf + 2 < faces.count, idt + 2 < triangles.count else { continue }
            triangles[idt] = faces[idf]
            triangles[idt + 1] = faces[idf + 1]
            triangles[idt + 2] = faces[idf + 2]
        }
    }

    public func updateVerticesOnEdge(_ iVerts: [Int]) {
        for vertex in iVerts where vertex >= 0 && vertex < ringVert.count && vertex < ringFace.count {
            if vertex >= verticesOnEdge.count {
                verticesOnEdge.append(contentsOf: [Int](repeating: 0, count: vertex + 1 - verticesOnEdge.count))
            }
            verticesOnEdge[vertex] = ringVert[vertex].count != ringFace[vertex].count ? 1 : 0
        }
    }

    public func updateTopology(_ iFaces: [Int], _ iVerts: [Int]) {
        updateRenderTriangles(iFaces)
        updateVerticesOnEdge(iVerts)
    }

    public func reAllocateArrays(_ nbAddElements: Int) {
        var capacity = faces.count / 4
        let requiredCount = nbFaces + nbAddElements
        if capacity < requiredCount || capacity > requiredCount * 4 {
            resizeFaceArrays(to: max(requiredCount * 2, requiredCount))
        }
        capacity = vertices.count / 3
        let requiredVertices = nbVertices + nbAddElements
        if capacity < requiredVertices || capacity > requiredVertices * 4 {
            resizeVertexArrays(to: max(requiredVertices * 2, requiredVertices))
        }
    }

    func trimCapacity() {
        let faceCapacity = faces.count / 4
        if faceCapacity != nbFaces {
            resizeFaceArrays(to: nbFaces)
        }
        let vertexCapacity = vertices.count / 3
        if vertexCapacity != nbVertices {
            resizeVertexArrays(to: nbVertices)
        }
        if ringVert.count != nbVertices {
            if ringVert.count < nbVertices {
                ringVert.append(contentsOf: [[Int]](repeating: [], count: nbVertices - ringVert.count))
                ringFace.append(contentsOf: [[Int]](repeating: [], count: nbVertices - ringFace.count))
            } else {
                ringVert.removeLast(ringVert.count - nbVertices)
                ringFace.removeLast(ringFace.count - nbVertices)
            }
        }
    }

    func ensureFaceCapacity(_ count: Int) {
        if faces.count / 4 < count {
            resizeFaceArrays(to: max(count * 2, count))
        }
    }

    func ensureVertexCapacity(_ count: Int) {
        if vertices.count / 3 < count {
            resizeVertexArrays(to: max(count * 2, count))
        }
    }

    func prepareVertexSlot(_ index: Int) {
        ensureVertexCapacity(index + 1)
        while ringVert.count <= index {
            ringVert.append([])
            ringFace.append([])
        }
        if verticesRingVert.count <= index {
            verticesRingVert.append(contentsOf: [Int](repeating: 0, count: index + 1 - verticesRingVert.count))
            verticesRingFace.append(contentsOf: [Int](repeating: 0, count: index + 1 - verticesRingFace.count))
        }
    }

    private func resizeFaceArrays(to count: Int) {
        let target = max(count, 0)
        faces = resize(faces, to: target * 4, fill: 0)
        triangles = resize(triangles, to: target * 3, fill: 0)
        faceBoxes = resize(faceBoxes, to: target * 6, fill: 0)
        faceNormals = resize(faceNormals, to: target * 3, fill: 0)
        faceCenters = resize(faceCenters, to: target * 3, fill: 0)
        facesTagFlags = resize(facesTagFlags, to: target, fill: 0)
        facePosInLeaf = resize(facePosInLeaf, to: target, fill: 0)
        faceLeaf = resize(faceLeaf, to: target, fill: -1)
    }

    private func resizeVertexArrays(to count: Int) {
        let target = max(count, 0)
        vertices = resize(vertices, to: target * 3, fill: 0)
        normals = resize(normals, to: target * 3, fill: 0)
        renderNormals = resize(renderNormals, to: target * 3, fill: 0)
        verticesOnEdge = resize(verticesOnEdge, to: target, fill: 0)
        verticesTagFlags = resize(verticesTagFlags, to: target, fill: 0)
        verticesSculptFlags = resize(verticesSculptFlags, to: target, fill: 0)
        verticesRingVert = resize(verticesRingVert, to: target, fill: 0)
        verticesRingFace = resize(verticesRingFace, to: target, fill: 0)
    }

    private func resize<T>(_ array: [T], to count: Int, fill: T) -> [T] {
        var result = [T](repeating: fill, count: count)
        let copyCount = min(array.count, count)
        if copyCount > 0 {
            result.replaceSubrange(0..<copyCount, with: array[0..<copyCount])
        }
        return result
    }

    public func balanceOctree() {}

    /// Returns candidate faces intersecting a local-space ray.
    public func intersectRay(_ vNear: Vector3, _ eyeDir: Vector3) -> [Int] {
        var result: [Int] = []
        for face in 0..<nbFaces {
            let base = face * 4
            guard base + 2 < faces.count else { continue }
            let i0 = faces[base] * 3
            let i1 = faces[base + 1] * 3
            let i2 = faces[base + 2] * 3
            guard i0 + 2 < vertices.count, i1 + 2 < vertices.count, i2 + 2 < vertices.count else { continue }
            let v1 = Vector3(vertices[i0], vertices[i0 + 1], vertices[i0 + 2])
            let v2 = Vector3(vertices[i1], vertices[i1 + 1], vertices[i1 + 2])
            let v3 = Vector3(vertices[i2], vertices[i2 + 1], vertices[i2 + 2])
            var hit = Vector3()
            let distance = SculptorUtils.intersectionRayTriangle(vNear, eyeDir, v1, v2, v3, &hit)
            if distance >= 0 { result.append(face) }
        }
        return result
    }

    /// Returns candidate faces intersecting a local-space sphere.
    public func intersectSphere(_ center: Vector3, _ radiusSq: CGFloat, collectLeaves: Bool = false) -> [Int] {
        var result: [Int] = []
        for face in 0..<nbFaces {
            let base = face * 4
            guard base + 2 < faces.count else { continue }
            let i0 = faces[base] * 3
            let i1 = faces[base + 1] * 3
            let i2 = faces[base + 2] * 3
            guard i0 + 2 < vertices.count, i1 + 2 < vertices.count, i2 + 2 < vertices.count else { continue }
            let v1 = Vector3(vertices[i0], vertices[i0 + 1], vertices[i0 + 2])
            let v2 = Vector3(vertices[i1], vertices[i1 + 1], vertices[i1 + 2])
            let v3 = Vector3(vertices[i2], vertices[i2 + 1], vertices[i2 + 2])
            if SculptorUtils.triangleInsideSphere(center, radiusSq, v1, v2, v3) {
                result.append(face)
            }
        }
        return result
    }

    func updateGeometry(_ iFaces: [Int], _ iVerts: [Int]) {
        updateFaceAttributes(iFaces)
        updateNormals(iVerts)
    }

    private func updateFaceAttributes(_ iFaces: [Int]) {
        guard !iFaces.isEmpty else { return }
        for face in iFaces {
            let base = face * 4
            guard base + 2 < faces.count, face * 6 + 5 < faceBoxes.count else { continue }
            let i0 = faces[base] * 3
            let i1 = faces[base + 1] * 3
            let i2 = faces[base + 2] * 3
            guard i0 + 2 < vertices.count, i1 + 2 < vertices.count, i2 + 2 < vertices.count else { continue }
            let v1x = vertices[i0]
            let v1y = vertices[i0 + 1]
            let v1z = vertices[i0 + 2]
            let v2x = vertices[i1]
            let v2y = vertices[i1 + 1]
            let v2z = vertices[i1 + 2]
            let v3x = vertices[i2]
            let v3y = vertices[i2 + 1]
            let v3z = vertices[i2 + 2]
            let ax = v2x - v1x
            let ay = v2y - v1y
            let az = v2z - v1z
            let bx = v3x - v1x
            let by = v3y - v1y
            let bz = v3z - v1z
            faceNormals[face * 3] = ay * bz - az * by
            faceNormals[face * 3 + 1] = az * bx - ax * bz
            faceNormals[face * 3 + 2] = ax * by - ay * bx
            let xmin = min(v1x, min(v2x, v3x))
            let xmax = max(v1x, max(v2x, v3x))
            let ymin = min(v1y, min(v2y, v3y))
            let ymax = max(v1y, max(v2y, v3y))
            let zmin = min(v1z, min(v2z, v3z))
            let zmax = max(v1z, max(v2z, v3z))
            faceBoxes[face * 6] = xmin
            faceBoxes[face * 6 + 1] = ymin
            faceBoxes[face * 6 + 2] = zmin
            faceBoxes[face * 6 + 3] = xmax
            faceBoxes[face * 6 + 4] = ymax
            faceBoxes[face * 6 + 5] = zmax
            faceCenters[face * 3] = (xmin + xmax) * 0.5
            faceCenters[face * 3 + 1] = (ymin + ymax) * 0.5
            faceCenters[face * 3 + 2] = (zmin + zmax) * 0.5
        }
    }

    private func updateNormals(_ iVerts: [Int]) {
        ensureVertexCapacity(nbVertices)
        for vertex in iVerts {
            let ind = vertex * 3
            guard ind + 2 < normals.count, ind + 2 < renderNormals.count else { continue }
            let faces = vertex < ringFace.count ? ringFace[vertex] : []
            var nx: CGFloat = 0
            var ny: CGFloat = 0
            var nz: CGFloat = 0
            for face in faces {
                let id = face * 3
                guard id + 2 < faceNormals.count else { continue }
                nx += faceNormals[id]
                ny += faceNormals[id + 1]
                nz += faceNormals[id + 2]
            }
            let inverseCount: CGFloat = faces.isEmpty ? 0 : 1 / CGFloat(faces.count)
            nx *= inverseCount
            ny *= inverseCount
            nz *= inverseCount
            normals[ind] = nx
            normals[ind + 1] = ny
            normals[ind + 2] = nz
            let length = sqrt(nx * nx + ny * ny + nz * nz)
            let invLength: CGFloat = length > 0 ? 1 / length : 0
            renderNormals[ind] = nx * invLength
            renderNormals[ind + 1] = ny * invLength
            renderNormals[ind + 2] = nz * invLength
        }
    }
}
