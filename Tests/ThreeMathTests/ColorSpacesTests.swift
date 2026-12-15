import Foundation
import Testing

@testable import ThreeMath

@Suite("ColorSpaces")
struct ColorSpacesTests {
    @Test("DisplayP3ColorSpace")
    func displayP3() {
        withColorManagementTestLock {
            let saved = ColorManagement.spaces
            defer { ColorManagement.spaces = saved }
            ColorManagement.define([
                DisplayP3ColorSpace: DisplayP3ColorSpaceImpl,
                LinearDisplayP3ColorSpace: LinearDisplayP3ColorSpaceImpl,
                LinearRec2020ColorSpace: LinearRec2020ColorSpaceImpl,
            ])

            var color = Color()
            color.setRGB(0.3, 0.5, 0.7)
            ColorManagement.convert(&color, LinearSRGBColorSpace, DisplayP3ColorSpace)
            #expect(String(format: "%.3f", color.r) == "0.614")
            #expect(String(format: "%.3f", color.g) == "0.731")
            #expect(String(format: "%.3f", color.b) == "0.843")
            color.setRGB(1.0, 0.5, 0.01, DisplayP3ColorSpace)
            #expect(String(format: "%.3f", color.r) == "1.177")
            #expect(String(format: "%.3f", color.g) == "0.181")
            #expect(String(format: "%.3f", color.b) == "-0.036")
            #expect(color.getStyle(DisplayP3ColorSpace) == "color(display-p3 1.000 0.500 0.010)")
        }
    }

    @Test("LinearDisplayP3ColorSpace")
    func linearDisplayP3() {
        withColorManagementTestLock {
            let saved = ColorManagement.spaces
            defer { ColorManagement.spaces = saved }
            ColorManagement.define([
                DisplayP3ColorSpace: DisplayP3ColorSpaceImpl,
                LinearDisplayP3ColorSpace: LinearDisplayP3ColorSpaceImpl,
                LinearRec2020ColorSpace: LinearRec2020ColorSpaceImpl,
            ])

            var color = Color()
            color.setRGB(0.3, 0.5, 0.7)
            ColorManagement.convert(&color, LinearSRGBColorSpace, LinearDisplayP3ColorSpace)
            #expect(String(format: "%.3f", color.r) == "0.336")
            #expect(String(format: "%.3f", color.g) == "0.493")
            #expect(String(format: "%.3f", color.b) == "0.679")
            color.setRGB(1.0, 0.5, 0.01, LinearDisplayP3ColorSpace)
            #expect(String(format: "%.3f", color.r) == "1.112")
            #expect(String(format: "%.3f", color.g) == "0.479")
            #expect(String(format: "%.3f", color.b) == "-0.048")
            #expect(color.getStyle(LinearDisplayP3ColorSpace) == "color(display-p3-linear 1.000 0.500 0.010)")
        }
    }

    @Test("LinearRec2020ColorSpace")
    func linearRec2020() {
        withColorManagementTestLock {
            let saved = ColorManagement.spaces
            defer { ColorManagement.spaces = saved }
            ColorManagement.define([
                DisplayP3ColorSpace: DisplayP3ColorSpaceImpl,
                LinearDisplayP3ColorSpace: LinearDisplayP3ColorSpaceImpl,
                LinearRec2020ColorSpace: LinearRec2020ColorSpaceImpl,
            ])

            var color = Color()
            color.setRGB(0.3, 0.5, 0.7)
            ColorManagement.convert(&color, LinearSRGBColorSpace, LinearRec2020ColorSpace)
            #expect(String(format: "%.3f", color.r) == "0.383")
            #expect(String(format: "%.3f", color.g) == "0.488")
            #expect(String(format: "%.3f", color.b) == "0.676")
            color.setRGB(1.0, 0.5, 0.01, LinearRec2020ColorSpace)
            #expect(String(format: "%.3f", color.r) == "1.366")
            #expect(String(format: "%.3f", color.g) == "0.442")
            #expect(String(format: "%.3f", color.b) == "-0.057")
            #expect(color.getStyle(LinearRec2020ColorSpace) == "color(rec2020-linear 1.000 0.500 0.010)")
        }
    }

    @Test("Extended sRGB definition")
    func extendedSRGB() {
        withColorManagementTestLock {
            #expect(ExtendedSRGBColorSpaceImpl.outputColorSpaceConfig?.toneMappingMode == "extended")
            #expect(ExtendedSRGBColorSpaceImpl.outputColorSpaceConfig?.drawingBufferColorSpace == SRGBColorSpace)
            #expect(ExtendedSRGBColorSpaceImpl.transfer == SRGBTransfer)
        }
    }
}
