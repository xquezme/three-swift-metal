import Testing
import ThreeCore
import ThreeLoaders
import ThreeMath
import ThreeTextures

@MainActor
@Suite("LUT Loaders")
struct LUTLoaderTests {
    @Test("Parses Cube LUT text")
    func cubeParse() throws {
        let input = """
            TITLE "Test Cube"
            LUT_3D_SIZE 2
            DOMAIN_MIN 0 0 0
            DOMAIN_MAX 1 1 1
            0 0 0
            1 0 0
            0 1 0
            1 1 0
            0 0 1
            1 0 1
            0 1 1
            1 1 1
            """
        let result = try LUTCubeLoader().parse(input)
        #expect(result.title == "Test Cube")
        #expect(result.size == 2)
        #expect(result.domainMin == Vector3(0, 0, 0))
        #expect(result.domainMax == Vector3(1, 1, 1))
        #expect(result.texture3D.image?.size.width == 2)
        #expect(result.texture3D.image?.size.depth == 2)
    }

    @Test("Parses 3DL LUT text")
    func threedlParse() throws {
        let input = """
            0 1
            1 1 1
            0 1 1
            1 0 1
            0 0 1
            1 1 0
            0 1 0
            1 0 0
            0 0 0
            """
        let result = try LUT3dlLoader().parse(input)
        #expect(result.size == 2)
        #expect(result.texture3D.image?.size.width == 2)
        #expect(result.texture3D.image?.size.height == 2)
        #expect(result.texture3D.image?.size.depth == 2)
    }

    @Test("Rejects invalid LUT input")
    func errors() {
        #expect(throws: Error.self) {
            _ = try LUTCubeLoader().parse("TITLE \"Missing Size\"")
        }
        #expect(throws: Error.self) {
            _ = try LUT3dlLoader().parse("no grid")
        }
    }
}
