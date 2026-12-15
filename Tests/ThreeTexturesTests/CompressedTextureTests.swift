import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeTextures

@MainActor
@Suite("CompressedTexture")
struct CompressedTextureTests {
    @Test("Extending")
    func extending() {
        let object = CompressedTexture()
        let base: Texture = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = CompressedTexture()
        #expect(object.width == 0)
        #expect(object.height == 0)
    }

    @Test("isCompressedTexture")
    func isCompressedTexture() {
        let object = CompressedTexture()
        #expect(object.isCompressedTexture)
        #expect(object.isTexture)
    }

    @Test("defaults")
    func defaults() {
        let texture = CompressedTexture()
        #expect(texture.mapping == UVMapping)
        #expect(texture.wrapS == ClampToEdgeWrapping)
        #expect(texture.wrapT == ClampToEdgeWrapping)
        #expect(texture.magFilter == LinearFilter)
        #expect(texture.minFilter == LinearMipmapLinearFilter)
        #expect(texture.format == RGBAFormat)
        #expect(texture.type == UnsignedByteType)
        #expect(texture.colorSpace == NoColorSpace)
        #expect(!texture.flipY)
        #expect(!texture.generateMipmaps)
        #expect(texture.mipmaps.isEmpty)
        #expect(texture.depth == 0)
        if case .dimensions(let dimensions) = texture.image {
            #expect(dimensions == ImageDimensions(width: 0, height: 0, depth: 0))
        } else {
            Issue.record("CompressedTexture image should be dimensions")
        }
    }

    @Test("constructor arguments")
    func constructorArguments() {
        let mipmaps = [
            TextureMipmap(data: TypedArray.uint8([1, 2, 3, 4]), width: 4, height: 4),
            TextureMipmap(data: TypedArray.uint8([5, 6]), width: 2, height: 2),
        ]
        let texture = CompressedTexture(
            mipmaps,
            4,
            4,
            RedFormat,
            HalfFloatType,
            CubeReflectionMapping,
            RepeatWrapping,
            MirroredRepeatWrapping,
            NearestFilter,
            LinearFilter,
            8,
            SRGBColorSpace,
        )
        #expect(texture.width == 4)
        #expect(texture.height == 4)
        #expect(texture.depth == 0)
        #expect(texture.format == RedFormat)
        #expect(texture.type == HalfFloatType)
        #expect(texture.mapping == CubeReflectionMapping)
        #expect(texture.wrapS == RepeatWrapping)
        #expect(texture.wrapT == MirroredRepeatWrapping)
        #expect(texture.magFilter == NearestFilter)
        #expect(texture.minFilter == LinearFilter)
        #expect(texture.anisotropy == 8)
        #expect(texture.colorSpace == SRGBColorSpace)
        #expect(texture.mipmaps == mipmaps)
        #expect(!texture.flipY)
        #expect(!texture.generateMipmaps)
    }

    @Test("copy and clone")
    func copyAndClone() {
        let mipmap = TextureMipmap(data: TypedArray.uint8([1, 2, 3, 4]), width: 2, height: 2)
        let texture = CompressedTexture([mipmap], 2, 2)
        texture.name = "compressed"

        let clone: CompressedTexture = texture.clone()
        #expect(clone !== texture)
        #expect(clone.isCompressedTexture)
        #expect(clone.name == "compressed")
        #expect(clone.width == 2)
        #expect(clone.height == 2)
        #expect(clone.mipmaps == [mipmap])
        #expect(clone.source === texture.source)
    }

    @Test("needsUpdate and dispose events")
    func needsUpdateAndDispose() {
        let texture = CompressedTexture()
        var disposeCount = 0
        texture.addEventListener("dispose") { _ in disposeCount += 1 }
        texture.needsUpdate = true
        #expect(texture.version == 1)
        #expect(texture.source.version == 1)
        texture.dispose()
        #expect(disposeCount == 1)
    }
}
