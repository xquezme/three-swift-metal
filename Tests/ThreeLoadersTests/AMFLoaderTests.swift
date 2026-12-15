import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMaterials
import ThreeMath
import ThreeObjects

private let amfFixture = """
    <?xml version="1.0" encoding="UTF-8"?>
    <amf unit="millimeter">
      <metadata type="name">Test AMF</metadata>
      <metadata type="author">Test Author</metadata>
      <material id="1">
        <metadata type="name">Red</metadata>
        <color><r>1</r><g>0</g><b>0</b><a>0.5</a></color>
      </material>
      <object id="2">
        <metadata type="name">Part</metadata>
        <mesh>
          <vertices>
            <vertex>
              <coordinates><x>0</x><y>0</y><z>0</z></coordinates>
              <normal><nx>0</nx><ny>0</ny><nz>1</nz></normal>
            </vertex>
            <vertex>
              <coordinates><x>1</x><y>0</y><z>0</z></coordinates>
              <normal><nx>0</nx><ny>0</ny><nz>1</nz></normal>
            </vertex>
            <vertex>
              <coordinates><x>0</x><y>1</y><z>0</z></coordinates>
              <normal><nx>0</nx><ny>0</ny><nz>1</nz></normal>
            </vertex>
          </vertices>
          <volume materialid="1">
            <metadata type="name">Colored</metadata>
            <triangle><v1>0</v1><v2>1</v2><v3>2</v3></triangle>
          </volume>
          <volume>
            <metadata type="name">Default</metadata>
            <triangle><v1>0</v1><v2>1</v2><v3>2</v3></triangle>
          </volume>
        </mesh>
      </object>
    </amf>
    """

private let inchAMFFixture = """
    <amf unit="inch">
      <object id="o1">
        <mesh>
          <vertices>
            <vertex><coordinates><x>0</x><y>0</y><z>0</z></coordinates></vertex>
            <vertex><coordinates><x>1</x><y>0</y><z>0</z></coordinates></vertex>
            <vertex><coordinates><x>0</x><y>1</y><z>0</z></coordinates></vertex>
          </vertices>
          <volume><triangle><v1>0</v1><v2>1</v2><v3>2</v3></triangle></volume>
        </mesh>
      </object>
    </amf>
    """

@MainActor
@Suite("AMFLoader")
struct AMFLoaderTests {
    @Test("Extending")
    func extending() {
        let object = AMFLoader()
        let base: Loader = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let loader = AMFLoader()
        #expect(loader.priority == "auto")
        #expect(loader.path == "")
    }

    @Test("parse XML with materials and volumes")
    func parseXML() throws {
        let group = try AMFLoader().parse(Data(amfFixture.utf8))
        #expect(group.name == "Test AMF")
        #expect(group.userData["author"] as? String == "Test Author")
        #expect(group.userData["loader"] as? String == "AMF")
        #expect(group.children.count == 1)

        let part = try #require(group.children.first as? Group)
        #expect(part.name == "Part")
        #expect(part.children.count == 2)

        let colored = try #require(part.children[0] as? Mesh)
        let coloredMaterial = try #require(colored.material as? MeshPhongMaterial)
        #expect(coloredMaterial.name == "Red")
        #expect(coloredMaterial.transparent == true)
        #expect(abs(coloredMaterial.opacity - 0.5) < 0.0001)
        #expect(coloredMaterial.color == Color(1, 0, 0))
        #expect(coloredMaterial.flatShading == true)
        #expect(colored.geometry.getAttribute("position")?.count == 3)
        #expect(colored.geometry.getAttribute("normal")?.count == 3)
        let index = colored.geometry.index
        #expect(index?.array.toArray() == [0, 1, 2])

        let defaults = try #require(part.children[1] as? Mesh)
        let defaultMaterial = try #require(defaults.material as? MeshPhongMaterial)
        #expect(defaultMaterial.name == Loader.DEFAULT_MATERIAL_NAME)
        #expect(defaultMaterial.color == Color(0xaaaaff))
    }

    @Test("unit scaling")
    func unitScaling() throws {
        let group = try AMFLoader().parse(Data(inchAMFFixture.utf8))
        let part = try #require(group.children.first as? Group)
        let mesh = try #require(part.children.first as? Mesh)
        let positions = mesh.geometry.getAttribute("position") as? BufferAttribute
        let values = positions?.array.toArray() ?? []
        #expect(abs(values[0]) < 0.0001)
        #expect(abs(values[1]) < 0.0001)
        #expect(abs(values[2]) < 0.0001)
        #expect(abs(values[3] - 25.4) < 0.0001)
        #expect(abs(values[4]) < 0.0001)
        #expect(abs(values[5]) < 0.0001)
        #expect(abs(values[6]) < 0.0001)
        #expect(abs(values[7] - 25.4) < 0.0001)
        #expect(abs(values[8]) < 0.0001)
    }

    @Test("parse ZIP compressed AMF")
    func parseZip() throws {
        let archive = makeStoredZip(entries: [
            (path: "readme.txt", data: Data("notes".utf8)),
            (path: "model.amf", data: Data(amfFixture.utf8)),
        ])
        let group = try AMFLoader().parse(archive)
        #expect(group.name == "Test AMF")
        #expect(group.children.count == 1)
    }

    @Test("load asynchronously")
    func loadAsync() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "model.amf", data: Data(amfFixture.utf8), in: directory)

        let loader = AMFLoader()
        let group = try await loader.loadAsync(url.path) as? Group
        #expect(group?.name == "Test AMF")
    }

    @Test("base entry point")
    func baseEntryPoint() throws {
        let result = AMFLoader().parse(Data(amfFixture.utf8) as Any) as? Group
        #expect(result?.name == "Test AMF")
    }

    @Test("malformed input throws")
    func malformedInput() throws {
        #expect(throws: LoaderError.self) {
            _ = try AMFLoader().parse(Data("<notamf></notamf>".utf8))
        }
        #expect(throws: LoaderError.self) {
            _ = try AMFLoader().parse(Data("<amf><object>".utf8))
        }
        let noAMF = makeStoredZip(entries: [(path: "model.txt", data: Data("x".utf8))])
        #expect(throws: LoaderError.self) {
            _ = try AMFLoader().parse(noAMF)
        }
        #expect(throws: LoaderError.self) {
            _ = try AMFLoader().parse(Data("PK broken".utf8))
        }
        let badIndex = """
            <amf><object id="1"><mesh><vertices>
            <vertex><coordinates><x>0</x><y>0</y><z>0</z></coordinates></vertex>
            </vertices><volume><triangle><v1>0</v1><v2>1</v2><v3>2</v3></triangle></volume></mesh></object></amf>
            """
        #expect(throws: LoaderError.self) {
            _ = try AMFLoader().parse(Data(badIndex.utf8))
        }
        let badNumber = """
            <amf><object id="1"><mesh><vertices>
            <vertex><coordinates><x>abc</x><y>0</y><z>0</z></coordinates></vertex>
            </vertices></mesh></object></amf>
            """
        #expect(throws: LoaderError.self) {
            _ = try AMFLoader().parse(Data(badNumber.utf8))
        }
    }
}
