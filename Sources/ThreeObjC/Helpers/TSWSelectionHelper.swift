import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWSelectionHelper)
@MainActor
public final class TSWSelectionHelper: NSObject {
    private let value: SelectionHelper
    @objc(initWithRenderer:cssClassName:) public init(renderer: TSWOffscreenRenderer, cssClassName: String) {
        value = SelectionHelper(renderer: renderer.renderer!, cssClassName: cssClassName)
        super.init()
    }
    @objc public var isDown: Bool { value.isDown }
    @objc public var enabled: Bool {
        get { value.enabled }
        set { value.enabled = newValue }
    }
    @objc(onSelectStartX:y:) public func onSelectStart(_ x: CGFloat, _ y: CGFloat) { value.onSelectStart(x, y) }
    @objc(onSelectMoveX:y:) public func onSelectMove(_ x: CGFloat, _ y: CGFloat) { value.onSelectMove(x, y) }
    @objc public func onSelectEnd() { value.onSelectEnd() }
    @objc public var startPoint: TSWVector2 { TSWVector2(value: value.startPoint) }
    @objc public func selectionRect() -> [CGFloat] {
        let rect = value.selectionRect()
        return [rect.x, rect.y, rect.z, rect.w]
    }
    @objc public func dispose() { value.dispose() }
}
