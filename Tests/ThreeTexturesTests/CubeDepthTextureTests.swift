import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeTextures

@MainActor
@Suite("CubeDepthTexture")
struct CubeDepthTextureTests {
    @Test("Extending")
    func extending() {
        let object = CubeDepthTexture()
        let base: DepthTexture = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = CubeDepthTexture()
        #expect(object.images.count == 6)
        #expect(object.width == 0)
        #expect(object.height == 0)
    }

    @Test("flags")
    func flags() {
        let object = CubeDepthTexture(16)
        #expect(object.isCubeDepthTexture)
        #expect(object.isCubeTexture)
        #expect(object.isDepthTexture)
        #expect(object.isTexture)
    }

    @Test("defaults and images")
    func defaultsAndImages() {
        let texture = CubeDepthTexture(64)
        #expect(texture.width == 64)
        #expect(texture.height == 64)
        #expect(texture.depth == 1)
        #expect(texture.mapping == CubeReflectionMapping)
        #expect(texture.format == DepthFormat)
        #expect(texture.type == UnsignedIntType)
        #expect(texture.magFilter == NearestFilter)
        #expect(texture.minFilter == NearestFilter)
        #expect(!texture.flipY)
        #expect(!texture.generateMipmaps)
        #expect(texture.compareFunction == nil)
        #expect(texture.images.count == 6)
        for face in texture.images {
            #expect(face.size == ImageDimensions(width: 64, height: 64, depth: 1))
        }
        if case .images(let stored) = texture.image {
            #expect(stored.count == 6)
        } else {
            Issue.record("CubeDepthTexture image should be an image list")
        }
    }

    @Test("constructor arguments")
    func constructorArguments() {
        let texture = CubeDepthTexture(
            8,
            FloatType,
            CubeRefractionMapping,
            RepeatWrapping,
            MirroredRepeatWrapping,
            LinearFilter,
            LinearFilter,
            4,
            DepthStencilFormat,
        )
        #expect(texture.width == 8)
        #expect(texture.height == 8)
        #expect(texture.type == FloatType)
        #expect(texture.mapping == CubeRefractionMapping)
        #expect(texture.wrapS == RepeatWrapping)
        #expect(texture.wrapT == MirroredRepeatWrapping)
        #expect(texture.magFilter == LinearFilter)
        #expect(texture.minFilter == LinearFilter)
        #expect(texture.anisotropy == 4)
        #expect(texture.format == DepthStencilFormat)
    }

    @Test("copy and clone")
    func copyAndClone() {
        let texture = CubeDepthTexture(32)
        texture.compareFunction = GreaterEqualCompare
        texture.images = [ImageSource.dimensions(ImageDimensions(width: 32, height: 32, depth: 1))]

        let clone: CubeDepthTexture = texture.clone()
        #expect(clone !== texture)
        #expect(clone.isCubeDepthTexture)
        #expect(clone.isCubeTexture)
        #expect(clone.images.count == 1)
        #expect(clone.compareFunction == GreaterEqualCompare)
        #expect(clone.width == 32)
        #expect(clone.source !== texture.source)
    }
}
