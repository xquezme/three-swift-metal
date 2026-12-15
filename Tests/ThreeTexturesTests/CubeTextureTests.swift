import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeTextures

@MainActor
@Suite("CubeTexture")
struct CubeTextureTests {
    @Test("Extending")
    func extending() {
        let object = CubeTexture()
        let base: Texture = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = CubeTexture()
        #expect(object.images.isEmpty)
        #expect(object.mapping == CubeReflectionMapping)
    }

    @Test("isCubeTexture")
    func isCubeTexture() {
        let object = CubeTexture()
        #expect(object.isCubeTexture)
        #expect(object.isTexture)
    }

    @Test("defaults")
    func defaults() {
        let texture = CubeTexture()
        #expect(texture.mapping == CubeReflectionMapping)
        #expect(texture.wrapS == ClampToEdgeWrapping)
        #expect(texture.wrapT == ClampToEdgeWrapping)
        #expect(texture.magFilter == LinearFilter)
        #expect(texture.minFilter == LinearMipmapLinearFilter)
        #expect(texture.format == RGBAFormat)
        #expect(texture.type == UnsignedByteType)
        #expect(texture.anisotropy == 1)
        #expect(texture.colorSpace == NoColorSpace)
        #expect(!texture.flipY)
        #expect(texture.generateMipmaps)
        #expect(texture.width == 0)
        #expect(texture.height == 0)
        #expect(texture.depth == 0)
        #expect(texture.images.isEmpty)
        if case .images(let images) = texture.image {
            #expect(images.isEmpty)
        } else {
            Issue.record("CubeTexture image should be an empty image list")
        }
    }

    @Test("images alias and dimensions")
    func imagesAlias() {
        let face = ImageSource.dimensions(ImageDimensions(width: 64, height: 64, depth: 0))
        let faces = [face, face, face, face, face, face]
        let texture = CubeTexture(faces)
        #expect(texture.images.count == 6)
        #expect(texture.width == 64)
        #expect(texture.height == 64)
        #expect(texture.depth == 0)
        if case .images(let stored) = texture.image {
            #expect(stored.count == 6)
        } else {
            Issue.record("CubeTexture image should be an image list")
        }

        let replacement = [face]
        texture.images = replacement
        #expect(texture.images.count == 1)
    }

    @Test("constructor arguments")
    func constructorArguments() {
        let face = ImageSource.dimensions(ImageDimensions(width: 16, height: 16, depth: 0))
        let texture = CubeTexture(
            [face, face, face, face, face, face],
            CubeRefractionMapping,
            RepeatWrapping,
            MirroredRepeatWrapping,
            NearestFilter,
            NearestMipmapLinearFilter,
            RedFormat,
            HalfFloatType,
            2,
            SRGBColorSpace,
        )
        #expect(texture.mapping == CubeRefractionMapping)
        #expect(texture.wrapS == RepeatWrapping)
        #expect(texture.wrapT == MirroredRepeatWrapping)
        #expect(texture.magFilter == NearestFilter)
        #expect(texture.minFilter == NearestMipmapLinearFilter)
        #expect(texture.format == RedFormat)
        #expect(texture.type == HalfFloatType)
        #expect(texture.anisotropy == 2)
        #expect(texture.colorSpace == SRGBColorSpace)
        #expect(!texture.flipY)
        #expect(texture.width == 16)
    }

    @Test("copy and clone")
    func copyAndClone() {
        let face = ImageSource.dimensions(ImageDimensions(width: 32, height: 32, depth: 0))
        let texture = CubeTexture([face, face, face, face, face, face])
        texture.name = "cube"
        texture.rotation = 0.5

        let clone: CubeTexture = texture.clone()
        #expect(clone !== texture)
        #expect(clone.isCubeTexture)
        #expect(clone.name == "cube")
        #expect(clone.rotation == 0.5)
        #expect(clone.images.count == 6)
        #expect(clone.mapping == CubeReflectionMapping)
        #expect(!clone.flipY)
        #expect(clone.source === texture.source)
    }

    @Test("needsUpdate and dispose events")
    func needsUpdateAndDispose() {
        let texture = CubeTexture()
        var disposeCount = 0
        texture.addEventListener("dispose") { _ in disposeCount += 1 }
        texture.needsUpdate = true
        #expect(texture.version == 1)
        #expect(texture.source.version == 1)
        texture.dispose()
        #expect(disposeCount == 1)
    }
}
