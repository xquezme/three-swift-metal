import Testing

@testable import ThreeMath

@Suite("Math addons")
struct MathAddonsTests {
    @Test("ImprovedNoise known values")
    func improvedNoise() {
        let noise = ImprovedNoise()
        #expect(noise.noise(0, 0, 0) == 0)
        #expect(abs(noise.noise(0.5, 0.5, 0.5) + 0.25) < 1e-6)
        #expect(abs(noise.noise(1.2, -2.3, 4.5) + 0.07063443) < 1e-5)
        #expect(noise.noise(1, 2, 3) == noise.noise(1, 2, 3))
    }

    @Test("Capsule geometry helpers")
    func capsule() {
        var capsule = Capsule(Vector3(0, 0, 0), Vector3(0, 2, 0), 1)
        var center = Vector3()
        capsule.getCenter(&center)
        #expect(center == Vector3(0, 1, 0))
        capsule.translate(Vector3(1, 0, 0))
        #expect(capsule.start == Vector3(1, 0, 0))
        #expect(capsule.end == Vector3(1, 2, 0))
        var copy = Capsule()
        copy.copy(capsule)
        #expect(copy == capsule)
        #expect(copy.clone() == capsule)
        copy.set(Vector3(0, 0, 0), Vector3(0, 1, 0), 1)
        let box = Box3(Vector3(-1, -1, -1), Vector3(1, 1, 1))
        #expect(copy.intersectsBox(box))
        let farBox = Box3(Vector3(10, 10, 10), Vector3(12, 12, 12))
        #expect(!copy.intersectsBox(farBox))
    }

    @Test("Lut color maps")
    func lut() {
        var lut = Lut("blackbody", 32)
        #expect(lut.isLut)
        #expect(lut.n == 32)
        #expect(lut.lut.count == 33)
        #expect(lut.getColor(0) == lut.lut[0])
        #expect(lut.getColor(1) == lut.lut[32])
        lut.setMin(-1)
        lut.setMax(1)
        #expect(lut.minV == -1 && lut.maxV == 1)
        #expect(lut.getColor(-1) == lut.lut[0])
        #expect(lut.getColor(1) == lut.lut[32])
        #expect(lut.getColor(-1) == lut.getColor(-5))
        #expect(ColorMapKeywords.rainbow.count == 5)
        #expect(ColorMapKeywords.cooltowarm.count == 5)
        #expect(ColorMapKeywords.grayscale.count == 5)
        var copy = Lut("rainbow", 8)
        copy.copy(lut)
        #expect(copy.lut.count == lut.lut.count)
        copy.addColorMap("custom", [ColorMapStop(0, 0x000000), ColorMapStop(1, 0xFFFFFF)])
        copy.setColorMap("custom", 4)
        #expect(copy.lut.count == 5)
        #expect(copy.map.count == 2)
        var assigned = Lut("rainbow", 4)
        assigned.set(lut)
        #expect(assigned.lut.count == lut.lut.count)
    }
}
