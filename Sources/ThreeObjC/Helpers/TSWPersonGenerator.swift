import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWPersonGenerator)
@MainActor
public final class TSWPersonGenerator: NSObject {
    let value = PersonGenerator()
    public override init() { super.init() }
    @objc public var height: CGFloat {
        get { value.parameters.height }
        set { value.setHeight(newValue) }
    }
    @objc(build:) public func build(_ placements: [TSWMatrix4]) -> TSWGroup {
        TSWGroup(group: value.build(placements.map(\.value)))
    }
    @objc public func dispose() { value.dispose() }
}
