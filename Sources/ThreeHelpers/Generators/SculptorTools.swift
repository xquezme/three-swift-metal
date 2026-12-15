import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath

/// Sculpting tools operating on `SculptorMesh` vertex arrays.
@MainActor
public enum SculptorTools {
    private static let maxEdgeKeyStride = 94_906_265
    private static let triIndex = Int(SculptorUtils.TRI_INDEX)

    private enum EdgeKey: Hashable {
        case numeric(Int)
        case string(String)
    }

    private struct SubdivisionState {
        let mesh: SculptorMesh
        var verticesMap: [EdgeKey: Int] = [:]
        var edgeKeyStride = 0
        var stringEdgeKeys = false
        let center: Vector3
        let radius2: CGFloat
        let edgeMax2: CGFloat

        init(mesh: SculptorMesh, center: Vector3, radius2: CGFloat, edgeMax2: CGFloat) {
            self.mesh = mesh
            self.center = center
            self.radius2 = radius2
            self.edgeMax2 = edgeMax2
        }
    }

    private struct DecimationState {
        let mesh: SculptorMesh
        var iTrisToDelete: [Int] = []
        var iVertsToDelete: [Int] = []
        var iVertsDecimated: [Int] = []

        init(mesh: SculptorMesh) {
            self.mesh = mesh
        }
    }

    private static func falloff(_ dist: CGFloat) -> CGFloat {
        let d2 = dist * dist
        return 3 * d2 * d2 - 4 * d2 * dist + 1
    }

    // MARK: - Subdivision

    private static func subEdgeKey(_ iv1: Int, _ iv2: Int, _ state: SubdivisionState) -> EdgeKey {
        let low = min(iv1, iv2)
        let high = max(iv1, iv2)
        if state.stringEdgeKeys {
            return .string("\(low)+\(high)")
        }
        return .numeric(low * state.edgeKeyStride + high)
    }

    private static func subFillTriangle(
        _ iTri: Int,
        _ iv1: Int,
        _ iv2: Int,
        _ iv3: Int,
        _ ivMid: Int,
        _ state: inout SubdivisionState,
    ) {
        let mesh = state.mesh
        let j = iTri * 4
        mesh.faces[j] = iv1
        mesh.faces[j + 1] = ivMid
        mesh.faces[j + 2] = iv3
        mesh.faces[j + 3] = triIndex
        let leaf = mesh.faceLeaf[iTri]
        let iNewTri = mesh.getNbTriangles()
        mesh.ensureFaceCapacity(iNewTri + 1)

        mesh.ringVert[ivMid].append(iv3)
        mesh.ringVert[iv3].append(ivMid)

        mesh.ringFace[ivMid].append(iTri)
        mesh.ringFace[ivMid].append(iNewTri)

        let newBase = iNewTri * 4
        mesh.faces[newBase] = ivMid
        mesh.faces[newBase + 1] = iv2
        mesh.faces[newBase + 2] = iv3
        mesh.faces[newBase + 3] = triIndex
        mesh.faceLeaf[iNewTri] = leaf
        mesh.facePosInLeaf[iNewTri] = mesh.leafFaces[leaf].count
        mesh.ringFace[iv3].append(iNewTri)
        SculptorUtils.replaceElement(&mesh.ringFace[iv2], iTri, iNewTri)
        mesh.leafFaces[leaf].append(iNewTri)
        mesh.addNbFace(1)
    }

    private static func subFillTriangles(
        _ iTris: [Int],
        _ state: inout SubdivisionState,
    ) -> [Int] {
        let mesh = state.mesh
        var iTrisNext: [Int] = []
        let vMap = state.verticesMap

        for iTri in iTris {
            let j = iTri * 4
            let iv1 = mesh.faces[j]
            let iv2 = mesh.faces[j + 1]
            let iv3 = mesh.faces[j + 2]
            let val1 = vMap[subEdgeKey(iv1, iv2, state)]
            let val2 = vMap[subEdgeKey(iv2, iv3, state)]
            let val3 = vMap[subEdgeKey(iv1, iv3, state)]
            let num1 = mesh.ringVert[iv1].count
            let num2 = mesh.ringVert[iv2].count
            let num3 = mesh.ringVert[iv3].count
            var split = 0
            if val1 != nil {
                if val2 != nil {
                    if val3 != nil {
                        if num1 < num2 && num1 < num3 { split = 2 } else if num2 < num3 { split = 3 } else { split = 1 }
                    } else if num1 < num3 {
                        split = 2
                    } else {
                        split = 1
                    }
                } else if val3 != nil && num2 < num3 {
                    split = 3
                } else {
                    split = 1
                }
            } else if val2 != nil {
                if val3 != nil && num2 < num1 { split = 3 } else { split = 2 }
            } else if val3 != nil {
                split = 3
            }

            if split == 1, let mid = val1 {
                subFillTriangle(iTri, iv1, iv2, iv3, mid, &state)
            } else if split == 2, let mid = val2 {
                subFillTriangle(iTri, iv2, iv3, iv1, mid, &state)
            } else if split == 3, let mid = val3 {
                subFillTriangle(iTri, iv3, iv1, iv2, mid, &state)
            } else {
                continue
            }
            iTrisNext.append(iTri)
            iTrisNext.append(mesh.getNbTriangles() - 1)
        }
        return iTrisNext
    }

    private static func halfEdgeSplit(
        _ iTri: Int,
        _ iv1: Int,
        _ iv2: Int,
        _ iv3: Int,
        _ state: inout SubdivisionState,
    ) {
        let mesh = state.mesh
        let key = subEdgeKey(iv1, iv2, state)
        var isNewVertex = false
        var ivMid = state.verticesMap[key]
        if ivMid == nil {
            ivMid = mesh.getNbVertices()
            isNewVertex = true
            state.verticesMap[key] = ivMid
            mesh.prepareVertexSlot(ivMid!)
        }
        let mid = ivMid!

        mesh.ringVert[iv3].append(mid)
        var id = iTri * 4
        mesh.faces[id] = iv1
        mesh.faces[id + 1] = mid
        mesh.faces[id + 2] = iv3
        mesh.faces[id + 3] = triIndex

        let iNewTri = mesh.getNbTriangles()
        mesh.ensureFaceCapacity(iNewTri + 1)
        id = iNewTri * 4
        mesh.faces[id] = mid
        mesh.faces[id + 1] = iv2
        mesh.faces[id + 2] = iv3
        mesh.faces[id + 3] = triIndex

        mesh.ringFace[iv3].append(iNewTri)
        SculptorUtils.replaceElement(&mesh.ringFace[iv2], iTri, iNewTri)
        let leaf = mesh.faceLeaf[iTri]
        mesh.faceLeaf[iNewTri] = leaf
        mesh.facePosInLeaf[iNewTri] = mesh.leafFaces[leaf].count
        mesh.leafFaces[leaf].append(iNewTri)

        if !isNewVertex {
            mesh.ringVert[mid].append(iv3)
            mesh.ringFace[mid].append(iTri)
            mesh.ringFace[mid].append(iNewTri)
            mesh.addNbFace(1)
            return
        }

        let id1 = iv1 * 3
        let id2 = iv2 * 3
        let v1x = mesh.vertices[id1]
        let v1y = mesh.vertices[id1 + 1]
        let v1z = mesh.vertices[id1 + 2]
        let n1x = mesh.normals[id1]
        let n1y = mesh.normals[id1 + 1]
        let n1z = mesh.normals[id1 + 2]
        let v2x = mesh.vertices[id2]
        let v2y = mesh.vertices[id2 + 1]
        let v2z = mesh.vertices[id2 + 2]
        let n2x = mesh.normals[id2]
        let n2y = mesh.normals[id2 + 1]
        let n2z = mesh.normals[id2 + 2]

        let n1n2x = n1x + n2x
        let n1n2y = n1y + n2y
        let n1n2z = n1z + n2z
        id = mid * 3
        mesh.normals[id] = n1n2x * 0.5
        mesh.normals[id + 1] = n1n2y * 0.5
        mesh.normals[id + 2] = n1n2z * 0.5

        var nn1x = n1x
        var nn1y = n1y
        var nn1z = n1z
        var len = nn1x * nn1x + nn1y * nn1y + nn1z * nn1z
        if len == 0 {
            nn1x = 1
        } else {
            len = 1 / sqrt(len)
            nn1x *= len
            nn1y *= len
            nn1z *= len
        }

        var nn2x = n2x
        var nn2y = n2y
        var nn2z = n2z
        len = nn2x * nn2x + nn2y * nn2y + nn2z * nn2z
        if len == 0 {
            nn2x = 1
        } else {
            len = 1 / sqrt(len)
            nn2x *= len
            nn2y *= len
            nn2z *= len
        }

        let d = nn1x * nn2x + nn1y * nn2y + nn1z * nn2z
        var angle: CGFloat = 0
        if d <= -1 { angle = .pi } else if d >= 1 { angle = 0 } else { angle = acos(d) }

        let ex = v1x - v2x
        let ey = v1y - v2y
        let ez = v1z - v2z
        var offset = angle * 0.12 * sqrt(ex * ex + ey * ey + ez * ez)
        len = n1n2x * n1n2x + n1n2y * n1n2y + n1n2z * n1n2z
        if len > 0 { offset /= sqrt(len) }
        if (ex * (nn1x - nn2x) + ey * (nn1y - nn2y) + ez * (nn1z - nn2z)) < 0 { offset = -offset }
        mesh.vertices[id] = (v1x + v2x) * 0.5 + n1n2x * offset
        mesh.vertices[id + 1] = (v1y + v2y) * 0.5 + n1n2y * offset
        mesh.vertices[id + 2] = (v1z + v2z) * 0.5 + n1n2z * offset

        mesh.ringVert[mid] = [iv1, iv2, iv3]
        mesh.ringFace[mid] = [iTri, iNewTri]
        SculptorUtils.replaceElement(&mesh.ringVert[iv1], iv2, mid)
        SculptorUtils.replaceElement(&mesh.ringVert[iv2], iv1, mid)
        mesh.addNbVertice(1)
        mesh.addNbFace(1)
    }

    private static func subFindSplit(
        _ iTri: Int,
        checkInsideSphere: Bool,
        _ state: inout SubdivisionState,
    ) -> Int {
        let mesh = state.mesh
        let id = iTri * 4
        let ind1 = mesh.faces[id] * 3
        let ind2 = mesh.faces[id + 1] * 3
        let ind3 = mesh.faces[id + 2] * 3
        let v1 = Vector3(mesh.vertices[ind1], mesh.vertices[ind1 + 1], mesh.vertices[ind1 + 2])
        let v2 = Vector3(mesh.vertices[ind2], mesh.vertices[ind2 + 1], mesh.vertices[ind2 + 2])
        let v3 = Vector3(mesh.vertices[ind3], mesh.vertices[ind3 + 1], mesh.vertices[ind3 + 2])

        if checkInsideSphere && !SculptorUtils.triangleInsideSphere(state.center, state.radius2, v1, v2, v3) {
            return 0
        }

        let length1 = SculptorUtils.sqrDist(v1, v2)
        let length2 = SculptorUtils.sqrDist(v2, v3)
        let length3 = SculptorUtils.sqrDist(v1, v3)
        if length1 > length2 && length1 > length3 {
            return length1 > state.edgeMax2 ? 1 : 0
        } else if length2 > length3 {
            return length2 > state.edgeMax2 ? 2 : 0
        } else {
            return length3 > state.edgeMax2 ? 3 : 0
        }
    }

    private static func subdivide(
        _ iTris: [Int],
        _ state: inout SubdivisionState,
    ) -> [Int] {
        let mesh = state.mesh
        let nbVertsInit = mesh.getNbVertices()
        let nbTrisInit = mesh.getNbTriangles()
        state.verticesMap.removeAll(keepingCapacity: true)

        var iTrisSubd: [Int] = []
        var splitArr: [UInt8] = []
        for iTri in iTris {
            let splitNum = subFindSplit(iTri, checkInsideSphere: true, &state)
            if splitNum == 0 { continue }
            splitArr.append(UInt8(splitNum))
            iTrisSubd.append(iTri)
        }

        if iTrisSubd.isEmpty {
            mesh.reAllocateArrays(0)
            return iTris
        }

        if iTrisSubd.count > 5 {
            iTrisSubd = mesh.expandsFaces(iTrisSubd, 3)
            var newSplit = [UInt8](repeating: 0, count: iTrisSubd.count)
            for i in 0..<splitArr.count { newSplit[i] = splitArr[i] }
            splitArr = newSplit
        }

        state.edgeKeyStride = mesh.getNbVertices() + iTrisSubd.count + 1
        state.stringEdgeKeys = state.edgeKeyStride > maxEdgeKeyStride

        mesh.reAllocateArrays(splitArr.count)
        for i in 0..<iTrisSubd.count {
            let iTri = iTrisSubd[i]
            var splitNum = Int(splitArr[i])
            if splitNum == 0 { splitNum = subFindSplit(iTri, checkInsideSphere: false, &state) }
            let ind = iTri * 4
            let a = mesh.faces[ind]
            let b = mesh.faces[ind + 1]
            let c = mesh.faces[ind + 2]
            if splitNum == 1 {
                halfEdgeSplit(iTri, a, b, c, &state)
            } else if splitNum == 2 {
                halfEdgeSplit(iTri, b, c, a, &state)
            } else if splitNum == 3 {
                halfEdgeSplit(iTri, c, a, b, &state)
            }
        }

        let nbNewTris = mesh.getNbTriangles() - nbTrisInit
        var newTriangles = (0..<nbNewTris).map { nbTrisInit + $0 }
        newTriangles = mesh.expandsFaces(newTriangles, 1)

        var combinedTris = iTris
        combinedTris.append(contentsOf: newTriangles)

        let tagFlag = mesh.nextTagFlag()
        var resultTris: [Int] = []
        for iTri in combinedTris {
            if mesh.facesTagFlags[iTri] == tagFlag { continue }
            mesh.facesTagFlags[iTri] = tagFlag
            resultTris.append(iTri)
        }

        let nbTrianglesOld = mesh.getNbTriangles()
        while !newTriangles.isEmpty {
            mesh.reAllocateArrays(newTriangles.count)
            newTriangles = subFillTriangles(newTriangles, &state)
        }

        let nbNewTris2 = mesh.getNbTriangles() - nbTrianglesOld
        for i in 0..<nbNewTris2 { resultTris.append(nbTrianglesOld + i) }

        let nbVNew = mesh.getNbVertices() - nbVertsInit
        var vNew = (0..<nbVNew).map { nbVertsInit + $0 }
        vNew = mesh.expandsVertices(vNew, 1)
        let expV = Array(vNew.dropFirst(nbVNew))
        smoothTangentVerts(mesh, expV, strength: 1.0)

        let cx = state.center.x
        let cy = state.center.y
        let cz = state.center.z
        let sculptMask = mesh.getSculptFlag()
        for ind in vNew {
            let j = ind * 3
            let dx = mesh.vertices[j] - cx
            let dy = mesh.vertices[j + 1] - cy
            let dz = mesh.vertices[j + 2] - cz
            mesh.verticesSculptFlags[ind] = (dx * dx + dy * dy + dz * dz) < state.radius2 ? sculptMask : sculptMask - 1
        }
        return resultTris
    }

    public static func subdivisionPass(
        _ mesh: SculptorMesh,
        _ iTris: [Int],
        center: Vector3,
        radius2: CGFloat,
        detail2: CGFloat,
    ) -> [Int] {
        var state = SubdivisionState(mesh: mesh, center: center, radius2: radius2, edgeMax2: detail2)
        var tris = iTris
        var nbTriangles = 0
        while nbTriangles != mesh.getNbTriangles() {
            nbTriangles = mesh.getNbTriangles()
            tris = subdivide(tris, &state)
        }
        mesh.trimCapacity()
        return tris
    }

    // MARK: - Decimation

    private static func hasAtLeastThreeCommonElements(_ a: [Int], _ b: [Int]) -> Bool {
        var ai = 0
        var bi = 0
        var count = 0
        while ai < a.count && bi < b.count {
            if a[ai] < b[bi] {
                ai += 1
            } else if a[ai] > b[bi] {
                bi += 1
            } else {
                count += 1
                if count == 3 { return true }
                ai += 1
                bi += 1
            }
        }
        return false
    }

    private static func decDeleteTriangle(_ iTri: Int, _ state: inout DecimationState) {
        let mesh = state.mesh
        let oldPos = mesh.facePosInLeaf[iTri]
        let leaf = mesh.faceLeaf[iTri]
        var iTrisLeaf = mesh.leafFaces[leaf]
        let lastTri = iTrisLeaf[iTrisLeaf.count - 1]
        if iTri != lastTri {
            iTrisLeaf[oldPos] = lastTri
            mesh.facePosInLeaf[lastTri] = oldPos
        }
        iTrisLeaf.removeLast()
        mesh.leafFaces[leaf] = iTrisLeaf

        let lastPos = mesh.getNbTriangles() - 1
        if lastPos == iTri {
            mesh.addNbFace(-1)
            return
        }
        let id = lastPos * 4
        let iv1 = mesh.faces[id]
        let iv2 = mesh.faces[id + 1]
        let iv3 = mesh.faces[id + 2]
        SculptorUtils.replaceElement(&mesh.ringFace[iv1], lastPos, iTri)
        SculptorUtils.replaceElement(&mesh.ringFace[iv2], lastPos, iTri)
        SculptorUtils.replaceElement(&mesh.ringFace[iv3], lastPos, iTri)
        let leafLast = mesh.faceLeaf[lastPos]
        let pilLast = mesh.facePosInLeaf[lastPos]
        mesh.leafFaces[leafLast][pilLast] = iTri
        mesh.faceLeaf[iTri] = leafLast
        mesh.facePosInLeaf[iTri] = pilLast
        mesh.facesTagFlags[iTri] = mesh.facesTagFlags[lastPos]
        let j = iTri * 4
        mesh.faces[j] = iv1
        mesh.faces[j + 1] = iv2
        mesh.faces[j + 2] = iv3
        mesh.faces[j + 3] = triIndex
        state.iVertsDecimated.append(contentsOf: [iv1, iv2, iv3])
        mesh.addNbFace(-1)
    }

    private static func decDeleteVertex(_ iVert: Int, _ state: inout DecimationState) {
        let mesh = state.mesh
        let lastPos = mesh.getNbVertices() - 1
        if iVert == lastPos {
            mesh.addNbVertice(-1)
            return
        }
        let iTris = mesh.ringFace[lastPos]
        let ring = mesh.ringVert[lastPos]
        for tri in iTris {
            let id = tri * 4
            if mesh.faces[id] == lastPos {
                mesh.faces[id] = iVert
            } else if mesh.faces[id + 1] == lastPos {
                mesh.faces[id + 1] = iVert
            } else {
                mesh.faces[id + 2] = iVert
            }
        }
        for vertex in ring {
            SculptorUtils.replaceElement(&mesh.ringVert[vertex], lastPos, iVert)
        }
        mesh.ringVert[iVert] = mesh.ringVert[lastPos]
        mesh.ringFace[iVert] = mesh.ringFace[lastPos]
        mesh.verticesTagFlags[iVert] = mesh.verticesTagFlags[lastPos]
        mesh.verticesSculptFlags[iVert] = mesh.verticesSculptFlags[lastPos]
        let idLast = lastPos * 3
        let id = iVert * 3
        mesh.vertices[id] = mesh.vertices[idLast]
        mesh.vertices[id + 1] = mesh.vertices[idLast + 1]
        mesh.vertices[id + 2] = mesh.vertices[idLast + 2]
        mesh.normals[id] = mesh.normals[idLast]
        mesh.normals[id + 1] = mesh.normals[idLast + 1]
        mesh.normals[id + 2] = mesh.normals[idLast + 2]
        mesh.addNbVertice(-1)
    }

    private static func decEdgeCollapse(
        _ iTri1: Int,
        _ iTri2: Int,
        _ iv1: Int,
        _ iv2: Int,
        _ ivOpp1: Int,
        _ ivOpp2: Int,
        _ iTris: inout [Int],
        _ state: inout DecimationState,
    ) {
        let mesh = state.mesh
        let ring1Count = mesh.ringVert[iv1].count
        let ring2Count = mesh.ringVert[iv2].count
        let tris1Count = mesh.ringFace[iv1].count
        let tris2Count = mesh.ringFace[iv2].count
        if ring1Count != tris1Count || ring2Count != tris2Count { return }
        let ringOpp1Count = mesh.ringVert[ivOpp1].count
        let ringOpp2Count = mesh.ringVert[ivOpp2].count
        let trisOpp1Count = mesh.ringFace[ivOpp1].count
        let trisOpp2Count = mesh.ringFace[ivOpp2].count
        if ringOpp1Count != trisOpp1Count || ringOpp2Count != trisOpp2Count { return }
        if ring1Count == 3 && ring2Count == 3 { return }

        mesh.ringVert[iv1].sort()
        mesh.ringVert[iv2].sort()

        if hasAtLeastThreeCommonElements(mesh.ringVert[iv1], mesh.ringVert[iv2]) {
            if mesh.ringVert[ivOpp1].contains(ivOpp2) { return }
            state.iVertsDecimated.append(iv1)
            state.iVertsDecimated.append(iv2)

            SculptorUtils.removeElement(&mesh.ringFace[iv1], iTri2)
            SculptorUtils.removeElement(&mesh.ringFace[iv2], iTri1)
            mesh.ringFace[ivOpp1].append(iTri2)
            mesh.ringFace[ivOpp2].append(iTri1)
            var id = iTri1 * 4
            if mesh.faces[id] == iv2 {
                mesh.faces[id] = ivOpp2
            } else if mesh.faces[id + 1] == iv2 {
                mesh.faces[id + 1] = ivOpp2
            } else {
                mesh.faces[id + 2] = ivOpp2
            }
            id = iTri2 * 4
            if mesh.faces[id] == iv1 {
                mesh.faces[id] = ivOpp1
            } else if mesh.faces[id + 1] == iv1 {
                mesh.faces[id + 1] = ivOpp1
            } else {
                mesh.faces[id + 2] = ivOpp1
            }
            mesh.computeRingVertices(iv1)
            mesh.computeRingVertices(iv2)
            mesh.computeRingVertices(ivOpp1)
            mesh.computeRingVertices(ivOpp2)
            mesh.markTopologyChanged()
            return
        }

        state.iVertsDecimated.append(iv1)
        state.iVertsDecimated.append(iv2)

        let id = iv1 * 3
        let id2 = iv2 * 3
        var nx = mesh.normals[id] + mesh.normals[id2]
        var ny = mesh.normals[id + 1] + mesh.normals[id2 + 1]
        var nz = mesh.normals[id + 2] + mesh.normals[id2 + 2]
        var len = nx * nx + ny * ny + nz * nz
        if len == 0 {
            nx = 1
        } else {
            len = 1 / sqrt(len)
            nx *= len
            ny *= len
            nz *= len
        }
        mesh.normals[id] = nx
        mesh.normals[id + 1] = ny
        mesh.normals[id + 2] = nz

        SculptorUtils.removeElement(&mesh.ringFace[iv1], iTri1)
        SculptorUtils.removeElement(&mesh.ringFace[iv1], iTri2)
        SculptorUtils.removeElement(&mesh.ringFace[iv2], iTri1)
        SculptorUtils.removeElement(&mesh.ringFace[iv2], iTri2)
        SculptorUtils.removeElement(&mesh.ringFace[ivOpp1], iTri1)
        SculptorUtils.removeElement(&mesh.ringFace[ivOpp2], iTri2)

        let tris2 = mesh.ringFace[iv2]
        for tri2 in tris2 {
            mesh.ringFace[iv1].append(tri2)
            let idx = tri2 * 4
            if mesh.faces[idx] == iv2 {
                mesh.faces[idx] = iv1
            } else if mesh.faces[idx + 1] == iv2 {
                mesh.faces[idx + 1] = iv1
            } else {
                mesh.faces[idx + 2] = iv1
            }
        }

        let ring2 = mesh.ringVert[iv2]
        mesh.ringVert[iv1].append(contentsOf: ring2)
        mesh.computeRingVertices(iv1)

        let ring1 = mesh.ringVert[iv1]
        let nbRing1 = ring1.count
        var meanX: CGFloat = 0
        var meanY: CGFloat = 0
        var meanZ: CGFloat = 0
        for i in 0..<nbRing1 {
            let ivRing = ring1[i]
            mesh.computeRingVertices(ivRing)
            let ivr3 = ivRing * 3
            meanX += mesh.vertices[ivr3]
            meanY += mesh.vertices[ivr3 + 1]
            meanZ += mesh.vertices[ivr3 + 2]
        }
        if nbRing1 > 0 {
            meanX /= CGFloat(nbRing1)
            meanY /= CGFloat(nbRing1)
            meanZ /= CGFloat(nbRing1)
        }
        let dotN =
            nx * (meanX - mesh.vertices[id]) + ny * (meanY - mesh.vertices[id + 1]) + nz
            * (meanZ - mesh.vertices[id + 2])
        mesh.vertices[id] = meanX - nx * dotN
        mesh.vertices[id + 1] = meanY - ny * dotN
        mesh.vertices[id + 2] = meanZ - nz * dotN

        mesh.verticesTagFlags[iv2] = -1
        mesh.facesTagFlags[iTri1] = -1
        mesh.facesTagFlags[iTri2] = -1
        state.iVertsToDelete.append(iv2)
        state.iTrisToDelete.append(iTri1)
        state.iTrisToDelete.append(iTri2)

        let tris1 = mesh.ringFace[iv1]
        for tri in tris1 { iTris.append(tri) }
    }

    private static func decDecimateTriangles(
        _ iTri1: Int,
        _ iTri2: Int,
        _ iTris: inout [Int],
        _ state: inout DecimationState,
    ) {
        if iTri2 == -1 { return }
        let mesh = state.mesh
        let id1 = iTri1 * 4
        let id2 = iTri2 * 4
        let iv11 = mesh.faces[id1]
        let iv21 = mesh.faces[id1 + 1]
        let iv31 = mesh.faces[id1 + 2]
        let iv12 = mesh.faces[id2]
        let iv22 = mesh.faces[id2 + 1]
        let iv32 = mesh.faces[id2 + 2]

        if iv11 == iv12 {
            if iv21 == iv32 {
                decEdgeCollapse(iTri1, iTri2, iv11, iv21, iv31, iv22, &iTris, &state)
            } else {
                decEdgeCollapse(iTri1, iTri2, iv11, iv31, iv21, iv32, &iTris, &state)
            }
        } else if iv11 == iv22 {
            if iv21 == iv12 {
                decEdgeCollapse(iTri1, iTri2, iv11, iv21, iv31, iv32, &iTris, &state)
            } else {
                decEdgeCollapse(iTri1, iTri2, iv11, iv31, iv21, iv12, &iTris, &state)
            }
        } else if iv11 == iv32 {
            if iv21 == iv22 {
                decEdgeCollapse(iTri1, iTri2, iv11, iv21, iv31, iv12, &iTris, &state)
            } else {
                decEdgeCollapse(iTri1, iTri2, iv11, iv31, iv21, iv22, &iTris, &state)
            }
        } else if iv21 == iv12 {
            decEdgeCollapse(iTri1, iTri2, iv31, iv21, iv11, iv22, &iTris, &state)
        } else if iv21 == iv22 {
            decEdgeCollapse(iTri1, iTri2, iv31, iv21, iv11, iv32, &iTris, &state)
        } else {
            decEdgeCollapse(iTri1, iTri2, iv31, iv21, iv11, iv12, &iTris, &state)
        }
    }

    private static func decFindOppositeTriangle(_ iTri: Int, _ iv1: Int, _ iv2: Int, _ mesh: SculptorMesh) -> Int {
        let iTris1 = mesh.ringFace[iv1]
        let iTris2 = mesh.ringFace[iv2]
        var count = 0
        var opposite = -1
        for candidate in iTris1 {
            for other in iTris2 {
                if candidate != other { continue }
                count += 1
                if candidate != iTri { opposite = candidate }
                break
            }
        }
        return count == 2 ? opposite : -1
    }

    private static func decimate(
        _ mesh: SculptorMesh,
        _ iTris: [Int],
        center: Vector3,
        radius2: CGFloat,
        detail2: CGFloat,
        _ state: inout DecimationState,
    ) -> [Int] {
        let radius = sqrt(radius2)
        let cenx = center.x
        let ceny = center.y
        let cenz = center.z
        var dynArr = iTris

        var index = 0
        while index < dynArr.count {
            let iTri = dynArr[index]
            if mesh.facesTagFlags[iTri] < 0 {
                index += 1
                continue
            }
            let id = iTri * 4
            let iv1 = mesh.faces[id]
            let iv2 = mesh.faces[id + 1]
            let iv3 = mesh.faces[id + 2]
            let ind1 = iv1 * 3
            let ind2 = iv2 * 3
            let ind3 = iv3 * 3
            let v1x = mesh.vertices[ind1]
            let v1y = mesh.vertices[ind1 + 1]
            let v1z = mesh.vertices[ind1 + 2]
            let v2x = mesh.vertices[ind2]
            let v2y = mesh.vertices[ind2 + 1]
            let v2z = mesh.vertices[ind2 + 2]
            let v3x = mesh.vertices[ind3]
            let v3y = mesh.vertices[ind3 + 1]
            let v3z = mesh.vertices[ind3 + 2]

            var dx = (v1x + v2x + v3x) / 3.0 - cenx
            var dy = (v1y + v2y + v3y) / 3.0 - ceny
            var dz = (v1z + v2z + v3z) / 3.0 - cenz
            var fallOff = dx * dx + dy * dy + dz * dz

            if fallOff < radius2 {
                fallOff = 1.0
            } else if fallOff < radius2 * 2.0 {
                fallOff = (sqrt(fallOff) - radius) / (radius * CGFloat(2).squareRoot() - radius)
                let f2 = fallOff * fallOff
                fallOff = 3.0 * f2 * f2 - 4.0 * f2 * fallOff + 1.0
            } else {
                index += 1
                continue
            }

            dx = v2x - v1x
            dy = v2y - v1y
            dz = v2z - v1z
            let len1 = dx * dx + dy * dy + dz * dz
            dx = v2x - v3x
            dy = v2y - v3y
            dz = v2z - v3z
            let len2 = dx * dx + dy * dy + dz * dz
            dx = v1x - v3x
            dy = v1y - v3y
            dz = v1z - v3z
            let len3 = dx * dx + dy * dy + dz * dz

            if len1 < len2 && len1 < len3 {
                if len1 < detail2 * fallOff {
                    let opposite = decFindOppositeTriangle(iTri, iv1, iv2, mesh)
                    decDecimateTriangles(iTri, opposite, &dynArr, &state)
                }
            } else if len2 < len3 {
                if len2 < detail2 * fallOff {
                    let opposite = decFindOppositeTriangle(iTri, iv2, iv3, mesh)
                    decDecimateTriangles(iTri, opposite, &dynArr, &state)
                }
            } else {
                if len3 < detail2 * fallOff {
                    let opposite = decFindOppositeTriangle(iTri, iv1, iv3, mesh)
                    decDecimateTriangles(iTri, opposite, &dynArr, &state)
                }
            }
            index += 1
        }

        SculptorUtils.tidy(&state.iTrisToDelete)
        for i in state.iTrisToDelete.reversed() {
            decDeleteTriangle(i, &state)
        }
        SculptorUtils.tidy(&state.iVertsToDelete)
        for i in state.iVertsToDelete.reversed() {
            decDeleteVertex(i, &state)
        }

        let iVertsDecimated = state.iVertsDecimated
        let nbVertices = mesh.getNbVertices()
        var tagFlag = mesh.nextTagFlag()
        var validVertices: [Int] = []
        for iVert in iVertsDecimated {
            if iVert >= nbVertices || mesh.verticesTagFlags[iVert] == tagFlag { continue }
            mesh.verticesTagFlags[iVert] = tagFlag
            validVertices.append(iVert)
        }

        let newTris = mesh.getFacesFromVertices(validVertices)
        let nbTris = dynArr.count
        let nbCombined = nbTris + newTris.count

        tagFlag = mesh.nextTagFlag()
        let nbTriangles = mesh.getNbTriangles()
        var validTris: [Int] = []
        if nbCombined > 0 {
            for i in 0..<nbCombined {
                let t = i < nbTris ? dynArr[i] : newTris[i - nbTris]
                if t >= nbTriangles || mesh.facesTagFlags[t] == tagFlag { continue }
                mesh.facesTagFlags[t] = tagFlag
                validTris.append(t)
            }
        }
        return validTris
    }

    public static func decimationPass(
        _ mesh: SculptorMesh,
        _ iTris: [Int],
        center: Vector3,
        radius2: CGFloat,
        detail2: CGFloat,
    ) -> [Int] {
        var state = DecimationState(mesh: mesh)
        let result = decimate(mesh, iTris, center: center, radius2: radius2, detail2: detail2, &state)
        mesh.trimCapacity()
        return result
    }

    // MARK: - Tool helpers

    private static func laplacianSmooth(
        _ mesh: SculptorMesh,
        _ iVerts: [Int],
        _ smoothVerts: inout [CGFloat],
        _ vField: [CGFloat]? = nil,
    ) {
        let vAr = vField ?? mesh.vertices
        let onEdge = mesh.verticesOnEdge
        for (index, id) in iVerts.enumerated() {
            let i3 = index * 3
            guard id >= 0 && id < mesh.ringVert.count else { continue }
            let ring = mesh.ringVert[id]
            let vcount = ring.count
            if vcount <= 2 {
                let idv = id * 3
                if idv + 2 < vAr.count {
                    smoothVerts[i3] = vAr[idv]
                    smoothVerts[i3 + 1] = vAr[idv + 1]
                    smoothVerts[i3 + 2] = vAr[idv + 2]
                }
                continue
            }
            var avx: CGFloat = 0
            var avy: CGFloat = 0
            var avz: CGFloat = 0
            if id < onEdge.count && onEdge[id] == 1 {
                var nbVertEdge = 0
                for idv in ring where idv < onEdge.count && onEdge[idv] == 1 {
                    let idv3 = idv * 3
                    if idv3 + 2 < vAr.count {
                        avx += vAr[idv3]
                        avy += vAr[idv3 + 1]
                        avz += vAr[idv3 + 2]
                        nbVertEdge += 1
                    }
                }
                if nbVertEdge >= 2 {
                    smoothVerts[i3] = avx / CGFloat(nbVertEdge)
                    smoothVerts[i3 + 1] = avy / CGFloat(nbVertEdge)
                    smoothVerts[i3 + 2] = avz / CGFloat(nbVertEdge)
                    continue
                }
                avx = 0
                avy = 0
                avz = 0
            }
            for idv in ring {
                let idv3 = idv * 3
                guard idv3 + 2 < vAr.count else { continue }
                avx += vAr[idv3]
                avy += vAr[idv3 + 1]
                avz += vAr[idv3 + 2]
            }
            smoothVerts[i3] = avx / CGFloat(vcount)
            smoothVerts[i3 + 1] = avy / CGFloat(vcount)
            smoothVerts[i3 + 2] = avz / CGFloat(vcount)
        }
    }

    private static func smoothTangentVerts(_ mesh: SculptorMesh, _ iVerts: [Int], strength: CGFloat) {
        let intensity = min(strength, 1.0)
        let nbVerts = iVerts.count
        var smoothVerts = [CGFloat](repeating: 0, count: nbVerts * 3)
        laplacianSmooth(mesh, iVerts, &smoothVerts)
        for (index, id) in iVerts.enumerated() {
            let ind = id * 3
            guard ind + 2 < mesh.vertices.count, ind + 2 < mesh.normals.count else { continue }
            let vx = mesh.vertices[ind]
            let vy = mesh.vertices[ind + 1]
            let vz = mesh.vertices[ind + 2]
            var nx = mesh.normals[ind]
            var ny = mesh.normals[ind + 1]
            var nz = mesh.normals[ind + 2]
            var len = nx * nx + ny * ny + nz * nz
            if len == 0 { continue }
            len = 1 / sqrt(len)
            nx *= len
            ny *= len
            nz *= len
            let i3 = index * 3
            let smx = smoothVerts[i3]
            let smy = smoothVerts[i3 + 1]
            let smz = smoothVerts[i3 + 2]
            let d = nx * (smx - vx) + ny * (smy - vy) + nz * (smz - vz)
            mesh.vertices[ind] = vx + (smx - nx * d - vx) * intensity
            mesh.vertices[ind + 1] = vy + (smy - ny * d - vy) * intensity
            mesh.vertices[ind + 2] = vz + (smz - nz * d - vz) * intensity
        }
    }

    // MARK: - Public tools

    public static func getFrontVertices(_ mesh: SculptorMesh, _ iVertsInRadius: [Int], _ eyeDir: Vector3) -> [Int] {
        var result: [Int] = []
        let normals = mesh.normals
        for id in iVertsInRadius {
            let j = id * 3
            if j + 2 < normals.count {
                if normals[j] * eyeDir.x + normals[j + 1] * eyeDir.y + normals[j + 2] * eyeDir.z <= 0 {
                    result.append(id)
                }
            }
        }
        return result
    }

    public static func areaNormal(_ mesh: SculptorMesh, _ iVerts: [Int]) -> Vector3? {
        var x: CGFloat = 0
        var y: CGFloat = 0
        var z: CGFloat = 0
        let normals = mesh.normals
        for id in iVerts {
            let j = id * 3
            guard j + 2 < normals.count else { continue }
            x += normals[j]
            y += normals[j + 1]
            z += normals[j + 2]
        }
        let length = sqrt(x * x + y * y + z * z)
        guard length > 0 else { return nil }
        return Vector3(x / length, y / length, z / length)
    }

    public static func areaCenter(_ mesh: SculptorMesh, _ iVerts: [Int]) -> Vector3 {
        guard !iVerts.isEmpty else { return Vector3() }
        var x: CGFloat = 0
        var y: CGFloat = 0
        var z: CGFloat = 0
        let vertices = mesh.vertices
        for id in iVerts {
            let j = id * 3
            guard j + 2 < vertices.count else { continue }
            x += vertices[j]
            y += vertices[j + 1]
            z += vertices[j + 2]
        }
        let count = CGFloat(iVerts.count)
        return Vector3(x / count, y / count, z / count)
    }

    public static func toolBrush(
        _ mesh: SculptorMesh,
        _ iVerts: [Int],
        aNormal: Vector3?,
        center: Vector3,
        radiusSq: CGFloat,
        strength: CGFloat,
        negative: Bool,
    ) {
        guard let normal = aNormal else { return }
        let radius = sqrt(radiusSq)
        let deform = (negative ? -1 : 1) * strength * radius * 0.1
        for id in iVerts {
            let j = id * 3
            guard j + 2 < mesh.vertices.count else { continue }
            let dx = mesh.vertices[j] - center.x
            let dy = mesh.vertices[j + 1] - center.y
            let dz = mesh.vertices[j + 2] - center.z
            let dist = sqrt(dx * dx + dy * dy + dz * dz) / radius
            if dist >= 1 { continue }
            let f = falloff(dist) * deform
            mesh.vertices[j] += normal.x * f
            mesh.vertices[j + 1] += normal.y * f
            mesh.vertices[j + 2] += normal.z * f
        }
    }

    public static func toolFlatten(
        _ mesh: SculptorMesh,
        _ iVerts: [Int],
        aNormal: Vector3?,
        aCenter2: Vector3,
        center: Vector3,
        radiusSq: CGFloat,
        strength: CGFloat,
        negative: Bool,
    ) {
        guard let normal = aNormal else { return }
        let radius = sqrt(radiusSq)
        let comp: CGFloat = negative ? -1 : 1
        for id in iVerts {
            let j = id * 3
            guard j + 2 < mesh.vertices.count else { continue }
            let vx = mesh.vertices[j]
            let vy = mesh.vertices[j + 1]
            let vz = mesh.vertices[j + 2]
            let distToPlane = (vx - aCenter2.x) * normal.x + (vy - aCenter2.y) * normal.y + (vz - aCenter2.z) * normal.z
            if distToPlane * comp > 0 { continue }
            let dx = vx - center.x
            let dy = vy - center.y
            let dz = vz - center.z
            let dist = sqrt(dx * dx + dy * dy + dz * dz) / radius
            if dist >= 1 { continue }
            let f = falloff(dist) * distToPlane * strength
            mesh.vertices[j] -= normal.x * f
            mesh.vertices[j + 1] -= normal.y * f
            mesh.vertices[j + 2] -= normal.z * f
        }
    }

    public static func toolInflate(
        _ mesh: SculptorMesh,
        _ iVerts: [Int],
        center: Vector3,
        radiusSq: CGFloat,
        strength: CGFloat,
        negative: Bool,
    ) {
        let radius = sqrt(radiusSq)
        let deform = (negative ? -1 : 1) * strength * radius * 0.1
        let normals = mesh.normals
        for id in iVerts {
            let j = id * 3
            guard j + 2 < mesh.vertices.count, j + 2 < normals.count else { continue }
            let dx = mesh.vertices[j] - center.x
            let dy = mesh.vertices[j + 1] - center.y
            let dz = mesh.vertices[j + 2] - center.z
            let dist = sqrt(dx * dx + dy * dy + dz * dz) / radius
            if dist >= 1 { continue }
            var f = falloff(dist) * deform
            let nx = normals[j]
            let ny = normals[j + 1]
            let nz = normals[j + 2]
            let nLen = sqrt(nx * nx + ny * ny + nz * nz)
            if nLen > 0 { f /= nLen }
            mesh.vertices[j] += nx * f
            mesh.vertices[j + 1] += ny * f
            mesh.vertices[j + 2] += nz * f
        }
    }

    public static func toolSmooth(_ mesh: SculptorMesh, _ iVerts: [Int], strength: CGFloat) {
        let intensity = min(strength, 1)
        let intComp = 1 - intensity
        let nbVerts = iVerts.count
        var smoothVerts = [CGFloat](repeating: 0, count: nbVerts * 3)
        laplacianSmooth(mesh, iVerts, &smoothVerts)
        for (index, id) in iVerts.enumerated() {
            let j = id * 3
            guard j + 2 < mesh.vertices.count else { continue }
            let vx = mesh.vertices[j]
            let vy = mesh.vertices[j + 1]
            let vz = mesh.vertices[j + 2]
            let i3 = index * 3
            mesh.vertices[j] = vx * intComp + smoothVerts[i3] * intensity
            mesh.vertices[j + 1] = vy * intComp + smoothVerts[i3 + 1] * intensity
            mesh.vertices[j + 2] = vz * intComp + smoothVerts[i3 + 2] * intensity
        }
    }

    public static func toolPinch(
        _ mesh: SculptorMesh,
        _ iVerts: [Int],
        center: Vector3,
        radiusSq: CGFloat,
        strength: CGFloat,
        negative: Bool,
    ) {
        let radius = sqrt(radiusSq)
        let deform = (negative ? -1 : 1) * strength * 0.05
        for id in iVerts {
            let j = id * 3
            guard j + 2 < mesh.vertices.count else { continue }
            let vx = mesh.vertices[j]
            let vy = mesh.vertices[j + 1]
            let vz = mesh.vertices[j + 2]
            let dx = center.x - vx
            let dy = center.y - vy
            let dz = center.z - vz
            let dist = sqrt(dx * dx + dy * dy + dz * dz) / radius
            let f = falloff(dist) * deform
            mesh.vertices[j] = vx + dx * f
            mesh.vertices[j + 1] = vy + dy * f
            mesh.vertices[j + 2] = vz + dz * f
        }
    }

    public static func toolCrease(
        _ mesh: SculptorMesh,
        _ iVerts: [Int],
        aNormal: Vector3?,
        center: Vector3,
        radiusSq: CGFloat,
        strength: CGFloat,
        negative: Bool,
    ) {
        guard let normal = aNormal else { return }
        let radius = sqrt(radiusSq)
        let deform = strength * 0.07
        let brushFactor = (negative ? -1 : 1) * deform * radius
        for id in iVerts {
            let j = id * 3
            guard j + 2 < mesh.vertices.count else { continue }
            let dx = center.x - mesh.vertices[j]
            let dy = center.y - mesh.vertices[j + 1]
            let dz = center.z - mesh.vertices[j + 2]
            let dist = sqrt(dx * dx + dy * dy + dz * dz) / radius
            if dist >= 1 { continue }
            let vx = mesh.vertices[j]
            let vy = mesh.vertices[j + 1]
            let vz = mesh.vertices[j + 2]
            let f = falloff(dist)
            let brushMod = pow(f, 5) * brushFactor
            let pinchF = f * deform
            mesh.vertices[j] = vx + dx * pinchF + normal.x * brushMod
            mesh.vertices[j + 1] = vy + dy * pinchF + normal.y * brushMod
            mesh.vertices[j + 2] = vz + dz * pinchF + normal.z * brushMod
        }
    }

    public static func toolDrag(
        _ mesh: SculptorMesh,
        _ iVerts: [Int],
        center: Vector3,
        radiusSq: CGFloat,
        dragDir: Vector3,
    ) {
        let radius = sqrt(radiusSq)
        for id in iVerts {
            let j = id * 3
            guard j + 2 < mesh.vertices.count else { continue }
            let vx = mesh.vertices[j]
            let vy = mesh.vertices[j + 1]
            let vz = mesh.vertices[j + 2]
            let dx = vx - center.x
            let dy = vy - center.y
            let dz = vz - center.z
            let dist = sqrt(dx * dx + dy * dy + dz * dz) / radius
            let f = falloff(dist)
            mesh.vertices[j] = vx + dragDir.x * f
            mesh.vertices[j + 1] = vy + dragDir.y * f
            mesh.vertices[j + 2] = vz + dragDir.z * f
        }
    }

    public static func toolScale(
        _ mesh: SculptorMesh,
        _ iVerts: [Int],
        center: Vector3,
        radiusSq: CGFloat,
        deltaScale: CGFloat,
    ) {
        let radius = sqrt(radiusSq)
        let scale = deltaScale * 0.01
        for id in iVerts {
            let j = id * 3
            guard j + 2 < mesh.vertices.count else { continue }
            let vx = mesh.vertices[j]
            let vy = mesh.vertices[j + 1]
            let vz = mesh.vertices[j + 2]
            let dx = vx - center.x
            let dy = vy - center.y
            let dz = vz - center.z
            let dist = sqrt(dx * dx + dy * dy + dz * dz) / radius
            let f = falloff(dist) * scale
            mesh.vertices[j] = vx + dx * f
            mesh.vertices[j + 1] = vy + dy * f
            mesh.vertices[j + 2] = vz + dz * f
        }
    }
}
