import Foundation
import ThreeSwift

@objc(TSWConvexGeometry)
@MainActor
public final class TSWConvexGeometry: NSObject {
    let geometry: ConvexGeometry
    public override init() {
        geometry = ConvexGeometry()
        super.init()
    }
    @objc(initWithPoints:) public init(points: [TSWVector3]) {
        geometry = ConvexGeometry(points.map(\.value))
        super.init()
    }
    @objc(setFromPoints:) public func setFromPoints(_ points: [TSWVector3]) {
        geometry.setFromPoints(points.map(\.value))
    }
    @objc public var geometryWrapper: TSWGeometry { TSWGeometry(geometry: geometry) }
    @objc public var vertexCount: Int { geometry.attributes["position"]?.count ?? 0 }
}
