import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

private let threeMFRels = """
    <?xml version="1.0" encoding="UTF-8"?>
    <Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
      <Relationship Target="/3D/3dmodel.model" Id="rel0" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>
    </Relationships>
    """

private let threeMFModel = """
    <?xml version="1.0" encoding="UTF-8"?>
    <model unit="millimeter" xml:lang="en-US">
      <metadata name="Title">Box</metadata>
      <resources>
        <basematerials id="1">
          <base name="Red" displaycolor="#FF0000FF"/>
          <base name="Blue" displaycolor="#0000FFFF"/>
        </basematerials>
        <colorgroup id="2">
          <color color="#00FF00"/>
          <color color="#FFFFFF"/>
        </colorgroup>
        <object id="3" type="model" name="Colored" pid="1" pindex="1">
          <mesh>
            <vertices>
              <vertex x="0" y="0" z="0"/>
              <vertex x="1" y="0" z="0"/>
              <vertex x="0" y="1" z="0"/>
            </vertices>
            <triangles>
              <triangle v1="0" v2="1" v3="2" p1="0" p2="1" p3="0"/>
            </triangles>
          </mesh>
        </object>
        <object id="4" type="model">
          <mesh>
            <vertices>
              <vertex x="0" y="0" z="0"/>
              <vertex x="1" y="0" z="0"/>
              <vertex x="0" y="1" z="0"/>
            </vertices>
            <triangles>
              <triangle v1="0" v2="1" v3="2"/>
            </triangles>
          </mesh>
        </object>
        <object id="5" type="model">
          <components>
            <component objectid="4" transform="1 0 0 0 1 0 0 0 1 5 0 0"/>
          </components>
        </object>
        <object id="6" type="model" pid="2" pindex="0">
          <mesh>
            <vertices>
              <vertex x="0" y="0" z="0"/>
              <vertex x="1" y="0" z="0"/>
              <vertex x="0" y="1" z="0"/>
            </vertices>
            <triangles>
              <triangle v1="0" v2="1" v3="2"/>
            </triangles>
          </mesh>
        </object>
      </resources>
      <build>
        <item objectid="3"/>
        <item objectid="5" transform="1 0 0 0 1 0 0 0 1 0 2 0"/>
        <item objectid="6"/>
      </build>
    </model>
    """

private let texturedModel = """
    <?xml version="1.0" encoding="UTF-8"?>
    <model unit="millimeter">
      <resources>
        <texture2d id="7" path="/3D/Textures/tex.png" contenttype="image/png" tilestyleu="wrap" tilestylev="mirror" filter="nearest"/>
        <texture2dgroup id="8" texid="7">
          <tex2coord u="0" v="1"/>
          <tex2coord u="1" v="1"/>
          <tex2coord u="0" v="0"/>
        </texture2dgroup>
        <object id="9" type="model" pid="8">
          <mesh>
            <vertices>
              <vertex x="0" y="0" z="0"/>
              <vertex x="1" y="0" z="0"/>
              <vertex x="0" y="1" z="0"/>
            </vertices>
            <triangles>
              <triangle v1="0" v2="1" v3="2" p1="0" p2="1" p3="2"/>
            </triangles>
          </mesh>
        </object>
      </resources>
      <build>
        <item objectid="9"/>
      </build>
    </model>
    """

private let texturedModelRels = """
    <Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
      <Relationship Target="/3D/Textures/tex.png" Id="rel1" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dtexture"/>
    </Relationships>
    """

private func makeThreeMFArchive() -> Data {
    makeStoredZip(entries: [
        (path: "_rels/.rels", data: Data(threeMFRels.utf8)),
        (path: "3D/3dmodel.model", data: Data(threeMFModel.utf8)),
    ])
}

private func makeTexturedThreeMFArchive() -> Data {
    makeStoredZip(entries: [
        (path: "_rels/.rels", data: Data(threeMFRels.utf8)),
        (path: "3D/_rels/3dmodel.model.rels", data: Data(texturedModelRels.utf8)),
        (path: "3D/3dmodel.model", data: Data(texturedModel.utf8)),
        (path: "3D/Textures/tex.png", data: makeTestPNGData()),
    ])
}

@MainActor
@Suite("ThreeMFLoader")
struct ThreeMFLoaderTests {
    @Test("Extending")
    func extending() {
        let object = ThreeMFLoader()
        let base: Loader = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let loader = ThreeMFLoader()
        #expect(loader.priority == "auto")
        #expect(loader.path == "")
    }

    @Test("parse materials, colors, components, and build items")
    func parseArchive() throws {
        let group = try ThreeMFLoader().parse(makeThreeMFArchive())
        #expect(group.children.count == 3)

        let coloredGroup = try #require(group.children[0] as? Group)
        #expect(coloredGroup.name == "Colored")
        #expect(coloredGroup.children.count == 1)
        let coloredMesh = try #require(coloredGroup.children[0] as? Mesh)
        #expect(coloredMesh.name == "Colored")
        let redMaterial = try #require(coloredMesh.material as? MeshPhongMaterial)
        #expect(redMaterial.name == "Red")
        #expect(redMaterial.flatShading == true)
        var expectedRed = Color()
        expectedRed.setStyle("#FF0000", SRGBColorSpace)
        #expect(redMaterial.color == expectedRed)
        let redPositions = coloredMesh.geometry.getAttribute("position") as? BufferAttribute
        #expect(redPositions?.array.toArray() == [0, 0, 0, 1, 0, 0, 0, 1, 0])

        let composite = try #require(group.children[1] as? Group)
        #expect(abs(composite.position.y - 2) < 0.0001)
        #expect(composite.children.count == 1)
        let componentGroup = try #require(composite.children[0] as? Group)
        #expect(abs(componentGroup.position.x - 5) < 0.0001)
        let defaultMesh = try #require(componentGroup.children[0] as? Mesh)
        #expect((defaultMesh.material as? MeshPhongMaterial)?.name == Loader.DEFAULT_MATERIAL_NAME)
        #expect(defaultMesh.geometry.getAttribute("position")?.count == 3)
        #expect(defaultMesh.geometry.index?.array.toArray() == [0, 1, 2])

        let vertexColorGroup = try #require(group.children[2] as? Group)
        let vertexColorMesh = try #require(vertexColorGroup.children[0] as? Mesh)
        let material = try #require(vertexColorMesh.material as? MeshPhongMaterial)
        #expect(material.vertexColors == true)
        let colors = vertexColorMesh.geometry.getAttribute("color") as? BufferAttribute
        var expectedGreen = Color()
        expectedGreen.setStyle("#00FF00", SRGBColorSpace)
        let colorValues = colors?.array.toArray() ?? []
        #expect(colorValues.count == 9)
        for vertex in 0..<3 {
            #expect(abs(colorValues[vertex * 3] - expectedGreen.r) < 0.0001)
            #expect(abs(colorValues[vertex * 3 + 1] - expectedGreen.g) < 0.0001)
            #expect(abs(colorValues[vertex * 3 + 2] - expectedGreen.b) < 0.0001)
        }
    }

    @Test("parse texture 2D group")
    func parseTexture() throws {
        let group = try ThreeMFLoader().parse(makeTexturedThreeMFArchive())
        #expect(group.children.count == 1)
        let part = try #require(group.children[0] as? Group)
        let mesh = try #require(part.children[0] as? Mesh)
        let material = try #require(mesh.material as? MeshPhongMaterial)
        let texture = try #require(material.map)
        #expect(texture.colorSpace == SRGBColorSpace)
        #expect(texture.wrapS == RepeatWrapping)
        #expect(texture.wrapT == MirroredRepeatWrapping)
        #expect(texture.magFilter == NearestFilter)
        #expect(texture.minFilter == NearestFilter)
        #expect(texture.generateMipmaps == false)
        #expect(texture.image != nil)
        let uvs = mesh.geometry.getAttribute("uv") as? BufferAttribute
        #expect(uvs?.array.toArray() == [0, 1, 1, 1, 0, 0])
    }

    @Test("load asynchronously")
    func loadAsync() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "model.3mf", data: makeThreeMFArchive(), in: directory)
        let loader = ThreeMFLoader()
        let group = try await loader.loadAsync(url.path) as? Group
        #expect(group?.children.count == 3)
    }

    @Test("base entry point")
    func baseEntryPoint() throws {
        let result = ThreeMFLoader().parse(makeThreeMFArchive() as Any) as? Group
        #expect(result?.children.count == 3)
    }

    @Test("malformed archives throw")
    func malformedArchives() throws {
        #expect(throws: LoaderError.self) {
            _ = try ThreeMFLoader().parse(Data("not a zip".utf8))
        }
        let noRels = makeStoredZip(entries: [
            (path: "3D/3dmodel.model", data: Data(threeMFModel.utf8))
        ])
        #expect(throws: LoaderError.self) {
            _ = try ThreeMFLoader().parse(noRels)
        }
        let badXML = makeStoredZip(entries: [
            (path: "_rels/.rels", data: Data(threeMFRels.utf8)),
            (path: "3D/3dmodel.model", data: Data("<model><resources>".utf8)),
        ])
        #expect(throws: LoaderError.self) {
            _ = try ThreeMFLoader().parse(badXML)
        }
        let badIndexModel = threeMFModel.replacingOccurrences(of: "v3=\"2\"", with: "v3=\"9\"")
        let badIndex = makeStoredZip(entries: [
            (path: "_rels/.rels", data: Data(threeMFRels.utf8)),
            (path: "3D/3dmodel.model", data: Data(badIndexModel.utf8)),
        ])
        #expect(throws: LoaderError.self) {
            _ = try ThreeMFLoader().parse(badIndex)
        }
        let missingObject = threeMFModel.replacingOccurrences(
            of: "<item objectid=\"3\"/>",
            with: "<item objectid=\"99\"/>",
        )
        let missing = makeStoredZip(entries: [
            (path: "_rels/.rels", data: Data(threeMFRels.utf8)),
            (path: "3D/3dmodel.model", data: Data(missingObject.utf8)),
        ])
        #expect(throws: LoaderError.self) {
            _ = try ThreeMFLoader().parse(missing)
        }
    }
}
