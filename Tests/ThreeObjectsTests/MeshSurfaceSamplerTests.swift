import CoreGraphics
import Testing
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("MeshSurfaceSampler")
struct MeshSurfaceSamplerTests {
    private func makeMesh() -> Mesh {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3))
        geometry.setAttribute("normal", Float32BufferAttribute([0, 0, 1, 0, 0, 1, 0, 0, 1], 3))
        geometry.setAttribute("color", Float32BufferAttribute([1, 0, 0, 0, 1, 0, 0, 0, 1], 3))
        geometry.setAttribute("uv", Float32BufferAttribute([0, 0, 1, 0, 0, 1], 2))
        geometry.setIndex([0, 1, 2])
        return Mesh(geometry, MeshBasicMaterial(parameters: .init(color: 0xffffff)))
    }

    @Test("Builds distribution and samples deterministic point")
    func deterministicSample() {
        let mesh = makeMesh()
        let sampler = MeshSurfaceSampler(mesh)
        var values: [CGFloat] = [0.2, 0.2, 0.3]
        sampler.setRandomGenerator { values.removeFirst() }
        sampler.build()
        #expect(sampler.distribution?.count == 1)
        #expect(abs((sampler.distribution?.first ?? 0) - 0.5) < 1e-5)
        var position = Vector3()
        var normal = Vector3()
        var color = Color()
        var uv = Vector2()
        sampler.sample(&position, &normal, &color, &uv)
        #expect(abs(position.x - 0.3) < 1e-5)
        #expect(abs(position.y - 0.5) < 1e-5)
        #expect(abs(position.z) < 1e-5)
        #expect(abs(normal.z - 1) < 1e-5)
        #expect(abs(color.r - 0.2) < 1e-5)
        #expect(abs(color.g - 0.3) < 1e-5)
        #expect(abs(color.b - 0.5) < 1e-5)
        #expect(abs(uv.x - 0.3) < 1e-5)
        #expect(abs(uv.y - 0.5) < 1e-5)
    }

    @Test("Supports position-only, weight, and random generator APIs")
    func overloadsAndWeights() {
        let mesh = makeMesh()
        let sampler = MeshSurfaceSampler(mesh)
        sampler.setWeightAttribute("uv")
        sampler.setRandomGenerator { 0.1 }
        sampler.build()
        #expect(sampler.weightAttribute != nil)
        var position = Vector3()
        sampler.sample(&position)
        #expect(position.x >= 0 && position.y >= 0 && position.x + position.y <= 1.001)
        var normal = Vector3()
        sampler.sample(&position, &normal)
        #expect(normal.z > 0.99)
        var positionOnly = Vector3()
        sampler.setWeightAttribute(nil).setRandomGenerator { 0.25 }
        sampler.sample(&positionOnly)
        #expect(positionOnly.x >= 0)
        #expect(MeshSurfaceSampler(mesh).setWeightAttribute(nil).weightAttribute == nil)
    }
}
