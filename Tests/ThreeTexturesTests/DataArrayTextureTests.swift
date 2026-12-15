import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeTextures

@MainActor
@Suite("DataArrayTexture")
struct DataArrayTextureTests {
    @Test("Extending")
    func extending() {
        let object = DataArrayTexture()
        let base: Texture = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = DataArrayTexture()
        #expect(object.width == 1)
        #expect(object.height == 1)
        #expect(object.depth == 1)
    }

    @Test("isDataArrayTexture")
    func isDataArrayTexture() {
        let object = DataArrayTexture()
        #expect(object.isDataArrayTexture)
        #expect(object.isTexture)
    }

    @Test("defaults")
    func defaults() {
        let texture = DataArrayTexture()
        #expect(texture.mapping == UVMapping)
        #expect(texture.wrapS == ClampToEdgeWrapping)
        #expect(texture.wrapT == ClampToEdgeWrapping)
        #expect(texture.wrapR == ClampToEdgeWrapping)
        #expect(texture.magFilter == NearestFilter)
        #expect(texture.minFilter == NearestFilter)
        #expect(!texture.generateMipmaps)
        #expect(!texture.flipY)
        #expect(texture.unpackAlignment == 1)
        #expect(texture.layerUpdates.isEmpty)
        #expect(!texture.isArrayTexture)
    }

    @Test("constructor and layer updates")
    func constructorAndLayerUpdates() {
        let data = TypedArray.uint8([1, 2, 3, 4, 5, 6, 7, 8])
        let texture = DataArrayTexture(data, 2, 2, 2)
        #expect(texture.width == 2)
        #expect(texture.height == 2)
        #expect(texture.depth == 2)
        #expect(!texture.isArrayTexture)
        #expect(texture.wrapR == ClampToEdgeWrapping)

        texture.addLayerUpdate(3)
        texture.addLayerUpdate(1)
        texture.addLayerUpdate(3)
        #expect(texture.layerUpdates == [1, 3])
        texture.clearLayerUpdates()
        #expect(texture.layerUpdates.isEmpty)
    }

    @Test("copy and clone")
    func copyAndClone() {
        let texture = DataArrayTexture(TypedArray.uint8([1, 2, 3, 4]), 2, 2, 4)
        texture.wrapR = RepeatWrapping
        texture.mapping = CubeRefractionMapping
        texture.addLayerUpdate(2)

        let clone: DataArrayTexture = texture.clone()
        #expect(clone !== texture)
        #expect(clone.isDataArrayTexture)
        #expect(!clone.isArrayTexture)
        #expect(clone.wrapR == RepeatWrapping)
        #expect(clone.mapping == CubeRefractionMapping)
        #expect(clone.depth == 4)
        #expect(clone.layerUpdates.isEmpty)
        #expect(clone.source === texture.source)
    }

    @Test("needsUpdate and dispose events")
    func needsUpdateAndDispose() {
        let texture = DataArrayTexture()
        var disposeCount = 0
        texture.addEventListener("dispose") { _ in disposeCount += 1 }
        texture.needsUpdate = true
        #expect(texture.version == 1)
        #expect(texture.source.version == 1)
        texture.dispose()
        #expect(disposeCount == 1)
    }
}
