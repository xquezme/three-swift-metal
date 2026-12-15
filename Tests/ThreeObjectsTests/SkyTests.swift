import CoreGraphics
import Testing
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("Sky")
struct SkyTests {
    @Test("Creates the sky dome with Three.js defaults")
    func createsSky() {
        let sky = Sky()
        #expect(sky.isSky)
        #expect(sky.type == "Sky")
        let geometry = sky.geometry as? BoxGeometry
        #expect(
            geometry?.parameters
                == BoxGeometry.Parameters(
                    width: 1,
                    height: 1,
                    depth: 1,
                    widthSegments: 1,
                    heightSegments: 1,
                    depthSegments: 1,
                )
        )
        let material = sky.material as? ShaderMaterial
        #expect(material?.name == "SkyShader")
        #expect(material?.side == BackSide)
        #expect(!(material?.depthWrite ?? true))
        #expect(material?.vertexShader == Sky.SkyShader.vertexShader)
        #expect(material?.fragmentShader == Sky.SkyShader.fragmentShader)
        #expect(material?.uniforms.count == 12)
    }

    @Test("Exposes the shader definition and uniform defaults")
    func shaderDefinition() {
        #expect(Sky.SkyShader.name == "SkyShader")
        let uniforms = Sky.SkyShader.uniforms
        #expect(uniforms.count == 12)
        #expect(uniforms["turbidity"]?.value as? CGFloat == 2)
        #expect(uniforms["rayleigh"]?.value as? CGFloat == 1)
        #expect(uniforms["mieCoefficient"]?.value as? CGFloat == 0.005)
        #expect(uniforms["mieDirectionalG"]?.value as? CGFloat == 0.8)
        let sunPosition = uniforms["sunPosition"]?.value as? Vector3
        #expect(sunPosition?.x == 0)
        #expect(sunPosition?.y == 0)
        #expect(sunPosition?.z == 0)
        #expect(uniforms["cloudScale"]?.value as? CGFloat == 0.0002)
        #expect(uniforms["cloudSpeed"]?.value as? CGFloat == 0.00002)
        #expect(uniforms["cloudCoverage"]?.value as? CGFloat == 0.4)
        #expect(uniforms["cloudDensity"]?.value as? CGFloat == 0.4)
        #expect(uniforms["cloudElevation"]?.value as? CGFloat == 0.5)
        #expect(uniforms["showSunDisc"]?.value as? CGFloat == 1)
        #expect(uniforms["time"]?.value as? CGFloat == 0)
    }

    @Test("Clones uniform values for each sky dome")
    func clonesUniforms() {
        let first = Sky()
        let second = Sky()
        let firstMaterial = first.material as! ShaderMaterial
        let secondMaterial = second.material as! ShaderMaterial
        firstMaterial.uniforms["turbidity"]?.value = CGFloat(3)
        if var sun = firstMaterial.uniforms["sunPosition"]?.value as? Vector3 {
            sun.set(1, 2, 3)
            firstMaterial.uniforms["sunPosition"]?.value = sun
        }
        #expect(secondMaterial.uniforms["turbidity"]?.value as? CGFloat == 2)
        let secondSun = secondMaterial.uniforms["sunPosition"]?.value as? Vector3
        #expect(secondSun?.x == 0)
        #expect(secondSun?.y == 0)
        #expect(secondSun?.z == 0)
        #expect(Sky.SkyShader.uniforms["turbidity"]?.value as? CGFloat == 2)
    }

    @Test("Exposes the shader stages")
    func shaderStages() {
        #expect(Sky.SkyShader.vertexShader.contains("uniform vec3 sunPosition;"))
        #expect(Sky.SkyShader.vertexShader.contains("vSunDirection = normalize( sunPosition );"))
        #expect(Sky.SkyShader.fragmentShader.contains("uniform float cloudCoverage;"))
        #expect(Sky.SkyShader.fragmentShader.contains("uniform float showSunDisc;"))
        #expect(Sky.SkyShader.fragmentShader.contains("#include <tonemapping_fragment>"))
        #expect(Sky.SkyShader.fragmentShader.contains("#include <colorspace_fragment>"))
        #expect(Sky.SkyShader.fragmentShader.contains("gl_FragColor = vec4( texColor, 1.0 );"))
    }

    @Test("Supports the documented sky setup")
    func documentedUsage() {
        let sky = Sky()
        sky.scale.setScalar(10000)
        let material = sky.material as! ShaderMaterial
        material.uniforms["sunPosition"]?.value = Vector3(0, 1000, 1000)
        material.uniforms["showSunDisc"]?.value = CGFloat(0)
        #expect(sky.scale.x == 10000)
        #expect(material.uniforms["showSunDisc"]?.value as? CGFloat == 0)
    }
}
