import CoreGraphics
import Foundation
import Testing
import ThreeLoaders

@MainActor
@Suite("LWOParsers")
struct LWOParsersTests {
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
    private func form(_ type: String, _ payload: [UInt8]) -> Data {
        var bytes = Array("FORM".utf8) + u32(payload.count + 4) + Array(type.utf8) + payload
        bytes += [UInt8](repeating: 0, count: 8)
        return Data(bytes)
    }

    @Test("Parses LWO2 layers, geometry, UV maps, surfaces, and clips")
    func lwo2() {
        var payload: [UInt8] = []
        var layerPayload: [UInt8] = u16(0) + u16(0)
        layerPayload += f32(1) + f32(2) + f32(3)
        layerPayload += padString("Layer1") + u16(0)
        payload += chunk("LAYR", layerPayload)
        payload += chunk("PNTS", f32(1.5) + f32(2) + f32(3))
        payload += chunk("POLS", Array("FACE".utf8) + u16(3) + u16(0) + u16(1) + u16(2))
        var vmap: [UInt8] = Array("TXUV".utf8) + u16(2) + padString("UV")
        vmap += u16(0) + f32(0.25) + f32(0.75)
        vmap += u16(1) + f32(0.5) + f32(0.5)
        payload += chunk("VMAP", vmap)
        var vmad: [UInt8] = Array("TXUV".utf8) + u16(2) + padString("UV")
        vmad += u16(1) + u16(0) + f32(0.1) + f32(0.2)
        payload += chunk("VMAD", vmad)
        payload += chunk("PTAG", Array("SURF".utf8) + u16(0) + u16(0))
        payload += chunk("TAGS", padString("Mat"))
        var surface: [UInt8] = padString("Mat") + padString("")
        surface += chunk("COLR", f32(0.5) + f32(0.25) + f32(0.125) + [0, 0])
        surface += chunk("DIFF", f32(0.75) + [0, 0])
        surface += chunk("SIDE", u16(1))
        payload += chunk("SURF", surface)
        var clip: [UInt8] = u32(0) + Array("STIL".utf8) + u16(8) + padString("tex.png")
        payload += chunk("CLIP", clip)

        let tree = IFFParser().parse(form("LWO2", payload))
        #expect(tree["format"] as? String == "LWO2")
        let layers = tree["layers"] as? [[String: Any]]
        #expect(layers?.count == 1)
        let layer = layers?.first
        #expect(layer?["name"] as? String == "Layer1")
        #expect(layer?["pivot"] as? [CGFloat] == [-1, 2, 3])
        #expect(layer?["parent"] as? Int == 0)
        let geometry = layer?["geometry"] as? [String: Any]
        #expect(geometry?["type"] as? String == "FACE")
        #expect(geometry?["vertexIndices"] as? [Int] == [0, 1, 2])
        #expect(geometry?["polygonDimensions"] as? [Int] == [3])
        #expect(geometry?["materialIndices"] as? [Int] == [0, 0])
        let points = geometry?["points"] as? [CGFloat]
        #expect(points?.count == 3)
        #expect(points?[0] == -1.5)
        let uvs = layer?["uvs"] as? [String: Any]
        let uv = uvs?["UV"] as? [String: Any]
        #expect(uv?["uvIndices"] as? [Int] == [0, 1])
        #expect(uv?["uvs"] as? [CGFloat] == [0.25, 0.75, 0.5, 0.5])
        let dis = layer?["discontinuousUVs"] as? [String: Any]
        let vmadMap = dis?["UV"] as? [String: Any]
        #expect(vmadMap?["polyIndices"] as? [Int] == [0])
        #expect(vmadMap?["uvs"] as? [CGFloat] == [CGFloat(Float(0.1)), CGFloat(Float(0.2))])
        #expect(tree["tags"] as? [String] == ["Mat"])
        let materials = tree["materials"] as? [String: Any]
        let material = materials?["Mat"] as? [String: Any]
        #expect(material?["name"] as? String == "Mat")
        let attributes = material?["attributes"] as? [String: Any]
        #expect(attributes?["inputName"] == nil)
        let color = attributes?["Color"] as? [String: Any]
        #expect(color?["value"] as? [CGFloat] == [0.5, 0.25, 0.125])
        let diffuse = attributes?["Diffuse"] as? [String: Any]
        #expect(diffuse?["value"] as? CGFloat == 0.75)
        #expect(attributes?["side"] as? Int == 1)
        let textures = tree["textures"] as? [[String: Any]]
        #expect(textures?.first?["fileName"] as? String == "tex.png")
    }

    @Test("Parses LWO3 surfaces and point chunks")
    func lwo3() {
        var payload: [UInt8] = []
        var layerPayload: [UInt8] = u16(0) + u16(0) + f32(0) + f32(0) + f32(0)
        layerPayload += padString("L3") + u16(0)
        payload += chunk("LAYR", layerPayload)
        payload += chunk("PNTS", f32(2) + f32(3) + f32(4))
        payload += chunk("POLS", Array("FACE".utf8) + u16(3) + u16(0) + u16(1) + u16(1))
        var surface: [UInt8] = [UInt8](repeating: 0, count: 8) + padString("M3") + padString("")
        surface += chunk("IMAP", u32(7))
        surface += chunk("SSHN", padString("surface"))
        payload += chunk("SURF", surface)
        let tree = IFFParser().parse(form("LWO3", payload))
        #expect(tree["format"] as? String == "LWO3")
        let layer = (tree["layers"] as? [[String: Any]])?.first
        #expect(layer?["name"] as? String == "L3")
        let materials = tree["materials"] as? [String: Any]
        let material = materials?["M3"] as? [String: Any]
        let attributes = material?["attributes"] as? [String: Any]
        #expect(attributes?["imageMapIndex"] as? UInt32 == 7)
        #expect(material?["surfaceShaderName"] as? String == "surface")
        let blocks = tree["M3"] == nil
        #expect(blocks)
    }
}
