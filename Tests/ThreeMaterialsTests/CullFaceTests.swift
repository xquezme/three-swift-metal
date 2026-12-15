import Testing

@testable import ThreeMaterials

@Suite("CullFace")
struct CullFaceTests {
    @Test("cull face constants")
    func cullFaceConstants() {
        #expect(CullFaceNone == 0)
        #expect(CullFaceBack == 1)
        #expect(CullFaceFront == 2)
        #expect(CullFaceFrontBack == 3)
        #expect(CullFace.none.rawValue == 0)
        #expect(CullFace.back.rawValue == 1)
        #expect(CullFace.front.rawValue == 2)
        #expect(CullFace.frontBack.rawValue == 3)
    }
}
