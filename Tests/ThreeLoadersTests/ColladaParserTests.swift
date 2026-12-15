import Foundation
import Testing
import ThreeLoaders

@MainActor
@Suite("ColladaParser")
struct ColladaParserTests {
    @Test("Parses assets, libraries, and visual scenes")
    func parseDocument() throws {
        let xml = """
            <COLLADA xmlns="http://www.collada.org/2005/11/COLLADASchema" version="1.4.1">
              <asset><unit meter="0.01" name="centimeter"/><up_axis>Z_UP</up_axis></asset>
              <library_materials>
                <material id="mat-0" name="Paint">
                  <instance_effect url="#effect-0"/>
                </material>
              </library_materials>
              <library_geometries>
                <geometry id="geo-0" name="Mesh">
                  <mesh>
                    <source id="geo-0-positions">
                      <float_array id="geo-0-positions-array" count="9">0 0 0 1 0 0 0 1 0</float_array>
                      <technique_common><accessor source="#geo-0-positions-array" count="3" stride="3"/></technique_common>
                    </source>
                    <vertices id="geo-0-vertices"><input semantic="POSITION" source="#geo-0-positions"/></vertices>
                    <triangles count="1"><input semantic="VERTEX" source="#geo-0-vertices" offset="0"/><p>0 1 2</p></triangles>
                  </mesh>
                </geometry>
              </library_geometries>
              <library_visual_scenes>
                <visual_scene id="scene-0" name="Scene">
                  <node id="node-0" name="Root"><translate sid="location">1 2 3</translate></node>
                </visual_scene>
              </library_visual_scenes>
            </COLLADA>
            """
        let parser = ColladaParser()
        let document = try #require(parser.parse(xml))
        #expect(document.asset.unit == 0.01)
        #expect(document.asset.upAxis == "Z_UP")
        #expect(document.library.materials["mat-0"]?.name == "Paint")
        #expect(document.library.geometries["geo-0"]?.name == "Mesh")
        #expect(document.library.visualScenes["scene-0"]?.name == "Scene")
        #expect(parser.hasNode(id: "node-0") || !document.library.nodes.isEmpty)
        #expect(parser.parse("") == nil)
        #expect(parser.parse("<not-xml") == nil)
    }

    @Test("Generates identifiers and formats parser errors")
    func identifiers() throws {
        let parser = ColladaParser()
        #expect(parser.generateId() == "three_default_0")
        #expect(parser.generateId() == "three_default_1")
        let doc = try XMLDocument(xmlString: "<parsererror><div>broken</div><p>line</p></parsererror>")
        let root = try #require(doc.rootElement())
        let text = parser.parserErrorToText(root)
        #expect(text.contains("line"))
        #expect(parser.parseAssetUnit(nil) == 1)
        #expect(parser.parseAssetUpAxis(nil) == "Y_UP")
    }
}
