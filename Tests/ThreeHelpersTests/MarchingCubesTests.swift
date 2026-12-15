import CoreGraphics
import Testing
import ThreeCore
import ThreeHelpers
import ThreeMaterials
import ThreeMath

@MainActor
@Suite("MarchingCubes")
struct MarchingCubesTests {
    @Test("Builds metaball surface geometry")
    func metaballs() {
        let material = MeshStandardMaterial()
        let cubes = MarchingCubes(resolution: 14, material: material, maxPolyCount: 20000)
        #expect(cubes.isMarchingCubes)
        #expect(cubes.type == "MarchingCubes")
        #expect(cubes.size == 14 && cubes.size3 == 14 * 14 * 14)
        cubes.addBall(ballx: 0.5, bally: 0.5, ballz: 0.5, strength: 0.5, subtract: 12, colors: Color(0xff0000))
        cubes.update()
        #expect(cubes.count > 0)
        #expect(cubes.count % 3 == 0)
        #expect(cubes.geometry.attributes["position"] != nil)
        #expect((cubes.geometry.attributes["position"]?.count ?? 0) == cubes.count)
        #expect(cubes.geometry.drawRange.count >= CGFloat(cubes.count))

        cubes.reset()
        cubes.addPlaneX(strength: 0.5, subtract: 12)
        cubes.update()
        #expect(cubes.count >= 0)

        let uvCubes = MarchingCubes(
            resolution: 10,
            material: material,
            enableUvs: true,
            enableColors: true,
            maxPolyCount: 20000,
        )
        uvCubes.addBall(0.5, 0.5, 0.5, 0.5, 12, colors: Color(0x00ff00))
        uvCubes.update()
        #expect(uvCubes.geometry.attributes["uv"] != nil)
        #expect(uvCubes.geometry.attributes["color"] != nil)
        #expect(uvCubes.count > 0)
    }
}
