import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath

/// Tessellates the Utah teapot Bezier patches into an indexed triangle mesh.
///
/// ```js
/// const geometry = new TeapotGeometry( 50, 18 );
/// ```
///
/// ```swift
/// let geometry = TeapotGeometry(size: 50, segments: 18)
/// ```
@MainActor
public final class TeapotGeometry: BufferGeometry {
    private static let patches: [Int] = [
        0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15,
        3, 16, 17, 18, 7, 19, 20, 21, 11, 22, 23, 24, 15, 25, 26, 27,
        18, 28, 29, 30, 21, 31, 32, 33, 24, 34, 35, 36, 27, 37, 38, 39,
        30, 40, 41, 0, 33, 42, 43, 4, 36, 44, 45, 8, 39, 46, 47, 12,
        12, 13, 14, 15, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59,
        15, 25, 26, 27, 51, 60, 61, 62, 55, 63, 64, 65, 59, 66, 67, 68,
        27, 37, 38, 39, 62, 69, 70, 71, 65, 72, 73, 74, 68, 75, 76, 77,
        39, 46, 47, 12, 71, 78, 79, 48, 74, 80, 81, 52, 77, 82, 83, 56,
        56, 57, 58, 59, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95,
        59, 66, 67, 68, 87, 96, 97, 98, 91, 99, 100, 101, 95, 102, 103, 104,
        68, 75, 76, 77, 98, 105, 106, 107, 101, 108, 109, 110, 104, 111, 112, 113,
        77, 82, 83, 56, 107, 114, 115, 84, 110, 116, 117, 88, 113, 118, 119, 92,
        120, 121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133, 134, 135,
        123, 136, 137, 120, 127, 138, 139, 124, 131, 140, 141, 128, 135, 142, 143, 132,
        132, 133, 134, 135, 144, 145, 146, 147, 148, 149, 150, 151, 68, 152, 153, 154,
        135, 142, 143, 132, 147, 155, 156, 144, 151, 157, 158, 148, 154, 159, 160, 68,
        161, 162, 163, 164, 165, 166, 167, 168, 169, 170, 171, 172, 173, 174, 175, 176,
        164, 177, 178, 161, 168, 179, 180, 165, 172, 181, 182, 169, 176, 183, 184, 173,
        173, 174, 175, 176, 185, 186, 187, 188, 189, 190, 191, 192, 193, 194, 195, 196,
        176, 183, 184, 173, 188, 197, 198, 185, 192, 199, 200, 189, 196, 201, 202, 193,
        203, 203, 203, 203, 204, 205, 206, 207, 208, 208, 208, 208, 209, 210, 211, 212,
        203, 203, 203, 203, 207, 213, 214, 215, 208, 208, 208, 208, 212, 216, 217, 218,
        203, 203, 203, 203, 215, 219, 220, 221, 208, 208, 208, 208, 218, 222, 223, 224,
        203, 203, 203, 203, 221, 225, 226, 204, 208, 208, 208, 208, 224, 227, 228, 209,
        209, 210, 211, 212, 229, 230, 231, 232, 233, 234, 235, 236, 237, 238, 239, 240,
        212, 216, 217, 218, 232, 241, 242, 243, 236, 244, 245, 246, 240, 247, 248, 249,
        218, 222, 223, 224, 243, 250, 251, 252, 246, 253, 254, 255, 249, 256, 257, 258,
        224, 227, 228, 209, 252, 259, 260, 229, 255, 261, 262, 233, 258, 263, 264, 237,
        265, 265, 265, 265, 266, 267, 268, 269, 270, 271, 272, 273, 92, 119, 118, 113,
        265, 265, 265, 265, 269, 274, 275, 276, 273, 277, 278, 279, 113, 112, 111, 104,
        265, 265, 265, 265, 276, 280, 281, 282, 279, 283, 284, 285, 104, 103, 102, 95,
        265, 265, 265, 265, 282, 286, 287, 266, 285, 288, 289, 270, 95, 94, 93, 92,
    ]

    private static let vertices: [CGFloat] = [
        1.4, 0, 2.4, 1.4, -0.784, 2.4, 0.784, -1.4, 2.4, 0, -1.4, 2.4, 1.3375, 0, 2.53125, 1.3375,
        -0.749, 2.53125, 0.749, -1.3375, 2.53125, 0, -1.3375, 2.53125, 1.4375, 0, 2.53125, 1.4375, -0.805, 2.53125,
        0.805, -1.4375,
        2.53125, 0, -1.4375, 2.53125, 1.5, 0, 2.4, 1.5, -0.84, 2.4, 0.84, -1.5, 2.4, 0, -1.5, 2.4,
        -0.784, -1.4, 2.4, -1.4, -0.784, 2.4, -1.4, 0, 2.4, -0.749, -1.3375, 2.53125, -1.3375, -0.749, 2.53125, -1.3375,
        0, 2.53125, -0.805, -1.4375, 2.53125, -1.4375, -0.805, 2.53125, -1.4375, 0, 2.53125, -0.84, -1.5, 2.4, -1.5,
        -0.84,
        2.4, -1.5, 0, 2.4, -1.4, 0.784, 2.4, -0.784, 1.4, 2.4, 0, 1.4, 2.4, -1.3375, 0.749, 2.53125,
        -0.749, 1.3375, 2.53125, 0, 1.3375, 2.53125, -1.4375, 0.805, 2.53125, -0.805, 1.4375, 2.53125, 0, 1.4375,
        2.53125, -1.5,
        0.84, 2.4, -0.84, 1.5, 2.4, 0, 1.5, 2.4, 0.784, 1.4, 2.4, 1.4, 0.784, 2.4, 0.749, 1.3375,
        2.53125, 1.3375, 0.749, 2.53125, 0.805, 1.4375, 2.53125, 1.4375, 0.805, 2.53125, 0.84, 1.5, 2.4, 1.5, 0.84, 2.4,
        1.75, 0, 1.875, 1.75, -0.98, 1.875, 0.98, -1.75, 1.875, 0, -1.75, 1.875, 2, 0, 1.35, 2,
        -1.12, 1.35, 1.12, -2, 1.35, 0, -2, 1.35, 2, 0, 0.9, 2, -1.12, 0.9, 1.12, -2,
        0.9, 0, -2, 0.9, -0.98, -1.75, 1.875, -1.75, -0.98, 1.875, -1.75, 0, 1.875, -1.12, -2, 1.35,
        -2, -1.12, 1.35, -2, 0, 1.35, -1.12, -2, 0.9, -2, -1.12, 0.9, -2, 0, 0.9, -1.75,
        0.98, 1.875, -0.98, 1.75, 1.875, 0, 1.75, 1.875, -2, 1.12, 1.35, -1.12, 2, 1.35, 0, 2,
        1.35, -2, 1.12, 0.9, -1.12, 2, 0.9, 0, 2, 0.9, 0.98, 1.75, 1.875, 1.75, 0.98, 1.875,
        1.12, 2, 1.35, 2, 1.12, 1.35, 1.12, 2, 0.9, 2, 1.12, 0.9, 2, 0, 0.45, 2,
        -1.12, 0.45, 1.12, -2, 0.45, 0, -2, 0.45, 1.5, 0, 0.225, 1.5, -0.84, 0.225, 0.84, -1.5,
        0.225, 0, -1.5, 0.225, 1.5, 0, 0.15, 1.5, -0.84, 0.15, 0.84, -1.5, 0.15, 0, -1.5, 0.15,
        -1.12, -2, 0.45, -2, -1.12, 0.45, -2, 0, 0.45, -0.84, -1.5, 0.225, -1.5, -0.84, 0.225, -1.5,
        0, 0.225, -0.84, -1.5, 0.15, -1.5, -0.84, 0.15, -1.5, 0, 0.15, -2, 1.12, 0.45, -1.12, 2,
        0.45, 0, 2, 0.45, -1.5, 0.84, 0.225, -0.84, 1.5, 0.225, 0, 1.5, 0.225, -1.5, 0.84, 0.15,
        -0.84, 1.5, 0.15, 0, 1.5, 0.15, 1.12, 2, 0.45, 2, 1.12, 0.45, 0.84, 1.5, 0.225, 1.5,
        0.84, 0.225, 0.84, 1.5, 0.15, 1.5, 0.84, 0.15, -1.6, 0, 2.025, -1.6, -0.3, 2.025, -1.5, -0.3,
        2.25, -1.5, 0, 2.25, -2.3, 0, 2.025, -2.3, -0.3, 2.025, -2.5, -0.3, 2.25, -2.5, 0, 2.25,
        -2.7, 0, 2.025, -2.7, -0.3, 2.025, -3, -0.3, 2.25, -3, 0, 2.25, -2.7, 0, 1.8, -2.7,
        -0.3, 1.8, -3, -0.3, 1.8, -3, 0, 1.8, -1.5, 0.3, 2.25, -1.6, 0.3, 2.025, -2.5, 0.3,
        2.25, -2.3, 0.3, 2.025, -3, 0.3, 2.25, -2.7, 0.3, 2.025, -3, 0.3, 1.8, -2.7, 0.3, 1.8,
        -2.7, 0, 1.575, -2.7, -0.3, 1.575, -3, -0.3, 1.35, -3, 0, 1.35, -2.5, 0, 1.125, -2.5,
        -0.3, 1.125, -2.65, -0.3, 0.9375, -2.65, 0, 0.9375, -2, -0.3, 0.9, -1.9, -0.3, 0.6, -1.9, 0,
        0.6, -3, 0.3, 1.35, -2.7, 0.3, 1.575, -2.65, 0.3, 0.9375, -2.5, 0.3, 1.125, -1.9, 0.3, 0.6,
        -2, 0.3, 0.9, 1.7, 0, 1.425, 1.7, -0.66, 1.425, 1.7, -0.66, 0.6, 1.7, 0, 0.6, 2.6,
        0, 1.425, 2.6, -0.66, 1.425, 3.1, -0.66, 0.825, 3.1, 0, 0.825, 2.3, 0, 2.1, 2.3, -0.25,
        2.1, 2.4, -0.25, 2.025, 2.4, 0, 2.025, 2.7, 0, 2.4, 2.7, -0.25, 2.4, 3.3, -0.25, 2.4,
        3.3, 0, 2.4, 1.7, 0.66, 0.6, 1.7, 0.66, 1.425, 3.1, 0.66, 0.825, 2.6, 0.66, 1.425, 2.4,
        0.25, 2.025, 2.3, 0.25, 2.1, 3.3, 0.25, 2.4, 2.7, 0.25, 2.4, 2.8, 0, 2.475, 2.8, -0.25,
        2.475, 3.525, -0.25, 2.49375, 3.525, 0, 2.49375, 2.9, 0, 2.475, 2.9, -0.15, 2.475, 3.45, -0.15, 2.5125,
        3.45, 0, 2.5125, 2.8, 0, 2.4, 2.8, -0.15, 2.4, 3.2, -0.15, 2.4, 3.2, 0, 2.4, 3.525,
        0.25, 2.49375, 2.8, 0.25, 2.475, 3.45, 0.15, 2.5125, 2.9, 0.15, 2.475, 3.2, 0.15, 2.4, 2.8, 0.15,
        2.4, 0, 0, 3.15, 0.8, 0, 3.15, 0.8, -0.45, 3.15, 0.45, -0.8, 3.15, 0, -0.8, 3.15,
        0, 0, 2.85, 0.2, 0, 2.7, 0.2, -0.112, 2.7, 0.112, -0.2, 2.7, 0, -0.2, 2.7, -0.45,
        -0.8, 3.15, -0.8, -0.45, 3.15, -0.8, 0, 3.15, -0.112, -0.2, 2.7, -0.2, -0.112, 2.7, -0.2, 0,
        2.7, -0.8, 0.45, 3.15, -0.45, 0.8, 3.15, 0, 0.8, 3.15, -0.2, 0.112, 2.7, -0.112, 0.2, 2.7,
        0, 0.2, 2.7, 0.45, 0.8, 3.15, 0.8, 0.45, 3.15, 0.112, 0.2, 2.7, 0.2, 0.112, 2.7, 0.4,
        0, 2.55, 0.4, -0.224, 2.55, 0.224, -0.4, 2.55, 0, -0.4, 2.55, 1.3, 0, 2.55, 1.3, -0.728,
        2.55, 0.728, -1.3, 2.55, 0, -1.3, 2.55, 1.3, 0, 2.4, 1.3, -0.728, 2.4, 0.728, -1.3, 2.4,
        0, -1.3, 2.4, -0.224, -0.4, 2.55, -0.4, -0.224, 2.55, -0.4, 0, 2.55, -0.728, -1.3, 2.55, -1.3,
        -0.728, 2.55, -1.3, 0, 2.55, -0.728, -1.3, 2.4, -1.3, -0.728, 2.4, -1.3, 0, 2.4, -0.4, 0.224,
        2.55, -0.224, 0.4, 2.55, 0, 0.4, 2.55, -1.3, 0.728, 2.55, -0.728, 1.3, 2.55, 0, 1.3, 2.55,
        -1.3, 0.728, 2.4, -0.728, 1.3, 2.4, 0, 1.3, 2.4, 0.224, 0.4, 2.55, 0.4, 0.224, 2.55, 0.728,
        1.3, 2.55, 1.3, 0.728, 2.55, 0.728, 1.3, 2.4, 1.3, 0.728, 2.4, 0, 0, 0, 1.425, 0,
        0, 1.425, 0.798, 0, 0.798, 1.425, 0, 0, 1.425, 0, 1.5, 0, 0.075, 1.5, 0.84, 0.075,
        0.84, 1.5, 0.075, 0, 1.5, 0.075, -0.798, 1.425, 0, -1.425, 0.798, 0, -1.425, 0, 0, -0.84,
        1.5, 0.075, -1.5, 0.84, 0.075, -1.5, 0, 0.075, -1.425, -0.798, 0, -0.798, -1.425, 0, 0, -1.425,
        0, -1.5, -0.84, 0.075, -0.84, -1.5, 0.075, 0, -1.5, 0.075, 0.798, -1.425, 0, 1.425, -0.798, 0,
        0.84, -1.5, 0.075, 1.5, -0.84, 0.075,
    ]

    /// Creates a teapot geometry.
    ///
    /// - Parameters:
    ///   - size: Relative scale of the teapot. Defaults to `50`.
    ///   - segments: Subdivision count per patch edge. Minimum value is `2`. Defaults to `10`.
    ///   - bottom: Whether to generate the bottom surface. Defaults to `true`.
    ///   - lid: Whether to generate the lid. Defaults to `true`.
    ///   - body: Whether to generate the body. Defaults to `true`.
    ///   - fitLid: Whether to expand the lid horizontally. Defaults to `true`.
    ///   - blinn: Whether to use the Blinn vertical scale. Defaults to `true`.
    public init(
        size: CGFloat = 50,
        segments: Int = 10,
        bottom: Bool = true,
        lid: Bool = true,
        body: Bool = true,
        fitLid: Bool = true,
        blinn: Bool = true,
    ) {
        super.init()
        let segments = max(2, segments)
        let blinnScale: CGFloat = 1.3
        let maxHeight = 3.15 * (blinn ? 1 : blinnScale)
        let maxHeight2 = maxHeight / 2
        let trueSize = size / maxHeight2
        var numTriangles = bottom ? (8 * segments - 4) * segments : 0
        numTriangles += lid ? (16 * segments - 4) * segments : 0
        numTriangles += body ? 40 * segments * segments : 0
        var numVertices = bottom ? 4 : 0
        numVertices += lid ? 8 : 0
        numVertices += body ? 20 : 0
        numVertices *= (segments + 1) * (segments + 1)
        var indices = [Int](repeating: 0, count: numTriangles * 3)
        var verticesOut = [CGFloat](repeating: 0, count: numVertices * 3)
        var normals = [CGFloat](repeating: 0, count: numVertices * 3)
        var uvs = [CGFloat](repeating: 0, count: numVertices * 2)

        var ms = Matrix4()
        ms.set(
            -1,
            3,
            -3,
            1,
            3,
            -6,
            3,
            0,
            -3,
            3,
            0,
            0,
            1,
            0,
            0,
            0,
        )
        var mst = ms.clone()
        mst.transpose()
        var mgm = [Matrix4(), Matrix4(), Matrix4()]
        var g = [CGFloat](repeating: 0, count: 16)
        var sp = [CGFloat](repeating: 0, count: 4)
        var tp = [CGFloat](repeating: 0, count: 4)
        var dsp = [CGFloat](repeating: 0, count: 4)
        var dtp = [CGFloat](repeating: 0, count: 4)
        var vert = [CGFloat](repeating: 0, count: 3)
        var sdir = [CGFloat](repeating: 0, count: 3)
        var tdir = [CGFloat](repeating: 0, count: 3)
        let minPatches = body ? 0 : 20
        let maxPatches = bottom ? 32 : 28
        let vertPerRow = segments + 1
        var surfCount = 0
        var vertCount = 0
        var normCount = 0
        var uvCount = 0
        var indexCount = 0

        func notDegenerate(_ v1: Int, _ v2: Int, _ v3: Int) -> Bool {
            func same(_ i: Int, _ j: Int) -> Bool {
                for component in 0..<3 {
                    let a = verticesOut[i * 3 + component]
                    let b = verticesOut[j * 3 + component]
                    let scale = Swift.max(1, abs(a), abs(b))
                    if abs(a - b) > scale * 1e-5 { return false }
                }
                return true
            }
            return !(same(v1, v2) || same(v1, v3) || same(v2, v3))
        }

        for surf in minPatches..<maxPatches where lid || (surf < 20 || surf >= 28) {
            for component in 0..<3 {
                for r in 0..<4 {
                    for c in 0..<4 {
                        let vertexIndex = Self.patches[surf * 16 + r * 4 + c]
                        var value = Self.vertices[vertexIndex * 3 + component]
                        if fitLid && surf >= 20 && surf < 28 && component != 2 {
                            value *= 1.077
                        }
                        if !blinn && component == 2 {
                            value *= blinnScale
                        }
                        g[c * 4 + r] = value
                    }
                }
                var gmx = Matrix4()
                gmx.set(
                    g[0],
                    g[1],
                    g[2],
                    g[3],
                    g[4],
                    g[5],
                    g[6],
                    g[7],
                    g[8],
                    g[9],
                    g[10],
                    g[11],
                    g[12],
                    g[13],
                    g[14],
                    g[15],
                )
                var tmtx = Matrix4()
                tmtx.multiplyMatrices(gmx, ms)
                mgm[component].multiplyMatrices(mst, tmtx)
            }
            for sstep in 0...segments {
                let s = CGFloat(sstep) / CGFloat(segments)
                for tstep in 0...segments {
                    let t = CGFloat(tstep) / CGFloat(segments)
                    var sval: CGFloat = 1
                    var tval: CGFloat = 1
                    var dsval: CGFloat = 0
                    var dtval: CGFloat = 0
                    sp = [1, 1, 1, 1]
                    tp = [1, 1, 1, 1]
                    dsp = [0, 0, 0, 0]
                    dtp = [0, 0, 0, 0]
                    for p in stride(from: 3, through: 0, by: -1) {
                        sp[p] = sval
                        tp[p] = tval
                        sval *= s
                        tval *= t
                        if p == 3 {
                            dsp[p] = 0
                            dtp[p] = 0
                            dsval = 1
                            dtval = 1
                        } else {
                            dsp[p] = dsval * CGFloat(3 - p)
                            dtp[p] = dtval * CGFloat(3 - p)
                            dsval *= s
                            dtval *= t
                        }
                    }
                    let vsp = Vector4(sp[0], sp[1], sp[2], sp[3])
                    let vtp = Vector4(tp[0], tp[1], tp[2], tp[3])
                    let vdsp = Vector4(dsp[0], dsp[1], dsp[2], dsp[3])
                    let vdtp = Vector4(dtp[0], dtp[1], dtp[2], dtp[3])
                    for component in 0..<3 {
                        var tcoord = vsp
                        tcoord.applyMatrix4(mgm[component])
                        vert[component] = tcoord.dot(vtp)
                        tcoord = vdsp
                        tcoord.applyMatrix4(mgm[component])
                        sdir[component] = tcoord.dot(vtp)
                        tcoord = vsp
                        tcoord.applyMatrix4(mgm[component])
                        tdir[component] = tcoord.dot(vdtp)
                    }
                    let vsdir = Vector3(sdir[0], sdir[1], sdir[2])
                    let vtdir = Vector3(tdir[0], tdir[1], tdir[2])
                    var norm = Vector3()
                    norm.crossVectors(vtdir, vsdir)
                    norm.normalize()
                    let normOutX: CGFloat
                    let normOutY: CGFloat
                    let normOutZ: CGFloat
                    if vert[0] == 0 && vert[1] == 0 {
                        normOutX = 0
                        normOutY = vert[2] > maxHeight2 ? 1 : -1
                        normOutZ = 0
                    } else {
                        normOutX = norm.x
                        normOutY = norm.z
                        normOutZ = -norm.y
                    }
                    verticesOut[vertCount] = trueSize * vert[0]
                    verticesOut[vertCount + 1] = trueSize * (vert[2] - maxHeight2)
                    verticesOut[vertCount + 2] = -trueSize * vert[1]
                    normals[normCount] = normOutX
                    normals[normCount + 1] = normOutY
                    normals[normCount + 2] = normOutZ
                    uvs[uvCount] = 1 - t
                    uvs[uvCount + 1] = 1 - s
                    vertCount += 3
                    normCount += 3
                    uvCount += 2
                }
            }
            for sstep in 0..<segments {
                for tstep in 0..<segments {
                    let v1 = surfCount * vertPerRow * vertPerRow + sstep * vertPerRow + tstep
                    let v2 = v1 + 1
                    let v3 = v2 + vertPerRow
                    let v4 = v1 + vertPerRow
                    if notDegenerate(v1, v2, v3) {
                        indices[indexCount] = v1
                        indices[indexCount + 1] = v2
                        indices[indexCount + 2] = v3
                        indexCount += 3
                    }
                    if notDegenerate(v1, v3, v4) {
                        indices[indexCount] = v1
                        indices[indexCount + 1] = v3
                        indices[indexCount + 2] = v4
                        indexCount += 3
                    }
                }
            }
            surfCount += 1
        }
        indices.removeLast(indices.count - indexCount)
        verticesOut.removeLast(verticesOut.count - vertCount)
        normals.removeLast(normals.count - normCount)
        uvs.removeLast(uvs.count - uvCount)
        setIndex(indices)
        setAttribute("position", BufferAttribute(TypedArray(verticesOut, kind: .float32), 3))
        setAttribute("normal", BufferAttribute(TypedArray(normals, kind: .float32), 3))
        setAttribute("uv", BufferAttribute(TypedArray(uvs, kind: .float32), 2))
        computeBoundingSphere()
    }
}
