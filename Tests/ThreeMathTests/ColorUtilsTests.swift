import Testing

@testable import ThreeMath

@Suite("ColorUtils")
struct ColorUtilsTests {
    @Test("setKelvin")
    func setKelvin() {
        withColorManagementTestLock {
            var color = Color()
            ColorUtils.setKelvin(&color, 1900)
            #expect(color.r > color.g && color.g > color.b && color.b == 0)
            ColorUtils.setKelvin(&color, 6500)
            #expect(color.r > 0.9 && color.g > 0.9 && color.b > 0.9)

            var atMin = Color()
            ColorUtils.setKelvin(&atMin, 1000)
            ColorUtils.setKelvin(&color, 500)
            #expect(color == atMin)

            var atMax = Color()
            ColorUtils.setKelvin(&atMax, 40000)
            ColorUtils.setKelvin(&color, 50000)
            #expect(color == atMax)

            ColorUtils.setKelvin(&color, 10000)
            #expect(color.b > color.r)
        }
    }
}
