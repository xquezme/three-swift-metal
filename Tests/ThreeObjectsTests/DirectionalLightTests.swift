import Testing
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("DirectionalLight")
struct DirectionalLightTests {
    private func makeLights() -> [DirectionalLight] {
        [
            DirectionalLight(),
            DirectionalLight(0xaaaaaa),
            DirectionalLight(0xaaaaaa, 0.8),
        ]
    }

    @Test("Extending")
    func extending() {
        let object = DirectionalLight()
        let base: Light = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = DirectionalLight()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = DirectionalLight()
        #expect(object.type == "DirectionalLight")
    }

    @Test("isDirectionalLight")
    func isDirectionalLight() {
        let object = DirectionalLight()
        #expect(object.isDirectionalLight)
    }

    @Test("defaults")
    func defaults() {
        let light = DirectionalLight()
        #expect(light.position.equals(Object3D.DEFAULT_UP))
        #expect(light.target.parent == nil)
        #expect(light.shadow.isDirectionalLightShadow)
        #expect(light.shadow.camera.coordinateSystem == WebGLCoordinateSystem)
    }

    @Test("dispose")
    func dispose() {
        let object = DirectionalLight()
        object.dispose()
    }

    @Test("copy")
    func copy() {
        let source = DirectionalLight(0x123456, 2)
        source.target.position.set(1, 2, 3)
        source.shadow.mapSize.set(1024, 1024)
        source.shadow.bias = 0.5
        let copy = source.clone()
        #expect(copy.target !== source.target)
        #expect(copy.target.position.equals(Vector3(1, 2, 3)))
        #expect(copy.shadow !== source.shadow)
        #expect(copy.shadow.mapSize.equals(Vector2(1024, 1024)))
        #expect(copy.shadow.bias == 0.5)
    }

    @Test("shadow updateMatrices")
    func shadowUpdateMatrices() {
        let light = DirectionalLight()
        light.position.set(5, 10, 5)
        light.target.position.set(0, 0, 0)
        light.updateMatrixWorld(true)
        light.target.updateMatrixWorld(true)
        light.shadow.updateMatrices(light)
        #expect(light.shadow.camera.position.equals(Vector3(5, 10, 5)))
        #expect(light.shadow.matrix.determinant() != 0)
    }

    @Test("Standard light tests")
    func standardLightTests() {
        for light in makeLights() {
            expectStandardLightTests(light) { DirectionalLight($0, 1) }
        }
    }
}
