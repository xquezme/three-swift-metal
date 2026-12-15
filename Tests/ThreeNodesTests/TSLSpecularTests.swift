import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeMath
import ThreeNodes

@MainActor
@Suite("TSLSpecularHelpers")
struct TSLSpecularTests {
    @Test("Specular BRDF helper nodes build")
    func helpers() throws {
        let p = vec3(positionLocal())
        let v = normalize(vec3(float(0), float(0), float(1)))
        let r = float(0.5)
        let sample = ggxReflectionSample(
            p,
            v,
            r,
            float(0.0),
            vec3(float(0.8), float(0.2), float(0.1)),
            vec4(float(0.3), float(0.7), float(0), float(0)),
        )
        let material = NodeMaterial()
        material.colorNode = sample.values["sampleWeight"]!
            .add(vec3(D_GTR.call([r, float(0.9), float(2)])))
            .add(vec3(SmithG.call([float(0.8), r])))
            .add(vec3(GeometryTerm.call([float(0.8), float(0.9), r])))
            .add(F_Schlick.call([vec3(float(0.04), float(0.04), float(0.04)), float(0.5), float(1)]))
            .add(vec3(getSpecularDominantFactor.call([float(0.8), r])))
            .add(equirectUvToDir.call([vec2(float(0.5), float(0.5))]))
            .add(vec3(equirectDirPdf.call([p])))
            .add(vec3(misPowerHeuristic.call([float(0.5), float(0.5)])))
        let program = try material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(program.source.contains("GeometryTerm"))
        #expect(program.source.contains("F_Schlick"))
        #expect(program.source.contains("D_GTR"))
        #expect(program.source.contains("equirectUvToDir"))
        #expect(ENV_RAY_LENGTH == 1e4)
        #expect(ENV_RAY_LENGTH_THRESHOLD == 1e3)
        let members = ggxReflectionStructType.membersLayout.map(\.name)
        #expect(members == ["reflectDir", "sampleWeight", "pdf", "NdotV", "alpha", "f90", "f0"])
    }
}
