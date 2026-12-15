import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWConvexObjectBreaker)
@MainActor
public final class TSWConvexObjectBreaker: NSObject {
    private let value: ConvexObjectBreaker
    public override init() {
        value = ConvexObjectBreaker()
        super.init()
    }
    @objc(initWithMinSizeForBreak:smallDelta:) public init(minSizeForBreak: CGFloat, smallDelta: CGFloat) {
        value = ConvexObjectBreaker(minSizeForBreak: minSizeForBreak, smallDelta: smallDelta)
        super.init()
    }
    @objc public var minSizeForBreak: CGFloat { value.minSizeForBreak }
    @objc public var smallDelta: CGFloat { value.smallDelta }
    @objc(prepareBreakableObject:mass:velocity:angularVelocity:breakable:) public func prepareBreakableObject(
        _ object: TSWObject3D,
        mass: CGFloat,
        velocity: TSWVector3,
        angularVelocity: TSWVector3,
        breakable: Bool,
    ) {
        value.prepareBreakableObject(
            object.object,
            mass: mass,
            velocity: velocity.value,
            angularVelocity: angularVelocity.value,
            breakable: breakable,
        )
    }
    @objc(subdivideByImpact:pointOfImpact:normal:maxRadialIterations:maxRandomIterations:)
    public func subdivideByImpact(
        _ object: TSWMesh,
        pointOfImpact: TSWVector3,
        normal: TSWVector3,
        maxRadialIterations: Int,
        maxRandomIterations: Int,
    ) -> [TSWMesh] {
        value.subdivideByImpact(
            object.mesh,
            pointOfImpact: pointOfImpact.value,
            normal: normal.value,
            maxRadialIterations: maxRadialIterations,
            maxRandomIterations: maxRandomIterations,
        )
        .map { TSWMesh(mesh: $0) }
    }
}
