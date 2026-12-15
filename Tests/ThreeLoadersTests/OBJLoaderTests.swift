import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMaterials
import ThreeMath
import ThreeObjects

private let objFixture = """
    mtllib materials.mtl
    g Body
    s 1
    v 0 0 0
    v 1 0 0
    v 1 1 0
    v 0 1 0
    vt 0 0
    vt 1 0
    vt 1 1
    vt 0 1
    vn 0 0 1
    usemtl Base
    f 1/1/1 2/2/1 3/3/1 4/4/1
    usemtl Second
    f -4/-4/-1 -3/-3/-1 -2/-2/-1
    s off
    o LineObject
    usemtl LineFactory
    l 1/1 2/2
    o PointObject
    usemtl PointFactory
    p 1 3
    """

private let coloredPointFixture = """
    v 0 0 0 1 0 0
    v 1 0 0 0 1 0
    v 0 1 0 0 0 1
    f 1 2 3
    """

private let computedNormalFixture = """
    v 0 0 0
    v 1 0 0
    v 0 1 0
    f 1 2 3
    """

private let pointCloudFixture = """
    v 0 0 0
    v 1 2 3
    """

private let unusedMaterialFixture = """
    v 0 0 0
    v 1 0 0
    v 0 1 0
    usemtl Used
    f 1 2 3
    usemtl Unused
    """

@MainActor
@Suite("OBJLoader")
struct OBJLoaderTests {
    @Test("Extending")
    func extending() {
        let object = OBJLoader()
        let base: Loader = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = OBJLoader()
        #expect(object.priority == "auto")
        #expect(object.path == "")
        #expect(object.materials == nil)
    }

    @Test("parse geometry, groups, and object types")
    func parseFixture() throws {
        let loader = OBJLoader()
        let group = loader.parse(objFixture)
        #expect(group.materialLibraries == ["materials.mtl"])
        #expect(group.children.count == 3)

        let mesh = try #require(group.children[0] as? Mesh)
        #expect(mesh.name == "Body")
        #expect(mesh.geometry.index == nil)
        let positions = mesh.geometry.getAttribute("position") as? BufferAttribute
        let normals = mesh.geometry.getAttribute("normal") as? BufferAttribute
        let uvs = mesh.geometry.getAttribute("uv") as? BufferAttribute
        #expect(positions?.count == 9)
        #expect(
            positions?.array.toArray() == [
                0, 0, 0, 1, 0, 0, 1, 1, 0,
                0, 0, 0, 1, 1, 0, 0, 1, 0,
                0, 0, 0, 1, 0, 0, 1, 1, 0,
            ]
        )
        #expect(normals?.count == 9)
        #expect(
            normals?.array.toArray() == [
                0, 0, 1, 0, 0, 1, 0, 0, 1,
                0, 0, 1, 0, 0, 1, 0, 0, 1,
                0, 0, 1, 0, 0, 1, 0, 0, 1,
            ]
        )
        #expect(uvs?.count == 9)
        #expect(
            uvs?.array.toArray() == [
                0, 0, 1, 0, 1, 1,
                0, 0, 1, 1, 0, 1,
                0, 0, 1, 0, 1, 1,
            ]
        )
        #expect(mesh.geometry.groups.count == 2)
        #expect(mesh.geometry.groups[0].start == 0)
        #expect(mesh.geometry.groups[0].count == 6)
        #expect(mesh.geometry.groups[0].materialIndex == 0)
        #expect(mesh.geometry.groups[1].start == 6)
        #expect(mesh.geometry.groups[1].count == 3)
        #expect(mesh.geometry.groups[1].materialIndex == 1)

        let materials = try #require(mesh.materialArray)
        #expect(materials.count == 2)
        let base = try #require(materials[0] as? MeshPhongMaterial)
        let second = try #require(materials[1] as? MeshPhongMaterial)
        #expect(base.name == "Base")
        #expect(second.name == "Second")
        #expect(base.flatShading == false)
        #expect(second.flatShading == true)
        #expect(base.vertexColors == false)

        let line = try #require(group.children[1] as? LineSegments)
        #expect(line.name == "LineObject")
        let linePositions = line.geometry.getAttribute("position") as? BufferAttribute
        #expect(linePositions?.count == 2)
        #expect(linePositions?.array.toArray() == [0, 0, 0, 1, 0, 0])
        #expect(line.geometry.getAttribute("uv") == nil)
        let lineMaterial = try #require(line.material as? LineBasicMaterial)
        #expect(lineMaterial.name == "LineFactory")

        let points = try #require(group.children[2] as? Points)
        #expect(points.name == "PointObject")
        let pointPositions = points.geometry.getAttribute("position") as? BufferAttribute
        #expect(pointPositions?.count == 2)
        #expect(pointPositions?.array.toArray() == [0, 0, 0, 1, 1, 0])
        let pointMaterial = try #require(points.material as? PointsMaterial)
        #expect(pointMaterial.name == "PointFactory")
        #expect(pointMaterial.size == 1)
        #expect(pointMaterial.sizeAttenuation == false)
    }

    @Test("parse with material creator")
    func parseWithMaterials() throws {
        let creator = MaterialCreator(baseUrl: "", options: .init())
        creator.setMaterials([
            "Base": ["kd": [CGFloat(1), 0, 0]],
            "Second": ["kd": [CGFloat(0), 1, 0], "map_kd": "base.png"],
            "LineFactory": ["kd": [CGFloat(0), 0, 1]],
            "PointFactory": ["kd": [CGFloat(1), 1, 0]],
        ])
        let loader = OBJLoader()
        #expect(loader.setMaterials(creator) === loader)
        let group = loader.parse(objFixture)

        let mesh = try #require(group.children[0] as? Mesh)
        let materials = try #require(mesh.materialArray)
        #expect(materials.count == 2)
        #expect(materials[0] === creator.create("Base"))
        #expect(materials[1] === creator.create("Second"))

        let line = try #require(group.children[1] as? LineSegments)
        let lineMaterial = try #require(line.material as? LineBasicMaterial)
        let lineFactory = try #require(creator.create("LineFactory") as? MeshPhongMaterial)
        #expect(lineMaterial.name == "LineFactory")
        #expect(lineMaterial.color == lineFactory.color)

        let points = try #require(group.children[2] as? Points)
        let pointMaterial = try #require(points.material as? PointsMaterial)
        let pointFactory = try #require(creator.create("PointFactory") as? MeshPhongMaterial)
        #expect(pointMaterial.name == "PointFactory")
        #expect(pointMaterial.size == 10)
        #expect(pointMaterial.sizeAttenuation == false)
        #expect(pointMaterial.color == pointFactory.color)
    }

    @Test("vertex colors and computed face normals")
    func vertexColorsAndFaceNormals() throws {
        let colored = OBJLoader().parse(coloredPointFixture)
        let coloredMesh = try #require(colored.children.first as? Mesh)
        let colors = coloredMesh.geometry.getAttribute("color") as? BufferAttribute
        #expect(colors?.count == 3)
        let values = colors?.array.toArray() ?? []
        #expect(abs(values[0] - 1) < 0.0001)
        #expect(abs(values[1]) < 0.0001)
        #expect(abs(values[2]) < 0.0001)
        #expect(abs(values[4] - 1) < 0.0001)
        #expect(abs(values[8] - 1) < 0.0001)
        let material = try #require(coloredMesh.material as? MeshPhongMaterial)
        #expect(material.vertexColors == true)

        let computed = OBJLoader().parse(computedNormalFixture)
        let computedMesh = try #require(computed.children.first as? Mesh)
        let normals = computedMesh.geometry.getAttribute("normal") as? BufferAttribute
        #expect(normals?.count == 3)
        #expect(normals?.array.toArray() == [0, 0, 1, 0, 0, 1, 0, 0, 1])
        #expect(computedMesh.geometry.getAttribute("uv") == nil)
    }

    @Test("vertex-only data becomes a point cloud")
    func pointCloud() throws {
        let group = OBJLoader().parse(pointCloudFixture)
        #expect(group.children.count == 1)
        let points = try #require(group.children[0] as? Points)
        let positions = points.geometry.getAttribute("position") as? BufferAttribute
        #expect(positions?.count == 2)
        #expect(positions?.array.toArray() == [0, 0, 0, 1, 2, 3])
        let material = try #require(points.material as? PointsMaterial)
        #expect(material.size == 1)
        #expect(material.sizeAttenuation == false)
        #expect(material.vertexColors == false)
    }

    @Test("unused trailing material is discarded")
    func unusedMaterial() throws {
        let group = OBJLoader().parse(unusedMaterialFixture)
        let mesh = try #require(group.children.first as? Mesh)
        #expect(mesh.materialArray == nil)
        let material = try #require(mesh.material as? MeshPhongMaterial)
        #expect(material.name == "Used")
        #expect(material.flatShading == false)
    }

    @Test("parse through base entry point")
    func parseThroughBase() throws {
        let result = OBJLoader().parse(objFixture as Any) as? Group
        #expect(result?.children.count == 3)
    }

    @Test("load asynchronously")
    func loadAsync() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "model.obj", data: Data(objFixture.utf8), in: directory)

        let loader = OBJLoader()
        let group = try await loader.loadAsync(url.path) as? Group
        #expect(group?.children.count == 3)
        #expect(group?.materialLibraries == ["materials.mtl"])
    }

    @Test("load error")
    func loadError() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let missing = directory.appendingPathComponent("missing.obj").path
        let loader = OBJLoader()
        await #expect(throws: LoaderError.self) {
            _ = try await loader.loadAsync(missing)
        }
    }
}
