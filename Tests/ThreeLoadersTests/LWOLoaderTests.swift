import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("LWOLoader")
struct LWOLoaderTests {
    private func padString(_ s: String) -> [UInt8] {
        var bytes = Array(s.utf8) + [0]
        if bytes.count % 2 != 0 { bytes.append(0) }
        return bytes
    }
    private func u16(_ v: Int) -> [UInt8] { [UInt8((v >> 8) & 255), UInt8(v & 255)] }
    private func u32(_ v: Int) -> [UInt8] {
        [UInt8((v >> 24) & 255), UInt8((v >> 16) & 255), UInt8((v >> 8) & 255), UInt8(v & 255)]
    }
    private func f32(_ v: CGFloat) -> [UInt8] { u32(Int(v.floatBitPattern)) }
    private func chunk(_ tag: String, _ payload: [UInt8]) -> [UInt8] {
        Array(tag.utf8) + u32(payload.count) + payload
    }
    private func form(_ payload: [UInt8]) -> Data {
        var bytes = Array("FORM".utf8) + u32(payload.count + 4) + Array("LWO2".utf8) + payload
        bytes += [UInt8](repeating: 0, count: 8)
        return Data(bytes)
    }

    @Test("Parses layers into meshes, grouped materials, UVs, pivots, and morph targets")
    func load() {
        var payload: [UInt8] = []
        var layerPayload: [UInt8] = u16(0) + u16(0) + f32(1) + f32(2) + f32(3)
        layerPayload += padString("Body")
        payload += chunk("LAYR", layerPayload)
        var points: [UInt8] = []
        for p in [(0.0, 0.0, 0.0), (1.0, 0.0, 0.0), (1.0, 1.0, 0.0), (0.0, 1.0, 0.0)] {
            points += f32(CGFloat(p.0)) + f32(CGFloat(p.1)) + f32(CGFloat(p.2))
        }
        payload += chunk("PNTS", points)
        payload += chunk(
            "POLS",
            Array("FACE".utf8) + u16(3) + u16(0) + u16(1) + u16(2) + u16(4) + u16(0) + u16(1) + u16(2) + u16(3),
        )
        var vmap: [UInt8] = Array("TXUV".utf8) + u16(2) + padString("UV")
        for (i, uv) in [(0, 0.2), (1, 0.4), (2, 0.6), (3, 0.8)].enumerated() {
            vmap += u16(i) + f32(CGFloat(uv.0)) + f32(CGFloat(uv.1))
        }
        payload += chunk("VMAP", vmap)
        var morph: [UInt8] = Array("MORF".utf8) + u16(3) + padString("Smile")
        morph += u16(0) + f32(0.1) + f32(0.2) + f32(0.3)
        payload += chunk("VMAP", morph)
        payload += chunk("TAGS", padString("MatA") + padString("MatB"))
        payload += chunk("PTAG", Array("SURF".utf8) + u16(0) + u16(0) + u16(1) + u16(1))
        var surfA: [UInt8] = padString("MatA") + padString("")
        surfA += chunk("COLR", f32(0.5) + f32(0.5) + f32(0.5) + [0, 0])
        surfA += chunk("DIFF", f32(0.5) + [0, 0])
        surfA += chunk("SPEC", f32(1.0) + [0, 0])
        surfA += chunk("GLOS", f32(0.5) + [0, 0])
        surfA += chunk("SIDE", u16(2))
        surfA += chunk("SMAN", f32(-1))
        payload += chunk("SURF", surfA)
        var surfB: [UInt8] = padString("MatB") + padString("")
        surfB += chunk("COLR", f32(1) + f32(0) + f32(0) + [0, 0])
        payload += chunk("SURF", surfB)

        let loader = LWOLoader()
        let result = loader.parse(form(payload), path: "", modelName: "model")
        #expect(result.materials.count == 2)
        #expect(result.meshes.count == 1)
        let mesh = result.meshes.first as? Mesh
        #expect(mesh != nil)
        #expect(mesh?.name == "Body")
        #expect(mesh?.pivot?.x == -1)
        let geometry = mesh?.geometry
        #expect(geometry?.attributes["position"]?.count == 4)
        #expect(geometry?.attributes["uv"]?.count == 4)
        #expect((geometry?.index as? BufferAttribute)?.count == 9)
        #expect(geometry?.groups.count == 2)
        #expect(geometry?.groups.first?.start == 0)
        #expect(geometry?.groups.first?.count == 3)
        #expect(geometry?.groups.last?.count == 6)
        #expect(geometry?.userData["matNames"] as? [String] == ["MatA", "MatB"])
        #expect(geometry?.morphAttributes["position"]?.count == 1)
        #expect((geometry?.morphAttributes["position"]?.first as? BufferAttribute)?.name == "Smile")
        let morphAttr = geometry?.morphAttributes["position"]?.first as? BufferAttribute
        #expect(abs((morphAttr?.array.toArray().first ?? 0) - 0.1) < 1e-5)
        #expect(geometry?.morphTargetsRelative == false)
        #expect(mesh?.materialArray?.count == 2)
        let matA = mesh?.materialArray?.first as? MeshPhongMaterial
        #expect(matA?.side == FrontSide)
        #expect(matA?.flatShading == true)
        #expect(abs((matA?.color.r ?? 0) - 0.25) < 1e-4)
        #expect(matA?.shininess == 7 + CGFloat(pow(2.0, 8.0)))
        #expect(matA?.opacity == 1)
        let matB = mesh?.materialArray?.last as? MeshPhongMaterial
        #expect(matB?.color.r == 1)
        #expect(matB?.color.g == 0)
    }
}
