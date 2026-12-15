import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeTextures

@MainActor
@Suite("ExternalTexture")
struct ExternalTextureTests {
    @Test("Extending")
    func extending() {
        let object = ExternalTexture()
        let base: Texture = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = ExternalTexture()
        #expect(object.sourceTexture == nil)
        #expect(object.image == nil)
    }

    @Test("isExternalTexture")
    func isExternalTexture() {
        let object = ExternalTexture()
        #expect(object.isExternalTexture)
        #expect(object.isTexture)
    }

    @Test("copy and clone")
    func copyAndClone() {
        let texture = ExternalTexture()
        texture.name = "external"
        let clone: ExternalTexture = texture.clone()
        #expect(clone !== texture)
        #expect(clone.isExternalTexture)
        #expect(clone.name == "external")
        #expect(clone.sourceTexture == nil)
        #expect(clone.source === texture.source)
    }
}
