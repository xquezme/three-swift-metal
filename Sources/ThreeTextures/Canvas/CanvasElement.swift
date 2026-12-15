import Foundation

/// Creates a two-dimensional canvas element for texture and image utilities.
///
/// ```js
/// const canvas = THREE.createCanvasElement();
/// canvas.width = 256;
/// canvas.height = 256;
/// ```
///
/// ```swift
/// let canvas = createCanvasElement(width: 256, height: 256)
/// ```
@MainActor
public func createCanvasElement(width: Int = 300, height: Int = 150) -> CGContextCanvas {
    CGContextCanvas(width: width, height: height)
}
