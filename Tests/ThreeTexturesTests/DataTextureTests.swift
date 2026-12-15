import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeTextures

@MainActor
@Suite("DataTexture")
struct DataTextureTests {
    @Test("Extending")
    func extending() {
        let object = DataTexture()
        let base: Texture = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = DataTexture()
        #expect(object.width == 1)
        #expect(object.height == 1)
        #expect(object.depth == 0)
    }

    @Test("isDataTexture")
    func isDataTexture() {
        let object = DataTexture()
        #expect(object.isDataTexture)
        #expect(object.isTexture)
    }

    @Test("defaults")
    func defaults() {
        let texture = DataTexture()
        #expect(texture.mapping == UVMapping)
        #expect(texture.wrapS == ClampToEdgeWrapping)
        #expect(texture.wrapT == ClampToEdgeWrapping)
        #expect(texture.magFilter == NearestFilter)
        #expect(texture.minFilter == NearestFilter)
        #expect(texture.format == RGBAFormat)
        #expect(texture.type == UnsignedByteType)
        #expect(texture.anisotropy == 1)
        #expect(texture.colorSpace == NoColorSpace)
        #expect(!texture.generateMipmaps)
        #expect(!texture.flipY)
        #expect(texture.unpackAlignment == 1)
        #expect(!texture.isArrayTexture)
        #expect(texture.image?.size == ImageDimensions(width: 1, height: 1, depth: 0))
        if case .typedArray(let data, let width, let height, let depth) = texture.image {
            #expect(data == nil)
            #expect(width == 1)
            #expect(height == 1)
            #expect(depth == 0)
        } else {
            Issue.record("DataTexture image should be a typed array source")
        }
    }

    @Test("constructor arguments")
    func constructorArguments() {
        let data = TypedArray.uint8([1, 2, 3, 4, 5, 6, 7, 8])
        let texture = DataTexture(
            data,
            2,
            4,
            RedFormat,
            HalfFloatType,
            CubeReflectionMapping,
            RepeatWrapping,
            MirroredRepeatWrapping,
            LinearFilter,
            LinearMipmapLinearFilter,
            4,
            SRGBColorSpace,
        )
        #expect(texture.width == 2)
        #expect(texture.height == 4)
        #expect(texture.depth == 0)
        #expect(texture.format == RedFormat)
        #expect(texture.type == HalfFloatType)
        #expect(texture.mapping == CubeReflectionMapping)
        #expect(texture.wrapS == RepeatWrapping)
        #expect(texture.wrapT == MirroredRepeatWrapping)
        #expect(texture.magFilter == LinearFilter)
        #expect(texture.minFilter == LinearMipmapLinearFilter)
        #expect(texture.anisotropy == 4)
        #expect(texture.colorSpace == SRGBColorSpace)
        if case .typedArray(let stored, _, _, _) = texture.image {
            #expect(stored == data)
        } else {
            Issue.record("DataTexture image should be a typed array source")
        }
    }

    @Test("data bytes constructor")
    func dataBytesConstructor() {
        let bytes = Data([0, 1, 2, 3])
        let texture = DataTexture(data: bytes, width: 1, height: 1, colorSpace: SRGBColorSpace)
        #expect(texture.width == 1)
        #expect(texture.height == 1)
        #expect(texture.colorSpace == SRGBColorSpace)
        if case .data(let stored, let width, let height, let depth) = texture.image {
            #expect(stored == bytes)
            #expect(width == 1)
            #expect(height == 1)
            #expect(depth == 0)
        } else {
            Issue.record("DataTexture image should be a raw data source")
        }
    }

    @Test("copy and clone")
    func copyAndClone() {
        let data = TypedArray.uint8([1, 2, 3, 4])
        let texture = DataTexture(
            data,
            2,
            2,
            RGFormat,
            FloatType,
            CubeReflectionMapping,
            RepeatWrapping,
            RepeatWrapping,
            LinearFilter,
            LinearFilter,
            2,
            SRGBColorSpace,
        )
        texture.name = "data"
        texture.needsUpdate = true

        let clone: DataTexture = texture.clone()
        #expect(clone !== texture)
        #expect(clone.isDataTexture)
        #expect(clone.source === texture.source)
        #expect(clone.name == "data")
        #expect(clone.width == 2)
        #expect(clone.height == 2)
        #expect(clone.format == RGFormat)
        #expect(clone.type == FloatType)
        #expect(clone.mapping == CubeReflectionMapping)
        #expect(clone.wrapS == RepeatWrapping)
        #expect(clone.wrapT == RepeatWrapping)
        #expect(clone.magFilter == LinearFilter)
        #expect(clone.minFilter == LinearFilter)
        #expect(clone.anisotropy == 2)
        #expect(clone.colorSpace == SRGBColorSpace)
        #expect(!clone.generateMipmaps)
        #expect(!clone.flipY)
        #expect(clone.unpackAlignment == 1)
        #expect(clone.version == 1)
        if case .typedArray(let stored, _, _, _) = clone.image {
            #expect(stored == data)
        } else {
            Issue.record("DataTexture clone should keep its image")
        }
    }

    @Test("needsUpdate and dispose events")
    func needsUpdateAndDispose() {
        let texture = DataTexture()
        var disposeCount = 0
        texture.addEventListener("dispose") { _ in disposeCount += 1 }
        texture.needsUpdate = true
        #expect(texture.version == 1)
        #expect(texture.source.version == 1)
        texture.needsUpdate = true
        #expect(texture.version == 2)
        texture.dispose()
        #expect(disposeCount == 1)
    }
}
