import CoreGraphics
import Testing
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("Fog")
struct FogTests {
    @Test("Instancing")
    func instancing() {
        let object = Fog()
        #expect(object.color == Color(0xffffff))
        #expect(object.near == 1)
        #expect(object.far == 1000)

        let objectColor = Fog(0xffffff)
        #expect(objectColor.color.getHex() == 0xffffff)

        let objectAll = Fog(0xffffff, 0.015, 100)
        #expect(objectAll.near == 0.015)
        #expect(objectAll.far == 100)
    }

    @Test("isFog")
    func isFog() {
        let object = Fog()
        #expect(object.isFog)
    }

    @Test("defaults")
    func defaults() {
        let fog = Fog()
        #expect(fog.name == "")
        #expect(fog.color == Color(0xffffff))
        #expect(fog.near == 1)
        #expect(fog.far == 1000)
    }

    @Test("clone")
    func clone() {
        let fog = Fog(0x123456, 2, 50)
        let copy = fog.clone()
        #expect(copy !== fog)
        #expect(copy.color == fog.color)
        #expect(copy.near == 2)
        #expect(copy.far == 50)
        copy.color.setHex(0x000000)
        #expect(copy.color != fog.color)
    }

    @Test("toJSON")
    func toJSON() {
        let fog = Fog(0xcccccc, 10, 15)
        let json = fog.toJSON()
        #expect(json["type"] as? String == "Fog")
        #expect(json["color"] as? Int == Color(0xcccccc).getHex())
        #expect(json["near"] as? CGFloat == 10)
        #expect(json["far"] as? CGFloat == 15)
    }
}
