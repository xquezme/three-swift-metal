import Testing
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeTextures

@MainActor
@Suite("RawShaderMaterial")
struct RawShaderMaterialTests {
    @Test("Extending")
    func extending() {
        let object = RawShaderMaterial()
        let base: ShaderMaterial = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = RawShaderMaterial()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = RawShaderMaterial()
        #expect(object.type == "RawShaderMaterial")
    }

    @Test("isRawShaderMaterial")
    func isRawShaderMaterial() {
        let object = RawShaderMaterial()
        #expect(object.isRawShaderMaterial)
        #expect(object.isShaderMaterial)
        #expect(object.isMaterial)
    }

    @Test("defaults")
    func defaults() {
        let material = RawShaderMaterial()
        expectBaseMaterialDefaults(material, forceSinglePass: true)
        #expect(material.uniforms.isEmpty)
        #expect(material.uniformsGroups.isEmpty)
        #expect(!material.vertexShader.isEmpty)
        #expect(!material.fragmentShader.isEmpty)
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
        let material = RawShaderMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                vertexShader: "raw vertex",
                fragmentShader: "raw fragment",
                glslVersion: GLSL3,
            )
        )
        #expect(material.vertexShader == "raw vertex")
        #expect(material.fragmentShader == "raw fragment")
        #expect(material.glslVersion == GLSL3)
        #expect(material.opacity == 0.5)
        #expect(material.side == DoubleSide)
        #expect(material.type == "RawShaderMaterial")
    }

    @Test("copy")
    func copy() {
        let source = RawShaderMaterial(
            parameters: .init(
                defines: ["RAW": ""],
                vertexShader: "raw vertex",
                fragmentShader: "raw fragment",
                lights: true,
                glslVersion: GLSL3,
            )
        )
        let material = RawShaderMaterial()
        material.copy(source)
        #expect(material.type == "RawShaderMaterial")
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.defines == ["RAW": ""])
        #expect(material.vertexShader == "raw vertex")
        #expect(material.fragmentShader == "raw fragment")
        #expect(material.glslVersion == GLSL3)
        #expect(material.lights)
    }

    @Test("clone")
    func clone() {
        let source = RawShaderMaterial(parameters: .init(vertexShader: "raw vertex"))
        let material = source.clone()
        #expect(material !== source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.isRawShaderMaterial)
        #expect(material.type == "RawShaderMaterial")
        #expect(material.vertexShader == "raw vertex")
    }
}
