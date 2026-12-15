import Testing
import ThreeCore
import ThreeLoaders
import ThreeMath

@Suite("MaterialXUtils")
struct MaterialXUtilsTests {
    @Test("Normalizes MaterialX utility values")
    func utils() {
        #expect(MaterialXUtils.normalizeSpaceName(" WORLD ") == "world")
        #expect(MaterialXUtils.normalizeSpaceName("MODEL") == "object")
        #expect(MaterialXUtils.normalizeSpaceName(nil) == "world")
        #expect(MaterialXUtils.normalizeSpaceName("other", fallback: "object") == "object")
        #expect(MaterialXUtils.isBooleanNode("bool"))
        #expect(MaterialXUtils.isBooleanNode("float", isOperatorNode: true, op: "=="))
        #expect(!MaterialXUtils.isBooleanNode("float"))
        #expect(MaterialXUtils.toBooleanNode(1))
        #expect(!MaterialXUtils.toBooleanNode(0))
        #expect(!MaterialXUtils.toBooleanNode(nil))
        #expect(MaterialXUtils.getComponentCountForType("vector2") == 2)
        #expect(MaterialXUtils.getComponentCountForType("color3") == 3)
        #expect(MaterialXUtils.getComponentCountForType("vector4") == 4)
        #expect(MaterialXUtils.toVec3Channels(Vector4(1, 2, 3, 4)) == Vector3(1, 2, 3))
        #expect(MaterialXUtils.resolveTextureAddressMode(nil) == "periodic")
        #expect(MaterialXUtils.resolveTextureAddressMode(" MIRROR ") == "mirror")
        #expect(MaterialXUtils.resolveTextureAddressMode("bogus") == nil)
        #expect(MaterialXUtils.TEXTURE_ADDRESS_MODE_WRAPPING["periodic"] == RepeatWrapping)
    }
}
