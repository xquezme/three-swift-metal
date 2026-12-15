import CoreGraphics
import Testing
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
func expectStandardLightTests(_ light: Light, make: (any MaterialColorConvertible) -> Light) {
    expectLightCopyAndClone(light, make: make)
    if light.type != "Light" {
        let json = light.toJSON()
        guard let metadata = json["metadata"] as? [String: Any],
            let object = json["object"] as? [String: Any]
        else {
            Issue.record("missing JSON data")
            return
        }
        #expect((metadata["version"] as? Double) == 4.7)
        #expect(object["type"] as? String == light.type)
        #expect(object["uuid"] as? String == light.uuid)
        #expect(object["id"] == nil)
        #expect(object["color"] as? Int == light.color.getHex())
        #expect(object["intensity"] as? CGFloat == light.intensity)
    }
}

@MainActor
func expectLightCopyAndClone(_ light: Light, make: (any MaterialColorConvertible) -> Light) {
    let copied = make(0xc0ffee)
    copied.copy(light)
    #expect(copied.uuid != light.uuid)
    #expect(copied.id != light.id)
    #expect(copied.color == light.color)
    #expect(copied.intensity == light.intensity)
    copied.color.setHex(0xc0ffee)
    #expect(copied.color.getHex() != light.color.getHex())
    #expect(type(of: copied) == type(of: light))

    let cloned = light.clone()
    #expect(cloned.uuid != light.uuid)
    #expect(cloned.id != light.id)
    #expect(cloned.color == light.color)
    #expect(cloned.intensity == light.intensity)
    cloned.color.setHex(0xc0ffee)
    #expect(cloned.color.getHex() != light.color.getHex())
    #expect(type(of: cloned) == type(of: light))
}
