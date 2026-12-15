import CoreGraphics
import Testing
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeTextures

@MainActor
@Suite("ShaderMaterial")
struct ShaderMaterialTests {
    @Test("Extending")
    func extending() {
        let object = ShaderMaterial()
        let base: Material = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = ShaderMaterial()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = ShaderMaterial()
        #expect(object.type == "ShaderMaterial")
    }

    @Test("isShaderMaterial")
    func isShaderMaterial() {
        let object = ShaderMaterial()
        #expect(object.isShaderMaterial)
        #expect(object.isMaterial)
    }

    @Test("defaults")
    func defaults() {
        let material = ShaderMaterial()
        expectBaseMaterialDefaults(material, forceSinglePass: true)
        #expect(material.uniforms.isEmpty)
        #expect(material.uniformsGroups.isEmpty)
        #expect(
            material.vertexShader
                == "\nvoid main() {\n\tgl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );\n}\n"
        )
        #expect(material.fragmentShader == "\nvoid main() {\n\tgl_FragColor = vec4( 1.0, 0.0, 0.0, 1.0 );\n}\n")
        #expect(material.linewidth == 1)
        #expect(material.wireframe == false)
        #expect(material.wireframeLinewidth == 1)
        #expect(material.fog == false)
        #expect(material.lights == false)
        #expect(material.clipping == false)
        #expect(material.extensions == ShaderMaterial.Extensions())
        #expect(material.defaultAttributeValues == ["color": [1, 1, 1], "uv": [0, 0], "uv1": [0, 0]])
        #expect(material.index0AttributeName == nil)
        #expect(material.uniformsNeedUpdate == false)
        #expect(material.glslVersion == nil)
        #expect(material.defines.isEmpty)
    }

    @Test("parameters")
    func parameters() {
        let material = ShaderMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                defines: ["USE_FOG": ""],
                uniforms: ["time": Uniform(CGFloat(2))],
                vertexShader: "custom vertex",
                fragmentShader: "custom fragment",
                linewidth: 2,
                fog: true,
                lights: true,
                clipping: true,
                extensions: .init(clipCullDistance: true, multiDraw: true),
                index0AttributeName: "position",
                uniformsNeedUpdate: true,
                glslVersion: GLSL3,
            )
        )
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect((material.uniforms["time"]?.value as? CGFloat) == 2)
        #expect(material.defines == ["USE_FOG": ""])
        #expect(material.vertexShader == "custom vertex")
        #expect(material.fragmentShader == "custom fragment")
        #expect(material.glslVersion == GLSL3)
        #expect(material.lights)
        #expect(material.clipping)
        #expect(material.linewidth == 2)
        #expect(material.fog)
        #expect(material.index0AttributeName == "position")
        #expect(material.extensions.clipCullDistance)
        #expect(material.extensions.multiDraw)
        #expect(material.uniformsNeedUpdate)
    }

    @Test("copy")
    func copy() {
        let source = ShaderMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                defines: ["USE_FOG": ""],
                uniforms: ["time": Uniform(CGFloat(2))],
                vertexShader: "custom vertex",
                fragmentShader: "custom fragment",
                linewidth: 2,
                fog: true,
                lights: true,
                clipping: true,
                extensions: .init(clipCullDistance: true, multiDraw: true),
                index0AttributeName: "position",
                uniformsNeedUpdate: true,
                glslVersion: GLSL3,
            )
        )
        let material = ShaderMaterial()
        material.copy(source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "ShaderMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect((material.uniforms["time"]?.value as? CGFloat) == 2)
        #expect(material.defines == ["USE_FOG": ""])
        #expect(material.vertexShader == "custom vertex")
        #expect(material.fragmentShader == "custom fragment")
        #expect(material.glslVersion == GLSL3)
        #expect(material.lights)
        #expect(material.clipping)
        #expect(material.linewidth == 2)
        #expect(material.fog)
        #expect(material.index0AttributeName == "position")
        #expect(material.extensions.clipCullDistance)
        #expect(material.extensions.multiDraw)
        #expect(material.uniformsNeedUpdate)
        #expect(material.uniforms["time"] !== source.uniforms["time"])
        #expect((material.uniforms["time"]?.value as? CGFloat) == 2)
    }

    @Test("clone")
    func clone() {
        let source = ShaderMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                defines: ["USE_FOG": ""],
                uniforms: ["time": Uniform(CGFloat(2))],
                vertexShader: "custom vertex",
                fragmentShader: "custom fragment",
                linewidth: 2,
                fog: true,
                lights: true,
                clipping: true,
                extensions: .init(clipCullDistance: true, multiDraw: true),
                index0AttributeName: "position",
                uniformsNeedUpdate: true,
                glslVersion: GLSL3,
            )
        )
        let material = source.clone()
        #expect(material !== source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "ShaderMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.side == DoubleSide)
        #expect(material.opacity == 0.5)
    }

    @Test("uniform serialization")
    func uniformSerialization() {
        let texture = Texture()
        let color = Color(0x112233)
        let vector = Vector3(1, 2, 3)
        let material = ShaderMaterial(
            parameters: .init(
                defines: ["USE_FOG": ""],
                uniforms: [
                    "texture": Uniform(texture),
                    "color": Uniform(color),
                    "vector": Uniform(vector),
                ],
                vertexShader: "vertex",
                fragmentShader: "fragment",
                glslVersion: GLSL3,
            )
        )
        let json = material.toJSON()
        #expect(json["glslVersion"] as? String == "300 es")
        let restored = ShaderMaterial()
        restored.fromJSON(json, textures: [texture.uuid: texture])
        #expect((restored.uniforms["texture"]?.value as? Texture) === texture)
        #expect((restored.uniforms["color"]?.value as? Color) == Color(0x112233))
        #expect((restored.uniforms["vector"]?.value as? Vector3) == Vector3(1, 2, 3))
        #expect(restored.defines == ["USE_FOG": ""])
        #expect(restored.vertexShader == "vertex")
        #expect(restored.fragmentShader == "fragment")
        #expect(restored.glslVersion == GLSL3)
    }

    @Test("uniform groups copy")
    func uniformGroupsCopy() {
        let group = UniformsGroup()
        group.add(Uniform(CGFloat(1)))
        group.setName("values")
        let material = ShaderMaterial(parameters: .init(uniformsGroups: [group]))
        let copy = ShaderMaterial()
        copy.copy(material)
        #expect(copy.uniformsGroups.count == 1)
        #expect(copy.uniformsGroups[0] !== group)
        #expect(copy.uniformsGroups[0].name == "values")
    }
}
