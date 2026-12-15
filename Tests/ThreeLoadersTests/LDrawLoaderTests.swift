import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMaterials
import ThreeMath
import ThreeObjects

private let ldrawFixture = """
    0 !LDRAW_ORG Model
    0 !CATEGORY Test
    0 !KEYWORDS one, two
    0 Author: Test Author
    0 !COLOUR CustomRed CODE 25 VALUE #FF0000 EDGE #000000
    0 STEP
    1 16 0 0 0 1 0 0 0 1 0 0 0 1 box.dat
    1 16 10 0 0 1 0 0 0 1 0 0 0 1 prism.dat
    0 FILE box.dat
    0 !LDRAW_ORG Part
    0 BFC CERTIFY CCW
    3 25 0 0 0 1 0 0 0 1 0
    3 16 0 0 0 1 0 0 0 1 0
    2 24 0 0 0 1 0 0
    0 FILE prism.dat
    0 !LDRAW_ORG Primitive
    0 BFC CERTIFY CCW
    4 16 0 0 0 1 0 0 1 1 0 0 1 0
    2 24 0 0 0 1 0 0
    5 24 0 0 0 0 1 0 0 0 0 0 2 0
    """

@MainActor
@Suite("LDrawLoader")
struct LDrawLoaderTests {
    @Test("Extending")
    func extending() {
        let object = LDrawLoader()
        let base: Loader = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let loader = LDrawLoader()
        #expect(loader.priority == "auto")
        #expect(loader.path == "")
        #expect(loader.smoothNormals == true)
        #expect(loader.partsLibraryPath == "")
        #expect(loader.materials.isEmpty)
        #expect(loader.materialLibrary.isEmpty)
    }

    @Test("parse model, parts, primitives, colors, lines, and metadata")
    func parseModel() throws {
        let loader = LDrawLoader()
        let group = try loader.parse(ldrawFixture)

        #expect(group.userData["fileName"] as? String == "")
        #expect(group.userData["author"] as? String == "Test Author")
        #expect(group.userData["category"] as? String == "Test")
        #expect(group.userData["keywords"] as? [String] == ["one", "two"])
        #expect(group.userData["type"] as? String == "Model")
        #expect(group.userData["numBuildingSteps"] as? Int == 1)
        #expect(group.children.count == 4)

        let partGroup = try #require(group.children[0] as? Group)
        #expect(partGroup.userData["fileName"] as? String == "box.dat")
        #expect(partGroup.userData["type"] as? String == "Part")
        #expect(partGroup.userData["startingBuildingStep"] as? Bool == true)
        #expect(partGroup.userData["buildingStep"] as? Int == 1)
        #expect(partGroup.children.count == 2)

        let partMesh = try #require(partGroup.children[0] as? Mesh)
        #expect(partMesh.geometry.groups.count == 2)
        let partMaterials = try #require(partMesh.materialArray)
        #expect(partMaterials.count == 2)
        var mainColor = Color()
        mainColor.setStyle("#FF8080", SRGBColorSpace)
        var red = Color()
        red.setStyle("#FF0000", SRGBColorSpace)
        #expect((partMaterials[0] as? MeshStandardMaterial)?.name == "Main_Colour")
        #expect((partMaterials[0] as? MeshStandardMaterial)?.color == mainColor)
        #expect((partMaterials[1] as? MeshStandardMaterial)?.name == "CustomRed")
        #expect((partMaterials[1] as? MeshStandardMaterial)?.color == red)
        #expect(partMesh.geometry.getAttribute("position")?.count == 6)

        let partLine = try #require(partGroup.children[1] as? LineSegments)
        #expect(partLine.geometry.getAttribute("position")?.count == 2)
        let partLineMaterial = try #require(partLine.material as? LineBasicMaterial)
        #expect(partLineMaterial.name == "Edge_Colour - Edge")

        let rootMesh = try #require(group.children[1] as? Mesh)
        #expect(rootMesh.geometry.getAttribute("position")?.count == 6)
        let rootPositions = (rootMesh.geometry.getAttribute("position") as? BufferAttribute)?.array.toArray() ?? []
        #expect(abs(rootPositions[0] - 10) < 0.0001)
        #expect(abs(rootPositions[1]) < 0.0001)
        let rootMaterial = try #require(rootMesh.material as? MeshStandardMaterial)
        #expect(rootMaterial.name == "Main_Colour")

        let rootLine = try #require(group.children[2] as? LineSegments)
        #expect(rootLine.userData["isConditionalLine"] as? Bool != true)
        let rootLinePositions = (rootLine.geometry.getAttribute("position") as? BufferAttribute)?.array.toArray() ?? []
        #expect(abs(rootLinePositions[0] - 10) < 0.0001)
        #expect(rootLine.geometry.getAttribute("control0") == nil)

        let conditional = try #require(group.children[3] as? LineSegments)
        #expect(conditional.userData["isConditionalLine"] as? Bool == true)
        #expect(conditional.geometry.getAttribute("control0")?.count == 2)
        #expect(conditional.geometry.getAttribute("control1")?.count == 2)
        let directions = (conditional.geometry.getAttribute("direction") as? BufferAttribute)?.array.toArray() ?? []
        #expect(abs(directions[0]) < 0.0001)
        #expect(abs(directions[1] - 1) < 0.0001)
        #expect(abs(directions[2]) < 0.0001)
    }

    @Test("BFC winding and double-sided faces")
    func bfcAndDoubleSided() throws {
        let certified = try LDrawLoader().parse("0 BFC CERTIFY CW\n3 16 0 0 0 1 0 0 0 1 0")
        let mesh = try #require(certified.children[0] as? Mesh)
        let positions = (mesh.geometry.getAttribute("position") as? BufferAttribute)?.array.toArray() ?? []
        #expect(abs(positions[0]) < 0.0001)
        #expect(abs(positions[1] - 1) < 0.0001)
        #expect(abs(positions[2]) < 0.0001)
        let normals = (mesh.geometry.getAttribute("normal") as? BufferAttribute)?.array.toArray() ?? []
        #expect(abs(normals[2] + 1) < 0.0001)

        let uncertified = try LDrawLoader().parse("3 16 0 0 0 1 0 0 0 1 0")
        let doubleMesh = try #require(uncertified.children[0] as? Mesh)
        #expect(doubleMesh.geometry.getAttribute("position")?.count == 6)
        let doubleNormals = (doubleMesh.geometry.getAttribute("normal") as? BufferAttribute)?.array.toArray() ?? []
        #expect(doubleNormals.count == 18)
        #expect(abs(doubleNormals[2] - 1) < 0.0001)
        #expect(abs(doubleNormals[11] + 1) < 0.0001)
    }

    @Test("materials and color directives")
    func materials() throws {
        let loader = LDrawLoader()
        _ = loader.addDefaultMaterials()
        let main = try #require(loader.getMaterial("16") as? MeshStandardMaterial)
        #expect(main.name == "Main_Colour")
        #expect(main.polygonOffset == true)
        #expect(abs(main.roughness - 0.3) < 0.0001)
        #expect(main.metalness == 0)
        var expectedMain = Color()
        expectedMain.setStyle("#FF8080", SRGBColorSpace)
        #expect(main.color == expectedMain)
        let edge = try #require(loader.getMaterial("24") as? MeshStandardMaterial)
        #expect(edge.name == "Edge_Colour")
        let edgeMaterial = try #require(main.userData["edgeMaterial"] as? LineBasicMaterial)
        #expect(edgeMaterial.name == "Main_Colour - Edge")
        #expect(edgeMaterial.polygonOffset == true)

        let direct = try #require(loader.getMaterial("0x2FF0000"))
        #expect((direct as? MeshStandardMaterial)?.name == "Direct_Color_FF0000")
        #expect(direct.userData["code"] as? String == "-1")
        var expectedRed = Color()
        expectedRed.setStyle("#FF0000", SRGBColorSpace)
        #expect((direct as? MeshStandardMaterial)?.color == expectedRed)
        #expect(loader.getMaterial("999") === loader.missingColorMaterial)

        let custom = MeshStandardMaterial()
        _ = loader.addMaterial(custom, "Custom", "99")
        #expect(loader.getMaterial("99") === custom)
        #expect(custom.name == "Custom")
        #expect(custom.userData["code"] as? String == "99")
        _ = loader.addMaterial(MeshStandardMaterial(), "Duplicate", "99")
        #expect(loader.getMaterial("99") === custom)
        #expect(loader.materials.contains(where: { $0 === custom }))

        _ = loader.setMaterials([custom])
        #expect(loader.getMaterial("99") === custom)
        #expect(loader.materials.count == 1)
        #expect(loader.getMaterial("16") === loader.missingColorMaterial)
        _ = loader.clearMaterials()
        #expect(loader.materials.isEmpty)
        #expect(loader.materialLibrary.isEmpty)
    }

    @Test("preloadMaterials adds colors")
    func preloadMaterials() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let config =
            "0 !COLOUR TestBlue CODE 77 VALUE #0000FF EDGE #000000 ALPHA 128\n0 !COLOUR TestGreen CODE 78 VALUE #00FF00 EDGE #003300\n"
        let url = try writeTemporaryFile(name: "colors.ldconfig", data: Data(config.utf8), in: directory)
        let loader = LDrawLoader()
        try await loader.preloadMaterials(url.path)
        let blue = try #require(loader.getMaterial("77") as? MeshStandardMaterial)
        #expect(blue.name == "TestBlue")
        #expect(blue.transparent == true)
        #expect(abs(blue.opacity - CGFloat(128) / 255) < 0.001)
        let blueEdge = try #require(blue.userData["edgeMaterial"] as? LineBasicMaterial)
        #expect(blueEdge.name == "TestBlue - Edge")
        let green = try #require(loader.getMaterial("78") as? MeshStandardMaterial)
        #expect(green.name == "TestGreen")
        #expect(green.transparent == false)
        #expect(abs(green.opacity - 1) < 0.0001)
    }

    @Test("fileMap remaps subobjects")
    func fileMapRemap() throws {
        let loader = LDrawLoader()
        _ = loader.setFileMap(["box.dat": "mapped.dat"])
        let text = """
            0 !LDRAW_ORG Model
            1 16 0 0 0 1 0 0 0 1 0 0 0 1 box.dat
            0 FILE mapped.dat
            0 !LDRAW_ORG Part
            3 16 0 0 0 1 0 0 0 1 0
            """
        let group = try loader.parse(text)
        let part = try #require(group.children.first as? Group)
        #expect(part.userData["fileName"] as? String == "mapped.dat")
        #expect(part.children.count == 1)
    }

    @Test("load asynchronously with external parts")
    func loadExternalParts() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let main = "0 !LDRAW_ORG Model\n1 16 0 0 0 1 0 0 0 1 0 0 0 1 external.dat\n"
        let part = "0 !LDRAW_ORG Part\n3 16 0 0 0 1 0 0 0 1 0\n"
        _ = try writeTemporaryFile(name: "external.dat", data: Data(part.utf8), in: directory)
        let url = try writeTemporaryFile(name: "model.ldr", data: Data(main.utf8), in: directory)
        let loader = LDrawLoader()
        _ = loader.setPartsLibraryPath(directory.path + "/")
        let loaded = try await loader.loadAsync(url.path) as? Group
        #expect(loaded?.children.count == 1)
        let child = try #require(loaded?.children.first as? Group)
        #expect(child.userData["fileName"] as? String == "external.dat")
        #expect(child.children.count == 1)
    }

    @Test("load embedded file asynchronously and base entry point")
    func loadEmbedded() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "model.ldr", data: Data(ldrawFixture.utf8), in: directory)
        let loader = LDrawLoader()
        let group = try await loader.loadAsync(url.path) as? Group
        #expect(group?.children.count == 4)
        let parsed = LDrawLoader().parse(ldrawFixture as Any) as? Group
        #expect(parsed?.children.count == 4)
    }

    @Test("malformed input throws")
    func malformedInput() throws {
        #expect(throws: LoaderError.self) {
            _ = try LDrawLoader().parse("9 16 0 0 0")
        }
        #expect(throws: LoaderError.self) {
            _ = try LDrawLoader().parse("3 16 0 0 0 1 0 0")
        }
        #expect(throws: LoaderError.self) {
            _ = try LDrawLoader().parse("0 !COLOUR Bad CODE 30 VALUE #XYZ")
        }
        #expect(throws: LoaderError.self) {
            _ = try LDrawLoader().parse("1 16 0 0 0 1 0 0 0 1 0 0 0 1 missing.dat")
        }
        let cyclic = """
            0 !LDRAW_ORG Model
            1 16 0 0 0 1 0 0 0 1 0 0 0 1 loop.dat
            0 FILE loop.dat
            0 !LDRAW_ORG Part
            1 16 0 0 0 1 0 0 0 1 0 0 0 1 loop.dat
            3 16 0 0 0 1 0 0 0 1 0
            """
        #expect(throws: LoaderError.self) {
            _ = try LDrawLoader().parse(cyclic)
        }
    }
}
