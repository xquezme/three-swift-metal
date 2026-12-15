import Foundation
import ThreeSwift

@objc(TSWOculusHandModel)
@MainActor
public final class TSWOculusHandModel: NSObject {
    let value: OculusHandModel
    init(value: OculusHandModel) {
        self.value = value
        super.init()
    }
    @objc public func getPointerPosition() -> TSWVector3? {
        value.getPointerPosition().map(TSWVector3.init)
    }
    @objc(intersectsBoxObject:) public func intersectBoxObject(_ object: TSWObject3D) -> Bool {
        value.intersectBoxObject(object.object)
    }
    @objc public var hasMotionController: Bool { value.motionController != nil }
}
