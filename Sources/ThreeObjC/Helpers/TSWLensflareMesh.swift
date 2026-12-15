import Foundation
import ThreeSwift

@objc(TSWLensflareMesh)
@MainActor
public final class TSWLensflareMesh: TSWObject3D {
    private var flare: LensflareMesh { object as! LensflareMesh }
    public override init() { super.init(object: LensflareMesh()) }
    @objc public var isLensflareMesh: Bool { flare.isLensflareMesh }
    @objc public var elementCount: Int { flare.elements.count }
    @objc(addElement:) public func addElement(_ element: TSWLensflareElement) { flare.addElement(element.value) }
    @objc public func dispose() { flare.dispose() }
}
