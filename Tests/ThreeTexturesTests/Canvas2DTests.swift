import CoreGraphics
import Testing

@testable import ThreeTextures

@MainActor
private final class SimpleCanvas: Canvas2D {
    let width = 10
    let height = 5
}

@MainActor
@Suite("Canvas2D")
struct Canvas2DTests {
    @Test("CGContextCanvas dimensions")
    func dimensions() {
        let canvas = CGContextCanvas(width: 64, height: 32)
        #expect(canvas.width == 64)
        #expect(canvas.height == 32)
    }

    @Test("CGContextCanvas snapshot")
    func snapshot() {
        let canvas = CGContextCanvas(width: 8, height: 8)
        canvas.withContext { context in
            context.setFillColor(CGColor(red: 0, green: 1, blue: 0, alpha: 1))
            context.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
        }
        let image = canvas.cgImage
        #expect(image?.width == 8)
        #expect(image?.height == 8)
    }

    @Test("CGContextCanvas clear")
    func clear() {
        let canvas = CGContextCanvas(width: 4, height: 4)
        canvas.withContext { context in
            context.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
            context.fill(CGRect(x: 0, y: 0, width: 4, height: 4))
        }
        canvas.clear()
        #expect(canvas.cgImage != nil)
    }

    @Test("Custom canvas default snapshot")
    func customCanvasSnapshot() {
        let canvas = SimpleCanvas()
        #expect(canvas.width == 10)
        #expect(canvas.height == 5)
        #expect(canvas.cgImage == nil)
        let texture = Texture(.canvas(canvas))
        #expect(texture.width == 10)
        #expect(texture.height == 5)
    }
}
