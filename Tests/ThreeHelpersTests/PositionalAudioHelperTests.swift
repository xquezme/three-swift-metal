import CoreGraphics
import Testing
import ThreeAudio
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeObjects

@MainActor
@Suite("PositionalAudioHelper")
struct PositionalAudioHelperTests {
    @Test("Builds cone segments and groups")
    func coneGeometry() {
        let listener = AudioListener()
        let audio = PositionalAudio(listener)
        audio.setDirectionalCone(90, 180, 0.25)
        let helper = PositionalAudioHelper(
            audio,
            range: 2,
            divisionsInnerAngle: 4,
            divisionsOuterAngle: 1,
        )
        #expect(helper.isPositionalAudioHelper)
        #expect(helper.type == "PositionalAudioHelper")
        #expect(helper.audio === audio)
        #expect(helper.materialArray?.count == 2)
        #expect(helper.geometry.groups.count == 3)
        let position = helper.geometry.attributes["position"] as! BufferAttribute
        #expect(position.count == 21)
        var maxRadius: CGFloat = 0
        for index in 0..<position.count {
            maxRadius = max(maxRadius, abs(position.getX(index)), abs(position.getZ(index)))
        }
        #expect(abs(maxRadius - 2) < 1e-4)
        helper.dispose()
    }

    @Test("Equal cone angles hide the outer material")
    func equalAngles() {
        let listener = AudioListener()
        let audio = PositionalAudio(listener)
        audio.setDirectionalCone(180, 180, 0)
        let helper = PositionalAudioHelper(audio)
        #expect(helper.materialArray?[0].visible == false)
    }
}
