import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeTextures

@MainActor
@Suite("Data3DTexture")
struct Data3DTextureTests {
    @Test("Extending")
    func extending() {
        let object = Data3DTexture()
        let base: Texture = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = Data3DTexture()
        #expect(object.width == 1)
        #expect(object.height == 1)
        #expect(object.depth == 1)
    }

    @Test("isData3DTexture")
    func isData3DTexture() {
        let object = Data3DTexture()
        #expect(object.isData3DTexture)
        #expect(object.isTexture)
    }

    @Test("defaults")
    func defaults() {
        let texture = Data3DTexture()
        #expect(texture.mapping == UVMapping)
        #expect(texture.wrapS == ClampToEdgeWrapping)
        #expect(texture.wrapT == ClampToEdgeWrapping)
        #expect(texture.wrapR == ClampToEdgeWrapping)
        #expect(texture.magFilter == NearestFilter)
        #expect(texture.minFilter == NearestFilter)
        #expect(!texture.generateMipmaps)
        #expect(!texture.flipY)
        #expect(texture.unpackAlignment == 1)
        #expect(!texture.isArrayTexture)
        if case .typedArray(let data, let width, let height, let depth) = texture.image {
            #expect(data == nil)
            #expect(width == 1)
            #expect(height == 1)
            #expect(depth == 1)
        } else {
            Issue.record("Data3DTexture image should be a typed array source")
        }
    }

    @Test("copy and clone")
    func copyAndClone() {
        let data = TypedArray.uint8([0, 1, 2, 3])
        let texture = Data3DTexture(data, 2, 2, 4)
        texture.wrapR = MirroredRepeatWrapping
        texture.mapping = CubeReflectionMapping

        #expect(texture.width == 2)
        #expect(texture.height == 2)
        #expect(texture.depth == 4)
        #expect(!texture.isArrayTexture)

        let clone: Data3DTexture = texture.clone()
        #expect(clone !== texture)
        #expect(clone.isData3DTexture)
        #expect(clone.wrapR == MirroredRepeatWrapping)
        #expect(clone.mapping == CubeReflectionMapping)
        #expect(clone.depth == 4)
        #expect(clone.source === texture.source)
        if case .typedArray(let stored, _, _, _) = clone.image {
            #expect(stored == data)
        } else {
            Issue.record("Data3DTexture clone should keep its image")
        }
    }

    @Test("needsUpdate and dispose events")
    func needsUpdateAndDispose() {
        let texture = Data3DTexture()
        var disposeCount = 0
        texture.addEventListener("dispose") { _ in disposeCount += 1 }
        texture.needsUpdate = true
        #expect(texture.version == 1)
        #expect(texture.source.version == 1)
        texture.dispose()
        #expect(disposeCount == 1)
    }
}
