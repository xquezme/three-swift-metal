import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeRenderMetal

/// Tracks a rectangular selection gesture over a renderer viewport.
///
/// ```js
/// const helper = new SelectionHelper( renderer, 'selectBox' );
/// ```
///
/// ```swift
/// let helper = SelectionHelper(renderer: renderer)
/// ```
@MainActor
public final class SelectionHelper {
    public let renderer: MetalRenderer
    public let cssClassName: String
    public var isDown = false
    public var enabled = true
    public var startPoint = Vector2()
    public var pointTopLeft = Vector2()
    public var pointBottomRight = Vector2()

    public init(renderer: MetalRenderer, cssClassName: String = "selectBox") {
        self.renderer = renderer
        self.cssClassName = cssClassName
    }

    /// Begins a selection gesture at normalized or pixel coordinates.
    public func onSelectStart(_ x: CGFloat, _ y: CGFloat) {
        guard enabled else { return }
        isDown = true
        startPoint.set(x, y)
        pointTopLeft.copy(startPoint)
        pointBottomRight.copy(startPoint)
    }

    /// Updates the selection rectangle end point.
    public func onSelectMove(_ x: CGFloat, _ y: CGFloat) {
        guard enabled, isDown else { return }
        let startX = startPoint.x
        let startY = startPoint.y
        pointTopLeft.set(min(startX, x), min(startY, y))
        pointBottomRight.set(max(startX, x), max(startY, y))
    }

    /// Finishes the current selection gesture.
    public func onSelectEnd() {
        isDown = false
    }

    /// Returns the current rectangle as `(x, y, width, height)`.
    public func selectionRect() -> Vector4 {
        Vector4(
            pointTopLeft.x,
            pointTopLeft.y,
            max(0, pointBottomRight.x - pointTopLeft.x),
            max(0, pointBottomRight.y - pointTopLeft.y),
        )
    }

    /// Stops tracking gestures and clears selection state.
    public func dispose() {
        isDown = false
        enabled = false
    }
}
