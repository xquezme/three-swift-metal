import Foundation
import ThreeSwift

@objc(TSWLightProbeGridNode)
@MainActor
public final class TSWLightProbeGridNode: NSObject {
    public let value: LightProbeGridNode

    public init(light: LightProbeGrid) {
        self.value = LightProbeGridNode(light)
        super.init()
    }

    @objc public var priority: Int {
        get { value.priority }
        set { value.priority = newValue }
    }

    @objc public var isLightProbeGridNode: Bool { value.isLightProbeGridNode }
}
