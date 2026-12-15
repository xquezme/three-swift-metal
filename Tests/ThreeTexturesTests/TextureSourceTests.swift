import Testing
import ThreeCore
import ThreeMath

@testable import ThreeTextures

@MainActor
@Suite("TextureSource")
struct TextureSourceTests {
    @Test("Instancing")
    func instancing() {
        let object = TextureSource()
        #expect(object.data == nil)
        #expect(object.dataReady)
        #expect(object.version == 0)
    }

    @Test("isTextureSource")
    func isTextureSource() {
        let object = TextureSource()
        #expect(object.isTextureSource)
    }

    @Test("getSize")
    func getSize() {
        var target = Vector3()

        TextureSource(.dimensions(ImageDimensions(width: 8, height: 4, depth: 2))).getSize(&target)
        #expect([target.x, target.y, target.z] == [8, 4, 2])

        TextureSource(nil).getSize(&target)
        #expect([target.x, target.y, target.z] == [0, 0, 0])

        TextureSource(.dimensions(ImageDimensions(width: 0, height: 0, depth: 1))).getSize(&target)
        #expect([target.x, target.y, target.z] == [0, 0, 1])
    }

    @Test("needsUpdate increments version")
    func needsUpdate() {
        let source = TextureSource()
        source.needsUpdate = true
        #expect(source.version == 1)
        source.needsUpdate = true
        #expect(source.version == 2)
        source.needsUpdate = false
        #expect(source.version == 2)
    }
}
