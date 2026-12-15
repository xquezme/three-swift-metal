import CoreGraphics
import Foundation

/// A two-dimensional drawing surface that can back a `CanvasTexture`.
///
/// ```js
/// const canvas = document.createElement( 'canvas' );
/// canvas.width = 128;
/// canvas.height = 128;
/// const texture = new THREE.CanvasTexture( canvas );
/// ```
///
/// ```swift
/// let canvas = CGContextCanvas(width: 128, height: 128)
/// let texture = CanvasTexture(canvas)
/// ```
@MainActor
public protocol Canvas2D: AnyObject {
    /// The width of the drawing surface in pixels.
    var width: Int { get }

    /// The height of the drawing surface in pixels.
    var height: Int { get }

    /// A snapshot of the current drawing surface contents.
    var cgImage: CGImage? { get }
}

extension Canvas2D {
    /// A snapshot of the current drawing surface contents.
    ///
    /// Sources that are not bitmap-backed return `nil`.
    public var cgImage: CGImage? { nil }
}

/// A bitmap-backed `Canvas2D` surface built on `CGContext`.
///
/// ```js
/// const canvas = document.createElement( 'canvas' );
/// const context = canvas.getContext( '2d' );
/// context.fillRect( 0, 0, 64, 64 );
/// ```
///
/// ```swift
/// let canvas = CGContextCanvas(width: 64, height: 64)
/// canvas.withContext { context in
///     context.fill(CGRect(x: 0, y: 0, width: 64, height: 64))
/// }
/// ```
@MainActor
public final class CGContextCanvas: Canvas2D {
    /// The width of the drawing surface in pixels.
    public let width: Int

    /// The height of the drawing surface in pixels.
    public let height: Int

    /// The underlying CoreGraphics bitmap context.
    public let cgContext: CGContext

    public init(width: Int = 1, height: Int = 1) {
        precondition(width > 0 && height > 0, "CGContextCanvas dimensions must be positive")
        let colorSpace =
            CGColorSpace(name: CGColorSpace.sRGB)
            ?? CGColorSpaceCreateDeviceRGB()
        guard
            let context = CGContext(
                data: nil,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: width * 4,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
            )
        else {
            preconditionFailure("CGContextCanvas could not create a bitmap context")
        }
        self.width = width
        self.height = height
        cgContext = context
    }

    /// A snapshot of the current drawing surface contents.
    public var cgImage: CGImage? {
        cgContext.makeImage()
    }

    /// Runs drawing operations against the underlying context.
    @discardableResult
    public func withContext<T>(_ body: (CGContext) throws -> T) rethrows -> T {
        try body(cgContext)
    }

    /// Clears the drawing surface to transparent black.
    public func clear() {
        cgContext.clear(CGRect(x: 0, y: 0, width: width, height: height))
    }
}
