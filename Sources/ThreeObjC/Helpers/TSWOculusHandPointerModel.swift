import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWOculusHandPointerModel)
@MainActor
public final class TSWOculusHandPointerModel: NSObject {
    let value: OculusHandPointerModel
    init(value: OculusHandPointerModel) {
        self.value = value
        super.init()
    }
    @objc public var isPinched: Bool { value.isPinched() }
    @objc public var isAttached: Bool {
        get { value.isAttached() }
        set { value.setAttached(newValue) }
    }
    @objc(setCursorDistance:) public func setCursor(_ distance: CGFloat) { value.setCursor(distance) }
    @objc public func dispose() { value.dispose() }
}
