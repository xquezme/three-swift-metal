import CoreGraphics
import ThreeMacros
import ThreeMath

/// A curve representing a circular arc.
@MainActor
@ThreeFlag("isArcCurve")
open class ArcCurve: EllipseCurve {
    public required init() {
        super.init()
        type = "ArcCurve"
    }

    public convenience init(
        _ aX: CGFloat = 0,
        _ aY: CGFloat = 0,
        _ aRadius: CGFloat = 1,
        _ aStartAngle: CGFloat = 0,
        _ aEndAngle: CGFloat = CGFloat.pi * 2,
        _ aClockwise: Bool = false,
    ) {
        self.init()
        self.aX = aX
        self.aY = aY
        xRadius = aRadius
        yRadius = aRadius
        self.aStartAngle = aStartAngle
        self.aEndAngle = aEndAngle
        self.aClockwise = aClockwise
        aRotation = 0
    }
}
