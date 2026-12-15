import CoreGraphics
import Foundation

/// Generates a normal-map image with small random flakes for car-paint materials.
///
/// ```js
/// const texture = new THREE.CanvasTexture( new FlakesTexture() );
/// ```
///
/// ```swift
/// let texture = CanvasTexture(FlakesTexture().canvas)
/// ```
@MainActor
public final class FlakesTexture {
    /// The generated image.
    public let canvas: CGContextCanvas

    /// The image width in pixels.
    public var width: Int { canvas.width }

    /// The image height in pixels.
    public var height: Int { canvas.height }

    /// Creates a flakes image with the given size.
    public init(width: Int = 512, height: Int = 512) {
        let canvas = CGContextCanvas(width: width, height: height)
        canvas.withContext { context in
            context.setFillColor(CGColor(red: 127 / 255, green: 127 / 255, blue: 1, alpha: 1))
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))
            for _ in 0..<4000 {
                let x = CGFloat.random(in: 0..<CGFloat(width))
                let y = CGFloat.random(in: 0..<CGFloat(height))
                let radius = CGFloat.random(in: 3..<6)
                var nx = CGFloat.random(in: -1..<1)
                var ny = CGFloat.random(in: -1..<1)
                let nz: CGFloat = 1.5
                let length = (nx * nx + ny * ny + nz * nz).squareRoot()
                nx /= length
                ny /= length
                let nzn = nz / length
                context.setFillColor(
                    CGColor(
                        red: CGFloat((nx * 127 + 127) / 255),
                        green: CGFloat((ny * 127 + 127) / 255),
                        blue: CGFloat(nzn),
                        alpha: 1,
                    )
                )
                context.fillEllipse(
                    in: CGRect(
                        x: CGFloat(x - radius),
                        y: CGFloat(y - radius),
                        width: CGFloat(radius * 2),
                        height: CGFloat(radius * 2),
                    )
                )
            }
        }
        self.canvas = canvas
    }
}
