import CoreGraphics
import Testing
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("FogExp2")
struct FogExp2Tests {
    @Test("Instancing")
    func instancing() {
        let object = FogExp2()
        #expect(object.color == Color(0xffffff))
        #expect(object.density == 0.00025)

        let objectColor = FogExp2(0xffffff)
        #expect(objectColor.color.getHex() == 0xffffff)

        let objectAll = FogExp2(0xffffff, 0.00030)
        expectClose(objectAll.density, 0.00030)
    }

    @Test("isFogExp2")
    func isFogExp2() {
        let object = FogExp2()
        #expect(object.isFogExp2)
    }

    @Test("defaults")
    func defaults() {
        let fog = FogExp2()
        #expect(fog.name == "")
        #expect(fog.color == Color(0xffffff))
        #expect(fog.density == 0.00025)
    }

    @Test("clone")
    func clone() {
        let fog = FogExp2(0x123456, 0.5)
        let copy = fog.clone()
        #expect(copy !== fog)
        #expect(copy.color == fog.color)
        #expect(copy.density == 0.5)
        copy.density = 1
        #expect(copy.density != fog.density)
    }

    @Test("toJSON")
    func toJSON() {
        let fog = FogExp2(0xcccccc, 0.002)
        let json = fog.toJSON()
        #expect(json["type"] as? String == "FogExp2")
        #expect(json["color"] as? Int == Color(0xcccccc).getHex())
        #expect(json["density"] as? CGFloat == 0.002)
    }
}
