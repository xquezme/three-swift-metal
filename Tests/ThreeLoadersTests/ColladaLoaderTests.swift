import CoreGraphics
import Foundation
import Testing
import ThreeAnimation
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMaterials
import ThreeMath
import ThreeObjects

private let colladaFixture = """
    <?xml version="1.0" encoding="utf-8"?>
    <COLLADA xmlns="http://www.collada.org/2005/11/COLLADASchema" version="1.4.1">
      <asset>
        <unit meter="0.01" name="centimeter"/>
        <up_axis>Y_UP</up_axis>
      </asset>
      <library_images>
        <image id="img"><init_from>textures/checker.png</init_from></image>
      </library_images>
      <library_effects>
        <effect id="eff">
          <profile_COMMON>
            <newparam sid="surf"><surface type="2D"><init_from>img</init_from></surface></newparam>
            <newparam sid="samp"><sampler2D><source>surf</source></sampler2D></newparam>
            <technique sid="common">
              <phong>
                <emission><color>0.1 0.2 0.3 1</color></emission>
                <diffuse><color>0.8 0.2 0.1 1</color></diffuse>
                <specular><color>0.5 0.5 0.25 1</color></specular>
                <shininess><float>32</float></shininess>
                <transparency><float>0.5</float></transparency>
                <bump><texture texture="samp" texcoord="UV"/></bump>
              </phong>
            </technique>
          </profile_COMMON>
          <extra><technique profile="TEST"><double_sided>1</double_sided></technique></extra>
        </effect>
      </library_effects>
      <library_materials>
        <material id="mat" name="RedMat"><instance_effect url="#eff"/></material>
      </library_materials>
      <library_geometries>
        <geometry id="geo" name="Quad">
          <mesh>
            <source id="pos">
              <float_array id="pos-array" count="12">0 0 0 1 0 0 1 1 0 0 1 0</float_array>
              <technique_common>
                <accessor source="#pos-array" count="4" stride="3">
                  <param name="X" type="float"/><param name="Y" type="float"/><param name="Z" type="float"/>
                </accessor>
              </technique_common>
            </source>
            <source id="nor">
              <float_array id="nor-array" count="12">0 0 1 0 0 1 0 0 1 0 0 1</float_array>
              <technique_common>
                <accessor source="#nor-array" count="4" stride="3">
                  <param name="X" type="float"/><param name="Y" type="float"/><param name="Z" type="float"/>
                </accessor>
              </technique_common>
            </source>
            <source id="uv">
              <float_array id="uv-array" count="8">0 0 1 0 1 1 0 1</float_array>
              <technique_common>
                <accessor source="#uv-array" count="4" stride="2">
                  <param name="S" type="float"/><param name="T" type="float"/>
                </accessor>
              </technique_common>
            </source>
            <vertices id="verts"><input semantic="POSITION" source="#pos"/></vertices>
            <triangles material="MatSymbol" count="2">
              <input semantic="VERTEX" source="#verts" offset="0"/>
              <input semantic="NORMAL" source="#nor" offset="1"/>
              <input semantic="TEXCOORD" source="#uv" offset="2" set="0"/>
              <p>0 0 0 1 1 1 2 2 2 0 0 0 2 2 2 3 3 3</p>
            </triangles>
          </mesh>
        </geometry>
      </library_geometries>
      <library_visual_scenes>
        <visual_scene id="vscene" name="Scene">
          <node id="n1" name="QuadNode">
            <translate>0 1 0</translate>
            <rotate sid="rot">0 0 1 90</rotate>
            <scale>2 2 2</scale>
            <instance_geometry url="#geo">
              <bind_material>
                <technique_common>
                  <instance_material symbol="MatSymbol" target="#mat"/>
                </technique_common>
              </bind_material>
            </instance_geometry>
          </node>
        </visual_scene>
      </library_visual_scenes>
      <scene><instance_visual_scene url="#vscene"/></scene>
    </COLLADA>
    """

private let colladaZUpFixture = """
    <COLLADA version="1.4.1">
      <asset><up_axis>Z_UP</up_axis></asset>
      <library_effects>
        <effect id="eff">
          <profile_COMMON>
            <technique sid="common">
              <lambert><diffuse><color>0.2 0.4 0.6 1</color></diffuse></lambert>
            </technique>
          </profile_COMMON>
        </effect>
      </library_effects>
      <library_materials><material id="mat" name="BlueMat"><instance_effect url="#eff"/></material></library_materials>
      <library_geometries>
        <geometry id="geo" name="Quad">
          <mesh>
            <source id="pos">
              <float_array id="pos-array" count="12">0 0 0 1 0 0 1 1 0 0 1 0</float_array>
              <technique_common><accessor source="#pos-array" count="4" stride="3"/></technique_common>
            </source>
            <vertices id="verts"><input semantic="POSITION" source="#pos"/></vertices>
            <polylist material="MatSymbol" count="1">
              <input semantic="VERTEX" source="#verts" offset="0"/>
              <vcount>4</vcount>
              <p>0 1 2 3</p>
            </polylist>
          </mesh>
        </geometry>
      </library_geometries>
      <library_visual_scenes>
        <visual_scene id="vscene" name="ZScene">
          <node id="n1" name="ZQuad">
            <matrix>1 0 0 0 0 1 0 0 0 0 1 0 0 0 0 1</matrix>
            <instance_geometry url="#geo">
              <bind_material><technique_common>
                <instance_material symbol="MatSymbol" target="#mat"/>
              </technique_common></bind_material>
            </instance_geometry>
          </node>
        </visual_scene>
      </library_visual_scenes>
      <scene><instance_visual_scene url="#vscene"/></scene>
    </COLLADA>
    """

@MainActor
@Suite("ColladaLoader")
struct ColladaLoaderTests {
    @Test("Instancing and defaults")
    func instancing() {
        let loader = ColladaLoader()
        let base: Loader = loader
        #expect(base === loader)
        #expect(loader.path == "")
        #expect(loader.priority == "auto")
    }

    @Test("parse triangles, materials, and scene transforms")
    func parseTriangles() throws {
        let result = try ColladaLoader().parse(colladaFixture, "models/collada/")
        let scene = result.scene
        #expect(scene.name == "Scene")
        #expect(abs(scene.scale.x - 0.01) < 0.0001)
        #expect(abs(scene.scale.y - 0.01) < 0.0001)
        #expect(abs(scene.scale.z - 0.01) < 0.0001)
        #expect(scene.rotation.x == 0)
        #expect(result.animations.isEmpty)
        #expect((result.library["geometries"] as? [String]) == ["geo"])
        #expect((result.library["materials"] as? [String]) == ["mat"])

        #expect(scene.children.count == 1)
        let mesh = try #require(scene.children.first as? Mesh)
        #expect(mesh.name == "QuadNode")
        #expect(abs(mesh.position.x - 0) < 0.0001)
        #expect(abs(mesh.position.y - 1) < 0.0001)
        #expect(abs(mesh.position.z - 0) < 0.0001)
        #expect(abs(mesh.scale.x - 2) < 0.0001)
        #expect(abs(mesh.scale.y - 2) < 0.0001)
        #expect(abs(mesh.scale.z - 2) < 0.0001)
        #expect(abs(mesh.quaternion.z - 0.7071068) < 0.001)
        #expect(abs(mesh.quaternion.w - 0.7071068) < 0.001)

        let positions = try #require(mesh.geometry.getAttribute("position") as? BufferAttribute)
        #expect(positions.count == 6)
        #expect(positions.array.toArray() == [0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 0, 0, 1, 1, 0, 0, 1, 0])
        let normals = try #require(mesh.geometry.getAttribute("normal") as? BufferAttribute)
        #expect(normals.count == 6)
        #expect(normals.array.toArray() == [0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1])
        let uvs = try #require(mesh.geometry.getAttribute("uv") as? BufferAttribute)
        #expect(uvs.count == 6)
        #expect(uvs.array.toArray() == [0, 0, 1, 0, 1, 1, 0, 0, 1, 1, 0, 1])
        #expect(mesh.geometry.boundingBox != nil)
        #expect(mesh.geometry.boundingSphere != nil)

        let material = try #require(mesh.material as? MeshPhongMaterial)
        #expect(material.name == "RedMat")
        var expectedColor = Color()
        expectedColor.setRGB(0.8, 0.2, 0.1, SRGBColorSpace)
        #expect(abs(material.color.r - expectedColor.r) < 0.0001)
        #expect(abs(material.color.g - expectedColor.g) < 0.0001)
        #expect(abs(material.color.b - expectedColor.b) < 0.0001)
        var expectedSpecular = Color()
        expectedSpecular.setRGB(0.5, 0.5, 0.25, SRGBColorSpace)
        #expect(abs(material.specular.r - expectedSpecular.r) < 0.0001)
        #expect(abs(material.specular.g - expectedSpecular.g) < 0.0001)
        #expect(abs(material.specular.b - expectedSpecular.b) < 0.0001)
        var expectedEmissive = Color()
        expectedEmissive.setRGB(0.1, 0.2, 0.3, SRGBColorSpace)
        #expect(abs(material.emissive.r - expectedEmissive.r) < 0.0001)
        #expect(abs(material.shininess - 32) < 0.001)
        #expect(abs(material.opacity - 0.5) < 0.0001)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.userData["colladaMaterialId"] as? String == "mat")
        #expect(material.userData["diffuseTexture"] == nil)
        #expect(material.userData["bumpTexture"] as? String == "textures/checker.png")
    }

    @Test("parse polylist geometry, Z-up conversion, and lambert material")
    func parsePolyList() throws {
        let result = try ColladaLoader().parse(colladaZUpFixture)
        let scene = result.scene
        #expect(scene.name == "ZScene")
        #expect(abs(scene.rotation.x - (-CGFloat.pi / 2)) < 0.0001)
        let mesh = try #require(scene.children.first as? Mesh)
        #expect(mesh.name == "ZQuad")
        let positions = try #require(mesh.geometry.getAttribute("position") as? BufferAttribute)
        #expect(positions.count == 6)
        #expect(positions.array.toArray() == [0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 0, 0, 1, 1, 0, 0, 1, 0])
        let normals = try #require(mesh.geometry.getAttribute("normal") as? BufferAttribute)
        #expect(normals.count == 6)
        #expect(abs(normals.getZ(0) - 1) < 0.001)
        let material = try #require(mesh.material as? MeshLambertMaterial)
        #expect(material.name == "BlueMat")
        #expect(material.side == FrontSide)
    }

    @Test("empty input returns empty scene and malformed XML throws")
    func emptyAndMalformed() throws {
        let empty = try ColladaLoader().parse("")
        #expect(empty.scene.children.isEmpty)
        #expect(empty.animations.isEmpty)

        #expect(throws: LoaderError.self) {
            _ = try ColladaLoader().parse("<COLLADA><asset>")
        }
        #expect(throws: LoaderError.self) {
            _ = try ColladaLoader().parse("<notcollada/>")
        }
        #expect(throws: LoaderError.self) {
            _ = try ColladaLoader().parse(
                """
                <COLLADA><library_geometries><geometry id="g"><mesh>
                <triangles count="1"><input semantic="VERTEX" source="#missing" offset="0"/><p>0 1 2</p></triangles>
                </mesh></geometry></library_geometries></COLLADA>
                """
            )
        }
    }

    @Test("parse through untyped entry point")
    func untypedParse() {
        let loader = ColladaLoader()
        let base: Loader = loader
        let fromText = base.parse(colladaFixture) as? ColladaResult
        #expect(fromText?.scene.children.count == 1)
        let fromData = base.parse(Data(colladaZUpFixture.utf8)) as? ColladaResult
        #expect(fromData?.scene.name == "ZScene")
        #expect(base.parse(42) == nil)
    }

    @Test("load asynchronously")
    func loadAsync() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "model.dae", data: Data(colladaFixture.utf8), in: directory)

        let result = try await ColladaLoader().loadAsync(url.path)
        #expect(result.scene.children.count == 1)
        #expect(result.scene.name == "Scene")

        let untyped = try await ColladaLoader().loadAsync(url.path, nil) as? ColladaResult
        #expect(untyped?.scene.children.count == 1)

        let callback = try await awaitLoaderCallback {
            (onLoad: @escaping (ColladaResult) -> Void, onError: @escaping (Error) -> Void) in
            ColladaLoader().load(url.path, onLoad, nil, onError)
        }
        #expect(callback.scene.children.count == 1)
    }

    @Test("load malformed file reports error")
    func loadMalformed() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "broken.dae", data: Data("not xml".utf8), in: directory)
        await #expect(throws: LoaderError.self) {
            _ = try await ColladaLoader().loadAsync(url.path)
        }
    }
}
