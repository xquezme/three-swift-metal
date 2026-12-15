import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeTextures

@MainActor
@Suite("Texture")
struct TextureTests {
    @Test("Extending")
    func extending() {
        let object = Texture()
        let base: EventDispatcher = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = Texture()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
        #expect(object.source.data == nil)
        #expect(object.source.isTextureSource)
    }

    @Test("isTexture")
    func isTexture() {
        let object = Texture()
        #expect(object.isTexture)
    }

    @Test("dispose")
    func dispose() {
        let object = Texture()
        object.dispose()
    }

    @Test("defaults")
    func defaults() {
        let texture = Texture()
        #expect(texture.name == "")
        #expect(texture.image == nil)
        #expect(texture.mipmaps.isEmpty)
        #expect(texture.mapping == UVMapping)
        #expect(texture.channel == 0)
        #expect(texture.wrapS == ClampToEdgeWrapping)
        #expect(texture.wrapT == ClampToEdgeWrapping)
        #expect(texture.magFilter == LinearFilter)
        #expect(texture.minFilter == LinearMipmapLinearFilter)
        #expect(texture.anisotropy == Texture.DEFAULT_ANISOTROPY)
        #expect(texture.format == RGBAFormat)
        #expect(texture.internalFormat == nil)
        #expect(texture.type == UnsignedByteType)
        #expect(texture.offset == Vector2(0, 0))
        #expect(texture.repeat == Vector2(1, 1))
        #expect(texture.center == Vector2(0, 0))
        #expect(texture.rotation == 0)
        #expect(texture.matrixAutoUpdate)
        #expect(texture.matrix.equals(Matrix3()))
        #expect(texture.generateMipmaps)
        #expect(texture.mipmapsAutoUpdate)
        #expect(texture.premultiplyAlpha == false)
        #expect(texture.flipY)
        #expect(texture.unpackAlignment == 4)
        #expect(texture.unpackRowLength == 0)
        #expect(texture.unpackColorSpace == NoColorSpace)
        #expect(texture.colorSpace == NoColorSpace)
        #expect(texture.userData.isEmpty)
        #expect(texture.updateRanges.isEmpty)
        #expect(texture.version == 0)
        #expect(texture.onUpdate == nil)
        #expect(texture.renderTarget == nil)
        #expect(texture.isRenderTargetTexture == false)
        #expect(texture.isArrayTexture == false)
        #expect(texture.pmremVersion == 0)
        #expect(texture.isPMREMTexture == false)
        #expect(texture.normalized == false)
        #expect(texture.width == 0)
        #expect(texture.height == 0)
        #expect(texture.depth == 0)
        #expect(Texture.DEFAULT_IMAGE == nil)
        #expect(Texture.DEFAULT_MAPPING == UVMapping)
        #expect(Texture.DEFAULT_ANISOTROPY == 1)
    }

    @Test("constructor arguments")
    func constructorArguments() {
        let image = ImageSource.cgImage(makeCGImage(width: 8, height: 4))
        let texture = Texture(
            image,
            CubeReflectionMapping,
            RepeatWrapping,
            MirroredRepeatWrapping,
            NearestFilter,
            NearestMipmapLinearFilter,
            RedFormat,
            FloatType,
            4,
            SRGBColorSpace,
        )

        #expect(texture.width == 8)
        #expect(texture.height == 4)
        #expect(texture.depth == 0)
        #expect(texture.mapping == CubeReflectionMapping)
        #expect(texture.wrapS == RepeatWrapping)
        #expect(texture.wrapT == MirroredRepeatWrapping)
        #expect(texture.magFilter == NearestFilter)
        #expect(texture.minFilter == NearestMipmapLinearFilter)
        #expect(texture.format == RedFormat)
        #expect(texture.type == FloatType)
        #expect(texture.anisotropy == 4)
        #expect(texture.colorSpace == SRGBColorSpace)
    }

    @Test("image assignment updates source")
    func imageAssignment() {
        let texture = Texture()
        let image = makeCGImage(width: 5, height: 3)
        texture.image = .cgImage(image)
        #expect(texture.width == 5)
        #expect(texture.height == 3)
        #expect(texture.source.data?.size == ImageDimensions(width: 5, height: 3, depth: 0))
    }

    @Test("array texture flag from depth")
    func arrayTextureFlag() {
        let single = Texture(.dimensions(ImageDimensions(width: 4, height: 4, depth: 1)))
        #expect(!single.isArrayTexture)

        let array = Texture(.dimensions(ImageDimensions(width: 4, height: 4, depth: 8)))
        #expect(array.isArrayTexture)
        #expect(array.depth == 8)
    }

    @Test("needsUpdate version")
    func needsUpdateVersion() {
        let texture = Texture()
        #expect(texture.version == 0)
        #expect(texture.source.version == 0)

        texture.needsUpdate = false
        #expect(texture.version == 0)
        #expect(texture.source.version == 0)

        texture.needsUpdate = true
        #expect(texture.version == 1)
        #expect(texture.source.version == 1)

        texture.needsUpdate = true
        #expect(texture.version == 2)
        #expect(texture.source.version == 2)

        texture.source.needsUpdate = true
        #expect(texture.source.version == 3)
        #expect(texture.version == 2)
    }

    @Test("needsPMREMUpdate version")
    func needsPMREMUpdateVersion() {
        let texture = Texture()
        texture.needsPMREMUpdate = false
        #expect(texture.pmremVersion == 0)
        texture.needsPMREMUpdate = true
        #expect(texture.pmremVersion == 1)
    }

    @Test("updateMatrix")
    func updateMatrix() {
        let texture = Texture()
        texture.offset.set(0.1, 0.2)
        texture.repeat.set(2, 3)
        texture.rotation = 0.5
        texture.center.set(0.5, 0.5)
        texture.updateMatrix()

        var expected = Matrix3()
        expected.setUvTransform(0.1, 0.2, 2, 3, 0.5, 0.5, 0.5)
        let actualElements = texture.matrix.elements
        let expectedElements = expected.elements
        for index in 0..<9 {
            expectClose(actualElements[index], expectedElements[index])
        }
    }

    @Test("update ranges")
    func updateRanges() {
        let texture = Texture()
        texture.addUpdateRange(4, 8)
        texture.addUpdateRange(12, 4)
        #expect(
            texture.updateRanges == [
                UpdateRange(start: 4, count: 8),
                UpdateRange(start: 12, count: 4),
            ]
        )
        texture.clearUpdateRanges()
        #expect(texture.updateRanges.isEmpty)
    }

    @Test("transformUv basic")
    func transformUvBasic() {
        let texture = Texture()
        texture.flipY = false
        var uv = Vector2(0.25, 0.5)
        texture.transformUv(&uv)
        #expect(uv == Vector2(0.25, 0.5))

        texture.repeat.set(2, 2)
        texture.wrapS = RepeatWrapping
        texture.wrapT = RepeatWrapping
        texture.updateMatrix()
        uv = Vector2(0.75, 0.25)
        texture.transformUv(&uv)
        expectClose(uv, Vector2(0.5, 0.5))
    }

    @Test("transformUv wrapping")
    func transformUvWrapping() {
        let texture = Texture()
        texture.flipY = false

        texture.offset.set(1.25, -0.2)
        texture.wrapS = ClampToEdgeWrapping
        texture.wrapT = ClampToEdgeWrapping
        texture.updateMatrix()
        var uv = Vector2(0, 0)
        texture.transformUv(&uv)
        expectClose(uv, Vector2(1, 0))

        texture.offset.set(0.25, 0.25)
        texture.repeat.set(1, 1)
        texture.wrapS = MirroredRepeatWrapping
        texture.wrapT = MirroredRepeatWrapping
        texture.updateMatrix()
        uv = Vector2(1, 0.5)
        texture.transformUv(&uv)
        expectClose(uv, Vector2(0.75, 0.75))

        texture.offset.set(-0.5, 0)
        texture.updateMatrix()
        uv = Vector2(0.25, 0)
        texture.transformUv(&uv)
        expectClose(uv, Vector2(0.25, 0))
    }

    @Test("transformUv flipY and non-UV mappings")
    func transformUvFlipAndMapping() {
        let texture = Texture()
        var uv = Vector2(0.25, 0.25)
        texture.transformUv(&uv)
        expectClose(uv, Vector2(0.25, 0.75))

        texture.flipY = false
        uv = Vector2(0.25, 0.25)
        texture.transformUv(&uv)
        expectClose(uv, Vector2(0.25, 0.25))

        texture.mapping = CubeReflectionMapping
        texture.offset.set(0.5, 0.5)
        texture.updateMatrix()
        uv = Vector2(2, -3)
        texture.transformUv(&uv)
        expectClose(uv, Vector2(2, -3))
    }

    @Test("copy and clone")
    func copyAndClone() {
        let sourceImage = ImageSource.cgImage(makeCGImage(width: 6, height: 4))
        let texture = Texture(
            sourceImage,
            CubeRefractionMapping,
            RepeatWrapping,
            MirroredRepeatWrapping,
            NearestFilter,
            LinearMipmapNearestFilter,
            RGFormat,
            HalfFloatType,
            8,
            SRGBColorSpace,
        )
        texture.name = "source"
        texture.channel = 2
        texture.internalFormat = "RGBA16F"
        texture.normalized = true
        texture.offset.set(0.25, 0.5)
        texture.repeat.set(3, 4)
        texture.center.set(0.1, 0.2)
        texture.rotation = 0.75
        texture.matrixAutoUpdate = false
        texture.updateMatrix()
        texture.generateMipmaps = false
        texture.mipmapsAutoUpdate = false
        texture.premultiplyAlpha = true
        texture.flipY = false
        texture.unpackAlignment = 8
        texture.unpackRowLength = 16
        texture.unpackColorSpace = SRGBColorSpace
        texture.mipmaps = [TextureMipmap(data: TypedArray.uint8([1, 2]), width: 2, height: 1)]
        texture.userData = ["key": "value", "nested": ["values": [1, 2, 3]]]
        texture.renderTarget = RenderTarget()
        texture.isRenderTargetTexture = true
        texture.isPMREMTexture = true
        texture.isArrayTexture = true
        texture.addUpdateRange(0, 4)
        texture.onUpdate = { _ in }

        let clone = texture.clone()
        #expect(clone !== texture)
        #expect(clone.id != texture.id)
        #expect(clone.uuid != texture.uuid)
        #expect(clone.name == "source")
        #expect(clone.source === texture.source)
        #expect(clone.mipmaps == texture.mipmaps)
        #expect(clone.mapping == CubeRefractionMapping)
        #expect(clone.channel == 2)
        #expect(clone.wrapS == RepeatWrapping)
        #expect(clone.wrapT == MirroredRepeatWrapping)
        #expect(clone.magFilter == NearestFilter)
        #expect(clone.minFilter == LinearMipmapNearestFilter)
        #expect(clone.anisotropy == 8)
        #expect(clone.format == RGFormat)
        #expect(clone.internalFormat == "RGBA16F")
        #expect(clone.type == HalfFloatType)
        #expect(clone.normalized)
        #expect(clone.offset == Vector2(0.25, 0.5))
        #expect(clone.repeat == Vector2(3, 4))
        #expect(clone.center == Vector2(0.1, 0.2))
        #expect(clone.rotation == 0.75)
        #expect(clone.matrixAutoUpdate == false)
        #expect(clone.matrix.equals(texture.matrix))
        #expect(clone.generateMipmaps == false)
        #expect(clone.mipmapsAutoUpdate == false)
        #expect(clone.premultiplyAlpha)
        #expect(clone.flipY == false)
        #expect(clone.unpackAlignment == 8)
        #expect(clone.unpackRowLength == 16)
        #expect(clone.unpackColorSpace == SRGBColorSpace)
        #expect(clone.colorSpace == SRGBColorSpace)
        #expect(clone.renderTarget === texture.renderTarget)
        #expect(clone.isRenderTargetTexture)
        #expect(clone.isPMREMTexture)
        #expect(clone.isArrayTexture)
        #expect(clone.image?.size == ImageDimensions(width: 6, height: 4, depth: 0))
        #expect(clone.version == 1)
        #expect(clone.updateRanges.isEmpty)
        #expect(clone.onUpdate == nil)
        #expect(clone.userData["key"] as? String == "value")

        clone.userData["key"] = "changed"
        #expect(texture.userData["key"] as? String == "value")
        #expect(texture.version == 0)
        #expect(texture.source.version == 1)
    }

    @Test("dispose event")
    func disposeEvent() {
        let texture = Texture()
        var disposeCount = 0
        texture.addEventListener("dispose") { event in
            #expect(event.type == "dispose")
            disposeCount += 1
        }
        texture.dispose()
        #expect(disposeCount == 1)
    }

    @Test("onUpdate callback storage")
    func onUpdateCallback() {
        let texture = Texture()
        var received: Texture?
        texture.onUpdate = { updated in received = updated }
        texture.onUpdate?(texture)
        #expect(received === texture)
    }
}
