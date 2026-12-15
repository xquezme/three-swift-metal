import Testing
import ThreeCore
import ThreeLoaders
import ThreeTextures

@MainActor
@Suite("IESLoader")
struct IESLoaderTests {
    private let sample = """
        IESNA:LM-63-2002
        [TEST]
        TILT=NONE
        1 1000 1 3 5 1 2 0 0 0
        1 1 1
        0 45 90
        0 90 180 270 360
        100 200 300
        100 200 300
        100 200 300
        100 200 300
        100 200 300
        """

    @Test("Parses IES text into a half-float texture")
    func parsesIES() {
        let loader = IESLoader()
        #expect(loader.type == HalfFloatType)
        let texture = loader.parse(sample)
        #expect(texture.width == 180)
        #expect(texture.height == 360)
        #expect(texture.format == RedFormat)
        #expect(texture.type == HalfFloatType)
        #expect(texture.minFilter == LinearFilter)
        #expect(texture.magFilter == LinearFilter)
        #expect(texture.wrapT == RepeatWrapping)
        #expect(texture.generateMipmaps == false)
        if case .typedArray(let data, let width, let height, _) = texture.image {
            #expect(width == 180)
            #expect(height == 360)
            #expect(data?.length == 180 * 360)
            #expect(data?.kind == .uint16)
        } else {
            Issue.record("Expected a typed array image")
        }
    }

    @Test("Supports byte and float target types")
    func supportsTypes() {
        let byteLoader = IESLoader()
        byteLoader.type = UnsignedByteType
        let byteTexture = byteLoader.parse(sample)
        #expect(byteTexture.type == UnsignedByteType)
        if case .typedArray(let data, _, _, _) = byteTexture.image {
            #expect(data?.kind == .uint8)
        }
        let floatLoader = IESLoader()
        floatLoader.type = FloatType
        let floatTexture = floatLoader.parse(sample)
        #expect(floatTexture.type == FloatType)
        if case .typedArray(let data, _, _, _) = floatTexture.image {
            #expect(data?.kind == .float32)
            #expect(data?.length == 180 * 360)
        }
    }

    @Test("Handles symmetric single horizontal angle profiles")
    func symmetricProfile() {
        let text = """
            IESNA:LM-63-2002
            TILT=NONE
            1 1000 1 2 1 1 2 0 0 0
            1 1 1
            0 90
            0
            50
            100
            """
        let texture = IESLoader().parse(text)
        #expect(texture.width == 180)
        #expect(texture.height == 1)
    }
}
