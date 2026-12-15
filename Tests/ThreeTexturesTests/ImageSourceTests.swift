import CoreGraphics
import CoreVideo
import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeTextures

@MainActor
@Suite("ImageSource")
struct ImageSourceTests {
    @Test("CGImage dimensions")
    func cgImageDimensions() {
        let image = makeCGImage(width: 16, height: 8)
        let source = ImageSource.cgImage(image)
        #expect(source.size == ImageDimensions(width: 16, height: 8, depth: 0))
    }

    @Test("CVPixelBuffer dimensions")
    func pixelBufferDimensions() {
        let buffer = makePixelBuffer(width: 12, height: 6)
        let source = ImageSource.pixelBuffer(buffer)
        #expect(source.size == ImageDimensions(width: 12, height: 6, depth: 0))
    }

    @Test("Data dimensions")
    func dataDimensions() {
        let source = ImageSource.data(Data([0, 1, 2, 3]), width: 4, height: 2, depth: 3)
        #expect(source.size == ImageDimensions(width: 4, height: 2, depth: 3))

        let flat = ImageSource.data(Data([0, 1, 2, 3]), width: 2, height: 2)
        #expect(flat.size == ImageDimensions(width: 2, height: 2, depth: 0))
    }

    @Test("TypedArray dimensions")
    func typedArrayDimensions() {
        let source = ImageSource.typedArray(
            TypedArray.uint8([1, 2, 3, 4]),
            width: 2,
            height: 2,
            depth: 1,
        )
        #expect(source.size == ImageDimensions(width: 2, height: 2, depth: 1))
    }

    @Test("Dimension-only source")
    func dimensionSource() {
        let source = ImageSource.dimensions(ImageDimensions(width: 32, height: 16, depth: 4))
        #expect(source.size == ImageDimensions(width: 32, height: 16, depth: 4))
    }

    @Test("Canvas dimensions")
    func canvasDimensions() {
        let canvas = CGContextCanvas(width: 24, height: 18)
        let source = ImageSource.canvas(canvas)
        #expect(source.size == ImageDimensions(width: 24, height: 18, depth: 0))
    }

    @Test("Video frame source dimensions")
    func videoDimensions() {
        let frames = VideoFrameSource()
        let source = ImageSource.video(frames)
        #expect(source.size == ImageDimensions(width: 0, height: 0, depth: 0))

        frames.setFrame(makePixelBuffer(width: 20, height: 10))
        #expect(source.size == ImageDimensions(width: 20, height: 10, depth: 0))
    }

    @Test("Image list dimensions")
    func imageListDimensions() {
        let face = ImageSource.dimensions(ImageDimensions(width: 64, height: 64, depth: 0))
        let source = ImageSource.images([face, face, face, face, face, face])
        #expect(source.size == ImageDimensions(width: 64, height: 64, depth: 0))
        #expect(ImageSource.images([]).size == ImageDimensions())
    }
}
