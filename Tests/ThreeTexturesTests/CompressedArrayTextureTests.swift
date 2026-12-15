import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeTextures

@MainActor
@Suite("CompressedArrayTexture")
struct CompressedArrayTextureTests {
    @Test("Extending")
    func extending() {
        let object = CompressedArrayTexture()
        let base: CompressedTexture = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = CompressedArrayTexture()
        #expect(object.width == 0)
        #expect(object.height == 0)
        #expect(object.depth == 0)
    }

    @Test("isCompressedArrayTexture")
    func isCompressedArrayTexture() {
        let object = CompressedArrayTexture()
        #expect(object.isCompressedArrayTexture)
        #expect(object.isCompressedTexture)
        #expect(object.isTexture)
    }

    @Test("defaults")
    func defaults() {
        let texture = CompressedArrayTexture()
        #expect(texture.wrapR == ClampToEdgeWrapping)
        #expect(texture.layerUpdates.isEmpty)
        #expect(!texture.flipY)
        #expect(!texture.generateMipmaps)
        #expect(!texture.isArrayTexture)
    }

    @Test("constructor and layer updates")
    func constructorAndLayerUpdates() {
        let mipmaps = [TextureMipmap(data: TypedArray.uint8([1, 2, 3, 4]), width: 4, height: 4)]
        let texture = CompressedArrayTexture(mipmaps, 4, 4, 8, RedFormat, HalfFloatType)
        #expect(texture.width == 4)
        #expect(texture.height == 4)
        #expect(texture.depth == 8)
        #expect(texture.format == RedFormat)
        #expect(texture.type == HalfFloatType)
        #expect(texture.mipmaps == mipmaps)
        if case .dimensions(let dimensions) = texture.image {
            #expect(dimensions == ImageDimensions(width: 4, height: 4, depth: 8))
        } else {
            Issue.record("CompressedArrayTexture image should be dimensions")
        }

        texture.addLayerUpdate(5)
        texture.addLayerUpdate(2)
        texture.addLayerUpdate(5)
        #expect(texture.layerUpdates == [2, 5])
        texture.clearLayerUpdates()
        #expect(texture.layerUpdates.isEmpty)
    }

    @Test("copy and clone")
    func copyAndClone() {
        let texture = CompressedArrayTexture([], 4, 4, 4)
        texture.wrapR = RepeatWrapping
        texture.addLayerUpdate(1)

        let clone: CompressedArrayTexture = texture.clone()
        #expect(clone !== texture)
        #expect(clone.isCompressedArrayTexture)
        #expect(clone.wrapR == RepeatWrapping)
        #expect(clone.depth == 4)
        #expect(clone.layerUpdates.isEmpty)
        #expect(clone.source === texture.source)
    }
}
