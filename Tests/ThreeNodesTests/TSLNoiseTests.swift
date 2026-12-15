import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeNodes

@MainActor
@Suite("TSLNoiseNodes")
struct TSLNoiseTests {
    @Test("Noise function nodes expose TSL signatures and emit MSL")
    func nodes() throws {
        #expect(hash2d.name == "hash2d")
        #expect(hash2d.returnType == "vec2")
        #expect(hash3d.returnType == "vec3")
        #expect(voronoi2d.returnType == "float")
        #expect(voronoi3d.returnType == "float")
        #expect(permute.returnType == "vec4")
        #expect(snoise.returnType == "float")
        #expect(snoiseVec3.returnType == "vec3")
        #expect(curlNoise.returnType == "vec3")

        let material = NodeMaterial()
        let p3 = vec3(positionLocal())
        let v = curlNoise.call(p3)
        let h2 = hash2d.call(vec2(positionLocal()))
        let h3 = hash3d.call(p3)
        _ = voronoi2d.call([vec2(positionLocal()), float(1)])
        _ = h2
        _ = h3
        material.colorNode = vec3(
            v,
            snoise.call(p3),
            snoiseVec3.call(p3).add(float(0.0)).x,
        )
        let program = try material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(program.source.contains("curlNoise"))
        #expect(program.source.contains("snoise_base_"))
        let material2 = NodeMaterial()
        material2.colorNode = vec3(
            voronoi2d.call([vec2(positionLocal()), float(1)]),
            voronoi3d.call([p3, float(1)]),
            permute.call(vec4(positionLocal(), 1)).x,
        )
        let program2 = try material2.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(program2.source.contains("voronoi2d"))
        #expect(program2.source.contains("voronoi3d"))
        _ = hash2d.call(vec2(positionLocal()))
        _ = hash3d.call(p3)
    }
}
