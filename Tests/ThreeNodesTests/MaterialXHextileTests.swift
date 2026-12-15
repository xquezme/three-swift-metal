import Testing
import ThreeCore
import ThreeMath
import ThreeNodes

@MainActor
@Suite("MaterialXHextile")
struct MaterialXHextileTests {
    @Test("Emits hextile coordinate sampling shader code")
    func hextileCoordEmission() throws {
        let coord = uv()
        let sample = mxHextileCoord(
            coord: coord,
            rotation: float(0.5),
            rotationRange: vec2(-1, 1),
            scale: float(0.25),
            scaleRange: vec2(0.5, 1.5),
            offset: float(0.5),
            offsetRange: vec2(-0.5, 0.5),
        )
        #expect(sample.coords.count == 3)
        #expect(sample.ddx.count == 3)
        #expect(sample.ddy.count == 3)
        let material = MeshBasicNodeMaterial()
        material.colorNode = sample.weights
        material.fragmentNode = vec4(
            sample.coords[0].add(sample.coords[1]).add(sample.coords[2]).x,
            sample.coords[0].y,
            sample.ddx[0].add(sample.ddy[0]).x,
            sample.ddy[0].y,
        )
        let program = try material.buildShaderProgram()
        #expect(program.errors.isEmpty)
        #expect(program.source.contains("fract"))
        #expect(program.source.contains("floor"))
        #expect(program.source.contains("step"))
        #expect(program.source.contains("dfdx"))
        #expect(program.source.contains("dfdy"))
        #expect(program.source.contains("sin"))
        #expect(program.source.contains("cos"))
    }

    @Test("Emits hextile blend weight shader code")
    func hextileWeightsEmission() throws {
        let weights = mxHextileComputeBlendWeights(
            luminanceWeights: vec3(0.3, 0.4, 0.3),
            tileWeights: vec3(0.8, 0.6, 0.7),
            falloff: float(0.4),
        )
        let material = MeshBasicNodeMaterial()
        material.colorNode = weights
        let program = try material.buildShaderProgram()
        #expect(program.errors.isEmpty)
        #expect(program.source.contains("pow"))
        #expect(program.source.contains("step"))
        #expect(program.source.contains("mix"))
        #expect(program.errors.isEmpty)
    }
}
