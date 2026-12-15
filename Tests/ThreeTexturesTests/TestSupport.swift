import CoreGraphics
import CoreVideo
import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeTextures

@MainActor
func makeCGImage(width: Int = 2, height: Int = 2) -> CGImage {
    let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
    let context = CGContext(
        data: nil,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: width * 4,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
    )!
    context.setFillColor(CGColor(red: 1, green: 0, blue: 0, alpha: 1))
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    return context.makeImage()!
}

func makePixelBuffer(width: Int = 2, height: Int = 2) -> CVPixelBuffer {
    var buffer: CVPixelBuffer?
    let status = CVPixelBufferCreate(
        kCFAllocatorDefault,
        width,
        height,
        kCVPixelFormatType_32BGRA,
        nil,
        &buffer,
    )
    precondition(status == kCVReturnSuccess && buffer != nil)
    return buffer!
}

func expectClose(_ actual: CGFloat, _ expected: CGFloat, tolerance: CGFloat = 1e-5) {
    let limit = tolerance * max(1, abs(expected))
    #expect(abs(actual - expected) <= limit, "expected \(expected), got \(actual)")
}

func expectClose(_ actual: Vector2, _ expected: Vector2, tolerance: CGFloat = 1e-5) {
    expectClose(actual.x, expected.x, tolerance: tolerance)
    expectClose(actual.y, expected.y, tolerance: tolerance)
}

func expectClose(_ actual: Vector3, _ expected: Vector3, tolerance: CGFloat = 1e-5) {
    expectClose(actual.x, expected.x, tolerance: tolerance)
    expectClose(actual.y, expected.y, tolerance: tolerance)
    expectClose(actual.z, expected.z, tolerance: tolerance)
}

func expectClose(_ actual: Float, _ expected: Float, tolerance: Float = 1e-5) {
    expectClose(CGFloat(actual), CGFloat(expected), tolerance: CGFloat(tolerance))
}
