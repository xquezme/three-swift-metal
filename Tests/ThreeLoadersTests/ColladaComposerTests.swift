import Foundation
import Testing
import ThreeCore
import ThreeLoaders
import ThreeObjects

@MainActor
@Suite("ColladaComposer")
struct ColladaComposerTests {
    @Test("Composes a parsed collada document into a scene")
    func composeScene() throws {
        let xml = """
            <COLLADA xmlns="http://www.collada.org/2005/11/COLLADASchema" version="1.4.1">
              <asset><unit meter="1" name="meter"/><up_axis>Y_UP</up_axis></asset>
              <library_materials>
                <material id="mat-0" name="Paint"><instance_effect url="#effect-0"/></material>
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
                  <node id="node-0" name="Root">
                    <translate sid="location">1 2 3</translate>
                    <instance_geometry url="#geo-0">
                      <bind_material><technique_common><instance_material symbol="mat" target="#mat-0"/></technique_common></bind_material>
                    </instance_geometry>
                  </node>
                </visual_scene>
              </library_visual_scenes>
              <scene><instance_visual_scene url="#scene-0"/></scene>
            </COLLADA>
            """
        let parser = ColladaParser()
        let document = try #require(parser.parse(xml))
        let composer = ColladaComposer(
            library: document.library,
            collada: document.collada,
        )
        let result = composer.compose()
        #expect(result.scene != nil)
        #expect(result.animations.isEmpty)
        #expect(composer.isEmpty(composer.library.materials) == false)
        #expect(composer.getMaterial("mat-0") != nil)
        #expect(composer.getGeometry("geo-0") != nil)
    }
}
