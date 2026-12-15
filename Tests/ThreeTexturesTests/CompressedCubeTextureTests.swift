import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeTextures

@MainActor
@Suite("CompressedCubeTexture")
struct CompressedCubeTextureTests {
    @Test("Extending")
    func extending() {
        let object = CompressedCubeTexture()
        let base: CompressedTexture = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = CompressedCubeTexture()
        #expect(object.width == 0)
        #expect(object.height == 0)
    }

    @Test("flags")
    func flags() {
        let object = CompressedCubeTexture()
        #expect(object.isCompressedCubeTexture)
        #expect(object.isCompressedTexture)
        #expect(object.isCubeTexture)
        #expect(object.isTexture)
    }

    @Test("faces and dimensions")
    func facesAndDimensions() {
        let mipmap = TextureMipmap(data: TypedArray.uint8([1, 2, 3, 4]), width: 8, height: 8)
        let faces = (0..<6).map { _ in
            CompressedTexture([mipmap], 8, 8, RedFormat, HalfFloatType)
        }
        let texture = CompressedCubeTexture(faces, RedFormat, HalfFloatType)
        #expect(texture.width == 8)
        #expect(texture.height == 8)
        #expect(texture.depth == 0)
        #expect(texture.mapping == CubeReflectionMapping)
        #expect(texture.format == RedFormat)
        #expect(texture.type == HalfFloatType)
        #expect(!texture.flipY)
        #expect(!texture.generateMipmaps)
        #expect(texture.faces.count == 6)
        #expect(texture.faces[0] === faces[0])
        if case .compressedCube(let stored) = texture.image {
            #expect(stored.count == 6)
        } else {
            Issue.record("CompressedCubeTexture image should be compressed cube faces")
        }
    }

    @Test("copy and clone")
    func copyAndClone() {
        let face = CompressedTexture([], 16, 16)
        let texture = CompressedCubeTexture([face, face, face, face, face, face])
        texture.name = "compressed-cube"

        let clone: CompressedCubeTexture = texture.clone()
        #expect(clone !== texture)
        #expect(clone.isCompressedCubeTexture)
        #expect(clone.isCubeTexture)
        #expect(clone.name == "compressed-cube")
        #expect(clone.width == 16)
        #expect(clone.faces.count == 6)
        #expect(clone.source === texture.source)
    }
}
