import CoreGraphics
import Testing
import ThreeMath

@Suite("SimplexNoise")
struct SimplexNoiseTests {
    private func deterministicNoise() -> SimplexNoise {
        var counter = 0
        return SimplexNoise(random: {
            let value = CGFloat((counter * 73) % 256) / 256
            counter += 1
            return value
        })
    }

    @Test("Builds the gradient, permutation, and simplex tables")
    func tables() {
        let noise = deterministicNoise()
        #expect(noise.grad3.count == 12)
        #expect(noise.grad4.count == 32)
        #expect(noise.simplex.count == 64)
        #expect(noise.p.count == 256)
        #expect(noise.perm.count == 512)
        #expect(Array(noise.p.prefix(5)) == [0, 73, 146, 219, 36])
        #expect(Array(noise.perm.prefix(5)) == [0, 73, 146, 219, 36])
        #expect(noise.perm[256] == noise.perm[0])
        #expect(noise.perm[511] == noise.perm[255])
    }

    @Test("Matches the reference 2D noise values")
    func noise2D() {
        let noise = deterministicNoise()
        #expect(abs(noise.noise(0.5, 0.25) - 0.54750347) < 1e-4)
        #expect(abs(noise.noise(-1.2, 3.4) - 0.18862162) < 1e-4)
        #expect(abs(noise.noise(12.34, -5.67) + 0.44207112) < 1e-4)
    }

    @Test("Matches the reference 3D noise values")
    func noise3D() {
        let noise = deterministicNoise()
        #expect(abs(noise.noise3d(0.5, 0.25, 0.75) - 0.006834375) < 1e-4)
        #expect(abs(noise.noise3d(-1.2, 3.4, -2.5) + 0.1706) < 1e-4)
        #expect(abs(noise.noise3d(12.34, -5.67, 8.9) - 0.21547035) < 1e-4)
    }

    @Test("Matches the reference 4D noise values")
    func noise4D() {
        let noise = deterministicNoise()
        #expect(abs(noise.noise4d(0.5, 0.25, 0.75, 0.125) + 0.30125186) < 1e-4)
        #expect(abs(noise.noise4d(-1.2, 3.4, -2.5, 1.1) - 0.2827664) < 1e-4)
        #expect(abs(noise.noise4d(12.34, -5.67, 8.9, -3.2) + 0.13834165) < 1e-4)
    }

    @Test("Produces deterministic values and stays within the noise range")
    func deterministicRange() {
        let first = SimplexNoise(random: { 0.5 })
        let second = SimplexNoise(random: { 0.5 })
        #expect(first.noise(0.3, -0.7) == second.noise(0.3, -0.7))
        #expect(first.noise3d(0.3, -0.7, 1.9) == second.noise3d(0.3, -0.7, 1.9))
        #expect(first.noise4d(0.3, -0.7, 1.9, 0.2) == second.noise4d(0.3, -0.7, 1.9, 0.2))
        var generator = SystemRandomNumberGenerator()
        let randomNoise = SimplexNoise(random: { CGFloat.random(in: 0..<1, using: &generator) })
        for index in 0..<32 {
            let value = CGFloat(index) * 0.37
            let n2 = randomNoise.noise(value, -value)
            let n3 = randomNoise.noise3d(value, -value, value * 0.5)
            let n4 = randomNoise.noise4d(value, -value, value * 0.5, value * 0.25)
            #expect(n2 >= -1 && n2 <= 1)
            #expect(n3 >= -1 && n3 <= 1)
            #expect(n4 >= -1 && n4 <= 1)
        }
        #expect(first.noise(0, 0) == 0)
        #expect(first.noise3d(0, 0, 0) == 0)
    }
}
