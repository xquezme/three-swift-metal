import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeTextures

@MainActor
@Suite("DepthTexture")
struct DepthTextureTests {
    @Test("Extending")
    func extending() {
        let object = DepthTexture()
        let base: Texture = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = DepthTexture()
        #expect(object.width == 0)
        #expect(object.height == 0)
        #expect(object.depth == 1)
    }

    @Test("isDepthTexture")
    func isDepthTexture() {
        let object = DepthTexture()
        #expect(object.isDepthTexture)
        #expect(object.isTexture)
    }

    @Test("defaults")
    func defaults() {
        let texture = DepthTexture()
        #expect(texture.mapping == UVMapping)
        #expect(texture.wrapS == ClampToEdgeWrapping)
        #expect(texture.wrapT == ClampToEdgeWrapping)
        #expect(texture.magFilter == NearestFilter)
        #expect(texture.minFilter == NearestFilter)
        #expect(texture.format == DepthFormat)
        #expect(texture.type == UnsignedIntType)
        #expect(texture.colorSpace == NoColorSpace)
        #expect(texture.anisotropy == 1)
        #expect(!texture.flipY)
        #expect(!texture.generateMipmaps)
        #expect(texture.compareFunction == nil)
        #expect(!texture.isArrayTexture)
    }

    @Test("constructor arguments")
    func constructorArguments() {
        let texture = DepthTexture(16, 8)
        #expect(texture.width == 16)
        #expect(texture.height == 8)
        #expect(texture.depth == 1)
        #expect(texture.format == DepthFormat)
        #expect(texture.type == UnsignedIntType)
        #expect(texture.magFilter == NearestFilter)
        #expect(texture.minFilter == NearestFilter)
        if case .dimensions(let dimensions) = texture.image {
            #expect(dimensions == ImageDimensions(width: 16, height: 8, depth: 1))
        } else {
            Issue.record("DepthTexture image should be dimensions")
        }

        let stencil = DepthTexture(
            4,
            4,
            FloatType,
            CubeReflectionMapping,
            RepeatWrapping,
            RepeatWrapping,
            LinearFilter,
            LinearFilter,
            4,
            DepthStencilFormat,
            2,
        )
        #expect(stencil.width == 4)
        #expect(stencil.height == 4)
        #expect(stencil.depth == 2)
        #expect(stencil.format == DepthStencilFormat)
        #expect(stencil.type == FloatType)
        #expect(stencil.mapping == CubeReflectionMapping)
        #expect(stencil.wrapS == RepeatWrapping)
        #expect(stencil.wrapT == RepeatWrapping)
        #expect(stencil.magFilter == LinearFilter)
        #expect(stencil.minFilter == LinearFilter)
        #expect(stencil.anisotropy == 4)
    }

    @Test("compare function constants")
    func compareFunctionConstants() {
        #expect(NeverCompare.rawValue == 512)
        #expect(LessCompare.rawValue == 513)
        #expect(EqualCompare.rawValue == 514)
        #expect(LessEqualCompare.rawValue == 515)
        #expect(GreaterCompare.rawValue == 516)
        #expect(NotEqualCompare.rawValue == 517)
        #expect(GreaterEqualCompare.rawValue == 518)
        #expect(AlwaysCompare.rawValue == 519)
    }

    @Test("copy and clone")
    func copyAndClone() {
        let texture = DepthTexture(32, 16)
        texture.name = "depth"
        texture.compareFunction = LessEqualCompare

        let clone: DepthTexture = texture.clone()
        #expect(clone !== texture)
        #expect(clone.isDepthTexture)
        #expect(clone.name == "depth")
        #expect(clone.width == 32)
        #expect(clone.height == 16)
        #expect(clone.depth == 1)
        #expect(clone.format == DepthFormat)
        #expect(clone.compareFunction == LessEqualCompare)
        #expect(clone.source !== texture.source)
        if case .dimensions(let dimensions) = clone.image {
            #expect(dimensions == ImageDimensions(width: 32, height: 16, depth: 1))
        } else {
            Issue.record("DepthTexture clone image should be dimensions")
        }
    }

    @Test("needsUpdate and dispose events")
    func needsUpdateAndDispose() {
        let texture = DepthTexture()
        var disposeCount = 0
        texture.addEventListener("dispose") { _ in disposeCount += 1 }
        texture.needsUpdate = true
        #expect(texture.version == 1)
        #expect(texture.source.version == 1)
        texture.dispose()
        #expect(disposeCount == 1)
    }
}
