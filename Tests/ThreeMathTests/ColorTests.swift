import CoreGraphics
import Foundation
import Testing

@testable import ThreeMath

private func fixed3(_ value: CGFloat) -> String {
    String(format: "%.3f", locale: Locale(identifier: "en_US_POSIX"), Double(value))
}

@Suite("Color")
struct ColorTests {
    @Test("Instancing")
    func instancing() {
        withColorManagement(false) {
            var c = Color()
            #expect(c.r != 0)
            #expect(c.g != 0)
            #expect(c.b != 0)

            c = Color(1, 1, 1)
            #expect(c.r == 1)
            #expect(c.g == 1)
            #expect(c.b == 1)
        }
    }

    @Test("Color.NAMES")
    func colorNames() {
        withColorManagement(false) {
            #expect(Color.NAMES["aliceblue"] == 0xF0F8FF)
        }
    }

    @Test("isColor")
    func isColor() {
        withColorManagement(false) {
            let a = Color()
            #expect(a.isColor)
        }
    }

    @Test("set")
    func set() {
        withColorManagement(false) {
            var a = Color()
            let b = Color(0.5, 0, 0)
            let c = Color(0xFF0000)
            let d = Color(0, 1.0, 0)
            let e = Color(0.5, 0.5, 0.5)

            a.set(b)
            #expect(a.equals(b))

            a.set(0xFF0000)
            #expect(a.equals(c))

            a.set("rgb(0,255,0)")
            #expect(a.equals(d))

            a.set(0.5, 0.5, 0.5)
            #expect(a.equals(e))
        }
    }

    @Test("setScalar")
    func setScalar() {
        withColorManagement(false) {
            var c = Color()
            c.setScalar(0.5)
            #expect(c.r == 0.5)
            #expect(c.g == 0.5)
            #expect(c.b == 0.5)
        }
    }

    @Test("setHex")
    func setHex() {
        withColorManagement(false) {
            var c = Color()
            c.setHex(0xFA8072)
            #expect(c.getHex() == 0xFA8072)
            #expect(c.r == CGFloat(0xFA) / 0xFF)
            #expect(c.g == CGFloat(0x80) / 0xFF)
            #expect(c.b == CGFloat(0x72) / 0xFF)
        }
    }

    @Test("setRGB")
    func setRGB() {
        withColorManagement(true) {
            var c = Color()

            c.setRGB(0.3, 0.5, 0.7)
            expectClose(c.r, 0.3)
            expectClose(c.g, 0.5)
            expectClose(c.b, 0.7)

            c.setRGB(0.3, 0.5, 0.7, SRGBColorSpace)
            #expect(fixed3(c.r) == "0.073")
            #expect(fixed3(c.g) == "0.214")
            #expect(fixed3(c.b) == "0.448")
        }
    }

    @Test("setHSL")
    func setHSL() {
        withColorManagement(false) {
            var c = Color()
            var hsl = Color.HSL()
            c.setHSL(0.75, 1.0, 0.25)
            c.getHSL(&hsl)

            expectClose(hsl.h, 0.75)
            expectClose(hsl.s, 1.00)
            expectClose(hsl.l, 0.25)
        }
    }

    @Test("setStyle")
    func setStyle() {
        withColorManagement(false) {
            var a = Color()

            var b = Color(8 / 255, 25 / 255, 178 / 255)
            a.setStyle("rgb(8,25,178)")
            #expect(a.equals(b))

            b = Color(8 / 255, 25 / 255, 178 / 255)
            a.setStyle("rgba(8,25,178,200)")
            #expect(a.equals(b))

            var hsl = Color.HSL()
            a.setStyle("hsl(270,50%,75%)")
            a.getHSL(&hsl)
            expectClose(hsl.h, 0.75)
            expectClose(hsl.s, 0.5)
            expectClose(hsl.l, 0.75)

            hsl = Color.HSL()
            a.setStyle("hsl(270,50%,75%)")
            a.getHSL(&hsl)
            expectClose(hsl.h, 0.75)
            expectClose(hsl.s, 0.5)
            expectClose(hsl.l, 0.75)

            a.setStyle("#F8A")
            #expect(a.r == CGFloat(0xFF) / 255)
            #expect(a.g == CGFloat(0x88) / 255)
            #expect(a.b == CGFloat(0xAA) / 255)

            a.setStyle("#F8ABC1")
            #expect(a.r == CGFloat(0xF8) / 255)
            #expect(a.g == CGFloat(0xAB) / 255)
            #expect(a.b == CGFloat(0xC1) / 255)

            a.setStyle("aliceblue")
            #expect(a.r == CGFloat(0xF0) / 255)
            #expect(a.g == CGFloat(0xF8) / 255)
            #expect(a.b == CGFloat(0xFF) / 255)
        }
    }

    @Test("setColorName")
    func setColorName() {
        withColorManagement(false) {
            var c = Color()
            let res = c.setColorName("aliceblue")
            #expect(c.getHex() == 0xF0F8FF)
            #expect(c == res)
        }
    }

    @Test("clone")
    func clone() {
        withColorManagement(false) {
            let c = Color("teal")
            let c2 = c.clone()
            #expect(c2.getHex() == 0x008080)
        }
    }

    @Test("copy")
    func copy() {
        withColorManagement(false) {
            let a = Color("teal")
            var b = Color()
            b.copy(a)
            #expect(b.r == 0)
            #expect(b.g == CGFloat(0x80) / 255)
            #expect(b.b == CGFloat(0x80) / 255)
        }
    }

    @Test("copySRGBToLinear")
    func copySRGBToLinear() {
        withColorManagement(false) {
            var c = Color()
            var c2 = Color()
            c2.setRGB(0.3, 0.5, 0.9)
            c.copySRGBToLinear(c2)
            expectClose(c.r, 0.07323895587043372)
            expectClose(c.g, 0.2140411404715882)
            expectClose(c.b, 0.7874122893910657)
        }
    }

    @Test("copyLinearToSRGB")
    func copyLinearToSRGB() {
        withColorManagement(false) {
            var c = Color()
            var c2 = Color()
            c2.setRGB(0.09, 0.25, 0.81)
            c.copyLinearToSRGB(c2)
            expectClose(c.r, 0.33183623133043544)
            expectClose(c.g, 0.5371042026626895)
            expectClose(c.b, 0.9113219120642658)
        }
    }

    @Test("convertSRGBToLinear")
    func convertSRGBToLinear() {
        withColorManagement(false) {
            var c = Color()
            c.setRGB(0.3, 0.5, 0.9)
            c.convertSRGBToLinear()
            expectClose(c.r, 0.07323895587043372)
            expectClose(c.g, 0.2140411404715882)
            expectClose(c.b, 0.7874122893910657)
        }
    }

    @Test("convertLinearToSRGB")
    func convertLinearToSRGB() {
        withColorManagement(false) {
            var c = Color()
            c.setRGB(4, 9, 16)
            c.convertLinearToSRGB()
            expectClose(c.r, 1.8247789223497013)
            expectClose(c.g, 2.5804036531727284)
            expectClose(c.b, 3.294354309867492)
        }
    }

    @Test("getHex")
    func getHex() {
        withColorManagement(false) {
            let c = Color("red")
            #expect(c.getHex() == 0xFF0000)
        }
    }

    @Test("getHexString")
    func getHexString() {
        withColorManagement(false) {
            let c = Color("tomato")
            #expect(c.getHexString() == "ff6347")
        }
    }

    @Test("getHSL")
    func getHSL() {
        withColorManagement(false) {
            let c = Color(0x80ffff)
            var hsl = Color.HSL()
            c.getHSL(&hsl)

            #expect(abs(hsl.h - 0.5) <= eps)
            #expect(abs(hsl.s - 1.0) <= eps)
            #expect((hsl.l * 100).rounded() / 100 == 0.75)
        }
    }

    @Test("getRGB")
    func getRGB() {
        withColorManagement(true) {
            let c = Color("plum")
            var t = Color()

            c.getRGB(&t)
            #expect(fixed3(t.r) == "0.723")
            #expect(fixed3(t.g) == "0.352")
            #expect(fixed3(t.b) == "0.723")

            c.getRGB(&t, SRGBColorSpace)
            #expect(fixed3(t.r) == fixed3(CGFloat(221) / 255))
            #expect(fixed3(t.g) == fixed3(CGFloat(160) / 255))
            #expect(fixed3(t.b) == fixed3(CGFloat(221) / 255))
        }
    }

    @Test("getStyle")
    func getStyle() {
        withColorManagement(true) {
            let c = Color("plum")
            #expect(c.getStyle() == "rgb(221,160,221)")
        }
    }

    @Test("offsetHSL")
    func offsetHSL() {
        withColorManagement(false) {
            var a = Color("hsl(120,50%,50%)")
            let b = Color(0.36, 0.84, 0.648)

            a.offsetHSL(0.1, 0.1, 0.1)
            #expect(abs(a.r - b.r) <= eps)
            #expect(abs(a.g - b.g) <= eps)
            #expect(abs(a.b - b.b) <= eps)
        }
    }

    @Test("add")
    func add() {
        withColorManagement(false) {
            var a = Color(0x0000FF)
            let b = Color(0xFF0000)
            let c = Color(0xFF00FF)

            a.add(b)
            #expect(a.equals(c))
        }
    }

    @Test("addColors")
    func addColors() {
        withColorManagement(false) {
            let a = Color(0x0000FF)
            let b = Color(0xFF0000)
            let c = Color(0xFF00FF)
            var d = Color()

            d.addColors(a, b)
            #expect(d.equals(c))
        }
    }

    @Test("addScalar")
    func addScalar() {
        withColorManagement(false) {
            var a = Color(0.1, 0.0, 0.0)
            let b = Color(0.6, 0.5, 0.5)

            a.addScalar(0.5)
            #expect(a.equals(b))
        }
    }

    @Test("sub")
    func sub() {
        withColorManagement(false) {
            var a = Color(0x0000CC)
            let b = Color(0xFF0000)
            let c = Color(0x0000AA)

            a.sub(b)
            #expect(a.getHex() == 0xCC)

            a.sub(c)
            #expect(a.getHex() == 0x22)
        }
    }

    @Test("multiply")
    func multiply() {
        withColorManagement(false) {
            var a = Color(1, 0, 0.5)
            let b = Color(0.5, 1, 0.5)
            let c = Color(0.5, 0, 0.25)

            a.multiply(b)
            #expect(a.equals(c))
        }
    }

    @Test("multiplyScalar")
    func multiplyScalar() {
        withColorManagement(false) {
            var a = Color(0.25, 0, 0.5)
            let b = Color(0.5, 0, 1)

            a.multiplyScalar(2)
            #expect(a.equals(b))
        }
    }

    @Test("lerp")
    func lerp() {
        withColorManagement(false) {
            var c = Color()
            let c2 = Color()
            c.setRGB(0, 0, 0)
            c.lerp(c2, 0.2)
            expectClose(c.r, 0.2)
            expectClose(c.g, 0.2)
            expectClose(c.b, 0.2)
        }
    }

    @Test("equals")
    func equals() {
        withColorManagement(false) {
            let a = Color(0.5, 0.0, 1.0)
            let b = Color(0.5, 1.0, 0.0)

            #expect(a.r == b.r)
            #expect(a.g != b.g)
            #expect(a.b != b.b)

            #expect(!a.equals(b))
            #expect(!b.equals(a))

            var c = a
            c.copy(b)
            #expect(c.r == b.r)
            #expect(c.g == b.g)
            #expect(c.b == b.b)
            #expect(c.equals(b))
            #expect(b.equals(c))
        }
    }

    @Test("fromArray")
    func fromArray() {
        withColorManagement(false) {
            var a = Color()
            let array: [CGFloat] = [0.5, 0.6, 0.7, 0, 1, 0]

            a.fromArray(array)
            #expect(a.r == 0.5)
            #expect(a.g == 0.6)
            #expect(a.b == 0.7)

            a.fromArray(array, 3)
            #expect(a.r == 0)
            #expect(a.g == 1)
            #expect(a.b == 0)
        }
    }

    @Test("toArray")
    func toArray() {
        withColorManagement(false) {
            let r: CGFloat = 0.5
            let g: CGFloat = 1.0
            let b: CGFloat = 0.0
            let a = Color(r, g, b)

            var array = a.toArray()
            #expect(array[0] == r)
            #expect(array[1] == g)
            #expect(array[2] == b)

            array = []
            a.toArray(&array)
            #expect(array[0] == r)
            #expect(array[1] == g)
            #expect(array[2] == b)

            array = []
            a.toArray(&array, 1)
            #expect(array.count == 4)
            #expect(array[0] == 0)
            #expect(array[1] == r)
            #expect(array[2] == g)
            #expect(array[3] == b)
        }
    }

    @Test("toJSON")
    func toJSON() {
        withColorManagement(false) {
            let a = Color(0.0, 0.0, 0.0)
            let b = Color(0.0, 0.5, 0.0)
            let c = Color(1.0, 0.0, 0.0)
            let d = Color(1.0, 1.0, 1.0)

            #expect(a.toJSON() == 0x000000)
            #expect(b.toJSON() == 0x008000)
            #expect(c.toJSON() == 0xFF0000)
            #expect(d.toJSON() == 0xFFFFFF)
        }
    }

    @Test("copyHex")
    func copyHex() {
        withColorManagement(false) {
            var c = Color()
            let c2 = Color(0xF5FFFA)
            c.copy(c2)
            #expect(c.getHex() == c2.getHex())
        }
    }

    @Test("copyColorString")
    func copyColorString() {
        withColorManagement(false) {
            var c = Color()
            let c2 = Color("ivory")
            c.copy(c2)
            #expect(c.getHex() == c2.getHex())
        }
    }

    @Test("setWithNum")
    func setWithNum() {
        withColorManagement(false) {
            var c = Color()
            c.set(0xFF0000)
            #expect(c.r == 1)
            #expect(c.g == 0)
            #expect(c.b == 0)
        }
    }

    @Test("setWithString")
    func setWithString() {
        withColorManagement(false) {
            var c = Color()
            c.set("silver")
            #expect(c.getHex() == 0xC0C0C0)
        }
    }

    @Test("setStyleRGBRed")
    func setStyleRGBRed() {
        withColorManagement(false) {
            var c = Color()
            c.setStyle("rgb(255,0,0)")
            #expect(c.r == 1)
            #expect(c.g == 0)
            #expect(c.b == 0)
        }
    }

    @Test("setStyleRGBARed")
    func setStyleRGBARed() {
        withColorManagement(false) {
            var c = Color()
            c.setStyle("rgba(255,0,0,0.5)")
            #expect(c.r == 1)
            #expect(c.g == 0)
            #expect(c.b == 0)
        }
    }

    @Test("setStyleRGBRedWithSpaces")
    func setStyleRGBRedWithSpaces() {
        withColorManagement(false) {
            var c = Color()
            c.setStyle("rgb( 255 , 0,   0 )")
            #expect(c.r == 1)
            #expect(c.g == 0)
            #expect(c.b == 0)
        }
    }

    @Test("setStyleRGBARedWithSpaces")
    func setStyleRGBARedWithSpaces() {
        withColorManagement(false) {
            var c = Color()
            c.setStyle("rgba( 255,  0,  0  , 1 )")
            #expect(c.r == 1)
            #expect(c.g == 0)
            #expect(c.b == 0)
        }
    }

    @Test("setStyleRGBPercent")
    func setStyleRGBPercent() {
        withColorManagement(false) {
            var c = Color()
            c.setStyle("rgb(100%,50%,10%)")
            #expect(c.r == 1)
            #expect(c.g == 0.5)
            #expect(c.b == 0.1)
        }
    }

    @Test("setStyleRGBAPercent")
    func setStyleRGBAPercent() {
        withColorManagement(false) {
            var c = Color()
            c.setStyle("rgba(100%,50%,10%, 0.5)")
            #expect(c.r == 1)
            #expect(c.g == 0.5)
            #expect(c.b == 0.1)
        }
    }

    @Test("setStyleRGBPercentWithSpaces")
    func setStyleRGBPercentWithSpaces() {
        withColorManagement(false) {
            var c = Color()
            c.setStyle("rgb( 100% ,50%  , 10% )")
            #expect(c.r == 1)
            #expect(c.g == 0.5)
            #expect(c.b == 0.1)
        }
    }

    @Test("setStyleRGBAPercentWithSpaces")
    func setStyleRGBAPercentWithSpaces() {
        withColorManagement(false) {
            var c = Color()
            c.setStyle("rgba( 100% ,50%  ,  10%, 0.5 )")
            #expect(c.r == 1)
            #expect(c.g == 0.5)
            #expect(c.b == 0.1)
        }
    }

    @Test("setStyleRGBPercentWithDecimals")
    func setStyleRGBPercentWithDecimals() {
        withColorManagement(false) {
            var c = Color()
            c.setStyle("rgb(100%,50.5%,10.25%)")
            #expect(c.r == 1)
            expectClose(c.g, 0.505)
            expectClose(c.b, 0.1025)
        }
    }

    @Test("setStyleHSLRed")
    func setStyleHSLRed() {
        withColorManagement(false) {
            var c = Color()
            c.setStyle("hsl(360,100%,50%)")
            expectClose(c.r, 1)
            expectClose(c.g, 0)
            expectClose(c.b, 0)
        }
    }

    @Test("setStyleHSLARed")
    func setStyleHSLARed() {
        withColorManagement(false) {
            var c = Color()
            c.setStyle("hsla(360,100%,50%,0.5)")
            expectClose(c.r, 1)
            expectClose(c.g, 0)
            expectClose(c.b, 0)
        }
    }

    @Test("setStyleHSLRedWithSpaces")
    func setStyleHSLRedWithSpaces() {
        withColorManagement(false) {
            var c = Color()
            c.setStyle("hsl(360,  100% , 50% )")
            expectClose(c.r, 1)
            expectClose(c.g, 0)
            expectClose(c.b, 0)
        }
    }

    @Test("setStyleHSLNegativeHue")
    func setStyleHSLNegativeHue() {
        withColorManagement(false) {
            var c = Color()
            c.setStyle("hsl(-120,100%,50%)")
            expectClose(c.r, 0)
            expectClose(c.g, 0)
            expectClose(c.b, 1)
        }
    }

    @Test("setStyleHSLARedWithSpaces")
    func setStyleHSLARedWithSpaces() {
        withColorManagement(false) {
            var c = Color()
            c.setStyle("hsla( 360,  100% , 50%,  0.5 )")
            expectClose(c.r, 1)
            expectClose(c.g, 0)
            expectClose(c.b, 0)
        }
    }

    @Test("setStyleHSLRedWithDecimals")
    func setStyleHSLRedWithDecimals() {
        withColorManagement(false) {
            var c = Color()
            c.setStyle("hsl(360,100.0%,50.0%)")
            expectClose(c.r, 1)
            expectClose(c.g, 0)
            expectClose(c.b, 0)
        }
    }

    @Test("setStyleHSLARedWithDecimals")
    func setStyleHSLARedWithDecimals() {
        withColorManagement(false) {
            var c = Color()
            c.setStyle("hsla(360,100.0%,50.0%,0.5)")
            expectClose(c.r, 1)
            expectClose(c.g, 0)
            expectClose(c.b, 0)
        }
    }

    @Test("setStyleHexSkyBlue")
    func setStyleHexSkyBlue() {
        withColorManagement(false) {
            var c = Color()
            c.setStyle("#87CEEB")
            #expect(c.getHex() == 0x87CEEB)
        }
    }

    @Test("setStyleHexSkyBlueMixed")
    func setStyleHexSkyBlueMixed() {
        withColorManagement(false) {
            var c = Color()
            c.setStyle("#87cEeB")
            #expect(c.getHex() == 0x87CEEB)
        }
    }

    @Test("setStyleHex2Olive")
    func setStyleHex2Olive() {
        withColorManagement(false) {
            var c = Color()
            c.setStyle("#F00")
            #expect(c.getHex() == 0xFF0000)
        }
    }

    @Test("setStyleHex2OliveMixed")
    func setStyleHex2OliveMixed() {
        withColorManagement(false) {
            var c = Color()
            c.setStyle("#f00")
            #expect(c.getHex() == 0xFF0000)
        }
    }

    @Test("setStyleColorName")
    func setStyleColorName() {
        withColorManagement(false) {
            var c = Color()
            c.setStyle("powderblue")
            #expect(c.getHex() == 0xB0E0E6)
        }
    }

    @Test("setFromVector3")
    func setFromVector3() {
        withColorManagement(false) {
            var c = Color()
            c.setFromVector3(Vector3(0.25, 0.5, 0.75))
            #expect(c.r == 0.25)
            #expect(c.g == 0.5)
            #expect(c.b == 0.75)
        }
    }

    @Test("applyMatrix3")
    func applyMatrix3() {
        withColorManagement(false) {
            var c = Color(0.25, 0.5, 0.75)
            let m = withValue(Matrix3()) { $0.set(1, 0, 0, 0, 1, 0, 0, 0, 1) }
            c.applyMatrix3(m)
            #expect(c.r == 0.25)
            #expect(c.g == 0.5)
            #expect(c.b == 0.75)
        }
    }

    @Test("fromBufferAttribute")
    func fromBufferAttribute() {
        withColorManagement(false) {
            var c = Color()
            let attr = TestBufferAttribute([0.25, 0.5, 0.75, 1, 0, 0], 3)
            c.fromBufferAttribute(attr, 0)
            #expect(c.r == 0.25)
            #expect(c.g == 0.5)
            #expect(c.b == 0.75)
        }
    }

    @Test("lerpColors")
    func lerpColors() {
        withColorManagement(false) {
            let a = Color(0, 0, 0)
            let b = Color(1, 0.5, 0.25)
            var c = Color()
            c.lerpColors(a, b, 0.5)
            #expect(c.r == 0.5)
            #expect(c.g == 0.25)
            #expect(c.b == 0.125)
        }
    }

    @Test("lerpHSL")
    func lerpHSL() {
        withColorManagement(false) {
            var a = Color("hsl(0,100%,50%)")
            let b = Color("hsl(120,100%,50%)")
            a.lerpHSL(b, 0.5)
            var hsl = Color.HSL()
            a.getHSL(&hsl)
            expectClose(hsl.h, 60.0 / 360.0)
        }
    }

    @Test("iterable")
    func iterable() {
        withColorManagement(false) {
            let c = Color(0.5, 0.75, 1)
            let array = Array(c)
            #expect(array[0] == 0.5)
            #expect(array[1] == 0.75)
            #expect(array[2] == 1)
        }
    }
}
