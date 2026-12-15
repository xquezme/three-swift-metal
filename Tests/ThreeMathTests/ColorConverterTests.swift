import CoreGraphics
import Testing

@testable import ThreeMath

@Suite("ColorConverter")
struct ColorConverterTests {
    @Test("setHSV achromatic colors")
    func setHSVAchromatic() {
        withColorManagementTestLock {
            var color = Color()
            let result = ColorConverter.setHSV(&color, 0, 0, 0)
            #expect(result == color)
            #expect(color.toArray() == [0, 0, 0])
            #expect(ColorConverter.setHSV(&color, 0.5, 1, 0).toArray() == [0, 0, 0])
            #expect(ColorConverter.setHSV(&color, 0.5, 0, 1).toArray() == [1, 1, 1])
            #expect(ColorConverter.setHSV(&color, 0.5, 0, 0.5).toArray() == [0.5, 0.5, 0.5])
        }
    }

    @Test("getHSV achromatic colors")
    func getHSVAchromatic() {
        withColorManagementTestLock {
            var target = ColorConverter.HSV()
            ColorConverter.getHSV(Color(0, 0, 0), &target)
            #expect(target == ColorConverter.HSV(h: 0, s: 0, v: 0))
            ColorConverter.getHSV(Color(1, 1, 1), &target)
            #expect(target.h == 0 && target.s == 0 && abs(target.v - 1) < 1e-6)
            ColorConverter.getHSV(Color(0.5, 0.5, 0.5), &target)
            #expect(target.h == 0 && target.s == 0 && abs(target.v - 0.5) < 1e-6)
        }
    }

    @Test("primary colors")
    func primaryColors() {
        withColorManagementTestLock {
            let colors = [Color(1, 0, 0), Color(0, 1, 0), Color(0, 0, 1)]
            for index in 0..<colors.count {
                var color = Color()
                ColorConverter.setHSV(&color, CGFloat(index) / 3, 1, 1)
                #expect(abs(color.r - colors[index].r) < 1e-6)
                #expect(abs(color.g - colors[index].g) < 1e-6)
                #expect(abs(color.b - colors[index].b) < 1e-6)
                var target = ColorConverter.HSV()
                ColorConverter.getHSV(colors[index], &target)
                #expect(abs(target.h - CGFloat(index) / 3) < 1e-5)
                #expect(abs(target.s - 1) < 1e-5)
                #expect(abs(target.v - 1) < 1e-5)
            }
        }
    }

    @Test("clamping and hue wrapping")
    func clampingAndHueWrapping() {
        withColorManagementTestLock {
            var color = Color()
            #expect(ColorConverter.setHSV(&color, 0.5, 1, -1).toArray() == [0, 0, 0])
            #expect(ColorConverter.setHSV(&color, 0.5, -1, 2).toArray() == [1, 1, 1])
            #expect(ColorConverter.setHSV(&color, 0, 2, 2).toArray() == [1, 0, 0])
            var expected = Color()
            ColorConverter.setHSV(&expected, 0.25, 0.5, 0.75)
            #expect(ColorConverter.setHSV(&color, 1.25, 0.5, 0.75) == expected)
            #expect(ColorConverter.setHSV(&color, -0.75, 0.5, 0.75) == expected)
        }
    }

    @Test("round trip")
    func roundTrip() {
        withColorManagementTestLock {
            for hsv in [
                ColorConverter.HSV(h: 0.1, s: 0.5, v: 0.75),
                ColorConverter.HSV(h: 0.6, s: 0.8, v: 0.2),
            ] {
                var color = Color()
                ColorConverter.setHSV(&color, hsv.h, hsv.s, hsv.v)
                var result = ColorConverter.HSV()
                ColorConverter.getHSV(color, &result)
                #expect(abs(result.h - hsv.h) < 1e-5)
                #expect(abs(result.s - hsv.s) < 1e-5)
                #expect(abs(result.v - hsv.v) < 1e-5)
            }
        }
    }

    @Test("working color space")
    func workingColorSpace() {
        withColorManagementTestLock {
            var color = Color()
            color.setRGB(0.5, 0.5, 0.5, SRGBColorSpace)
            var hsv = ColorConverter.HSV()
            ColorConverter.getHSV(color, &hsv)
            #expect(abs(hsv.v - 0.21404114048223255) < 1e-5)
            var restored = Color()
            ColorConverter.setHSV(&restored, hsv.h, hsv.s, hsv.v)
            #expect(abs(restored.r - color.r) < 1e-6)
            var gray = color
            ColorConverter.setHSV(&gray, 0, 0, 0.5)
            #expect(gray.toArray() == [0.5, 0.5, 0.5])
        }
    }
}
