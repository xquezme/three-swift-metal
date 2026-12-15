import Foundation
import ThreeSwift

@objc(TSWLensflare)
@MainActor
public final class TSWLensflare: TSWObject3D {
    public override init() { super.init(object: Lensflare()) }
    private var flare: Lensflare { object as! Lensflare }
    @objc public var isLensflare: Bool { flare.isLensflare }
    @objc public var elementCount: Int { flare.elements.count }
    @objc(addElement:) public func addElement(_ element: TSWLensflareElement) {
        flare.addElement(element.value)
    }
    @objc public func dispose() { flare.dispose() }
}
