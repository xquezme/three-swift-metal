import CoreGraphics
import Foundation
import ThreeMath

/// A knot curve with a layered sinusoidal silhouette.
///
/// ```js
/// const curve = new GrannyKnot();
/// const points = curve.getPoints( 50 );
/// ```
///
/// ```swift
/// let curve = GrannyKnot()
/// let points = curve.getPoints(50)
/// ```
@MainActor
open class GrannyKnot: Curve<Vector3> {
    public required init() {
        super.init()
        type = "GrannyKnot"
    }

    public override func getPoint(_ t: CGFloat) -> Vector3 {
        let angle = 2 * CGFloat.pi * t
        let x = -0.22 * cos(angle) - 1.28 * sin(angle) - 0.44 * cos(3 * angle) - 0.78 * sin(3 * angle)
        let y = -0.1 * cos(2 * angle) - 0.27 * sin(2 * angle) + 0.38 * cos(4 * angle) + 0.46 * sin(4 * angle)
        let z = 0.7 * cos(3 * angle) - 0.4 * sin(3 * angle)
        var point = Vector3(x, y, z)
        point.multiplyScalar(20)
        return point
    }
}

/// A parametric heart curve.
///
/// ```js
/// const curve = new HeartCurve( 5 );
/// const points = curve.getPoints( 50 );
/// ```
///
/// ```swift
/// let curve = HeartCurve(5)
/// let points = curve.getPoints(50)
/// ```
@MainActor
open class HeartCurve: Curve<Vector3> {
    public var scale: CGFloat

    public required init() {
        scale = 5
        super.init()
        type = "HeartCurve"
    }

    public convenience init(_ scale: CGFloat = 5) {
        self.init()
        self.scale = scale
    }

    public override func getPoint(_ t: CGFloat) -> Vector3 {
        let angle = t * 2 * CGFloat.pi
        let sine = sin(angle)
        let x = 16 * sine * sine * sine
        let y = 13 * cos(angle) - 5 * cos(2 * angle) - 2 * cos(3 * angle) - cos(4 * angle)
        var point = Vector3(x, y, 0)
        point.multiplyScalar(scale)
        return point
    }
}

/// A Viviani curve on a sphere.
///
/// ```js
/// const curve = new VivianiCurve( 70 );
/// const points = curve.getPoints( 50 );
/// ```
///
/// ```swift
/// let curve = VivianiCurve(70)
/// let points = curve.getPoints(50)
/// ```
@MainActor
open class VivianiCurve: Curve<Vector3> {
    public var scale: CGFloat

    public required init() {
        scale = 70
        super.init()
        type = "VivianiCurve"
    }

    public convenience init(_ scale: CGFloat = 70) {
        self.init()
        self.scale = scale
    }

    public override func getPoint(_ t: CGFloat) -> Vector3 {
        let angle = t * 4 * CGFloat.pi
        let a = scale / 2
        let x = a * (1 + cos(angle))
        let y = a * sin(angle)
        let z = 2 * a * sin(angle / 2)
        return Vector3(x, y, z)
    }
}

/// A closed knot curve with a rotating circular cross-section.
///
/// ```js
/// const curve = new KnotCurve();
/// const points = curve.getPoints( 50 );
/// ```
///
/// ```swift
/// let curve = KnotCurve()
/// let points = curve.getPoints(50)
/// ```
@MainActor
open class KnotCurve: Curve<Vector3> {
    public required init() {
        super.init()
        type = "KnotCurve"
    }

    public override func getPoint(_ t: CGFloat) -> Vector3 {
        let angle = t * 2 * CGFloat.pi
        let radius: CGFloat = 10
        let spin: CGFloat = 50
        let x = spin * sin(angle)
        let y = cos(angle) * (radius + spin * cos(angle))
        let z = sin(angle) * (radius + spin * cos(angle))
        return Vector3(x, y, z)
    }
}

/// A cylindrical helix curve.
///
/// ```js
/// const curve = new HelixCurve();
/// const points = curve.getPoints( 50 );
/// ```
///
/// ```swift
/// let curve = HelixCurve()
/// let points = curve.getPoints(50)
/// ```
@MainActor
open class HelixCurve: Curve<Vector3> {
    public required init() {
        super.init()
        type = "HelixCurve"
    }

    public override func getPoint(_ t: CGFloat) -> Vector3 {
        let radius: CGFloat = 30
        let height: CGFloat = 150
        let angle = 2 * CGFloat.pi * t * height / 30
        let x = cos(angle) * radius
        let y = sin(angle) * radius
        let z = height * t
        return Vector3(x, y, z)
    }
}

/// A trefoil knot parameterized as a torus knot.
///
/// ```js
/// const curve = new TrefoilKnot( 10 );
/// const points = curve.getPoints( 50 );
/// ```
///
/// ```swift
/// let curve = TrefoilKnot(10)
/// let points = curve.getPoints(50)
/// ```
@MainActor
open class TrefoilKnot: Curve<Vector3> {
    public var scale: CGFloat

    public required init() {
        scale = 10
        super.init()
        type = "TrefoilKnot"
    }

    public convenience init(_ scale: CGFloat = 10) {
        self.init()
        self.scale = scale
    }

    public override func getPoint(_ t: CGFloat) -> Vector3 {
        let angle = t * CGFloat.pi * 2
        let x = (2 + cos(3 * angle)) * cos(2 * angle)
        let y = (2 + cos(3 * angle)) * sin(2 * angle)
        let z = sin(3 * angle)
        var point = Vector3(x, y, z)
        point.multiplyScalar(scale)
        return point
    }
}

/// A (3, 4) torus knot curve.
///
/// ```js
/// const curve = new TorusKnot( 10 );
/// const points = curve.getPoints( 50 );
/// ```
///
/// ```swift
/// let curve = TorusKnot(10)
/// let points = curve.getPoints(50)
/// ```
@MainActor
open class TorusKnot: Curve<Vector3> {
    public var scale: CGFloat

    public required init() {
        scale = 10
        super.init()
        type = "TorusKnot"
    }

    public convenience init(_ scale: CGFloat = 10) {
        self.init()
        self.scale = scale
    }

    public override func getPoint(_ t: CGFloat) -> Vector3 {
        let p: CGFloat = 3
        let q: CGFloat = 4
        let angle = t * CGFloat.pi * 2
        let x = (2 + cos(q * angle)) * cos(p * angle)
        let y = (2 + cos(q * angle)) * sin(p * angle)
        let z = sin(q * angle)
        var point = Vector3(x, y, z)
        point.multiplyScalar(scale)
        return point
    }
}

/// A (2, 5) torus knot curve.
///
/// ```js
/// const curve = new CinquefoilKnot( 10 );
/// const points = curve.getPoints( 50 );
/// ```
///
/// ```swift
/// let curve = CinquefoilKnot(10)
/// let points = curve.getPoints(50)
/// ```
@MainActor
open class CinquefoilKnot: Curve<Vector3> {
    public var scale: CGFloat

    public required init() {
        scale = 10
        super.init()
        type = "CinquefoilKnot"
    }

    public convenience init(_ scale: CGFloat = 10) {
        self.init()
        self.scale = scale
    }

    public override func getPoint(_ t: CGFloat) -> Vector3 {
        let p: CGFloat = 2
        let q: CGFloat = 5
        let angle = t * CGFloat.pi * 2
        let x = (2 + cos(q * angle)) * cos(p * angle)
        let y = (2 + cos(q * angle)) * sin(p * angle)
        let z = sin(q * angle)
        var point = Vector3(x, y, z)
        point.multiplyScalar(scale)
        return point
    }
}

/// A trefoil knot defined by a polynomial parameterization.
///
/// ```js
/// const curve = new TrefoilPolynomialKnot( 10 );
/// const points = curve.getPoints( 50 );
/// ```
///
/// ```swift
/// let curve = TrefoilPolynomialKnot(10)
/// let points = curve.getPoints(50)
/// ```
@MainActor
open class TrefoilPolynomialKnot: Curve<Vector3> {
    public var scale: CGFloat

    public required init() {
        scale = 10
        super.init()
        type = "TrefoilPolynomialKnot"
    }

    public convenience init(_ scale: CGFloat = 10) {
        self.init()
        self.scale = scale
    }

    public override func getPoint(_ t: CGFloat) -> Vector3 {
        let angle = t * 4 - 2
        let t2 = angle * angle
        let t3 = t2 * angle
        let t4 = t2 * t2
        let t5 = t4 * angle
        let x = t3 - 3 * angle
        let y = t4 - 4 * t2
        let z = 0.2 * t5 - 2 * angle
        var point = Vector3(x, y, z)
        point.multiplyScalar(scale)
        return point
    }
}

/// A figure-eight knot defined by a polynomial parameterization.
///
/// ```js
/// const curve = new FigureEightPolynomialKnot( 1 );
/// const points = curve.getPoints( 50 );
/// ```
///
/// ```swift
/// let curve = FigureEightPolynomialKnot(1)
/// let points = curve.getPoints(50)
/// ```
@MainActor
open class FigureEightPolynomialKnot: Curve<Vector3> {
    public var scale: CGFloat

    public required init() {
        scale = 1
        super.init()
        type = "FigureEightPolynomialKnot"
    }

    public convenience init(_ scale: CGFloat = 1) {
        self.init()
        self.scale = scale
    }

    public override func getPoint(_ t: CGFloat) -> Vector3 {
        let angle = 8 * t - 4
        let t2 = angle * angle
        let t4 = t2 * t2
        let x = 0.4 * angle * (t2 - 7) * (t2 - 10)
        let y = t4 - 13 * t2
        let z = 0.1 * angle * (t2 - 4) * (t2 - 9) * (t2 - 12)
        var point = Vector3(x, y, z)
        point.multiplyScalar(scale)
        return point
    }
}

/// A decorated (2, 5) torus knot with a folded twist.
///
/// ```js
/// const curve = new DecoratedTorusKnot4a( 40 );
/// const points = curve.getPoints( 50 );
/// ```
///
/// ```swift
/// let curve = DecoratedTorusKnot4a(40)
/// let points = curve.getPoints(50)
/// ```
@MainActor
open class DecoratedTorusKnot4a: Curve<Vector3> {
    public var scale: CGFloat

    public required init() {
        scale = 40
        super.init()
        type = "DecoratedTorusKnot4a"
    }

    public convenience init(_ scale: CGFloat = 40) {
        self.init()
        self.scale = scale
    }

    public override func getPoint(_ t: CGFloat) -> Vector3 {
        let angle = t * CGFloat.pi * 2
        let twist = 1 + 0.6 * (cos(5 * angle) + 0.75 * cos(10 * angle))
        let x = cos(2 * angle) * twist
        let y = sin(2 * angle) * twist
        let z = 0.35 * sin(5 * angle)
        var point = Vector3(x, y, z)
        point.multiplyScalar(scale)
        return point
    }
}

/// A decorated (2, 9) torus knot with a folded twist.
///
/// ```js
/// const curve = new DecoratedTorusKnot4b( 40 );
/// const points = curve.getPoints( 50 );
/// ```
///
/// ```swift
/// let curve = DecoratedTorusKnot4b(40)
/// let points = curve.getPoints(50)
/// ```
@MainActor
open class DecoratedTorusKnot4b: Curve<Vector3> {
    public var scale: CGFloat

    public required init() {
        scale = 40
        super.init()
        type = "DecoratedTorusKnot4b"
    }

    public convenience init(_ scale: CGFloat = 40) {
        self.init()
        self.scale = scale
    }

    public override func getPoint(_ t: CGFloat) -> Vector3 {
        let fi = t * CGFloat.pi * 2
        let twist = 1 + 0.45 * cos(3 * fi) + 0.4 * cos(9 * fi)
        let x = cos(2 * fi) * twist
        let y = sin(2 * fi) * twist
        let z = 0.2 * sin(9 * fi)
        var point = Vector3(x, y, z)
        point.multiplyScalar(scale)
        return point
    }
}

/// A decorated (3, 20) torus knot.
///
/// ```js
/// const curve = new DecoratedTorusKnot5a( 40 );
/// const points = curve.getPoints( 50 );
/// ```
///
/// ```swift
/// let curve = DecoratedTorusKnot5a(40)
/// let points = curve.getPoints(50)
/// ```
@MainActor
open class DecoratedTorusKnot5a: Curve<Vector3> {
    public var scale: CGFloat

    public required init() {
        scale = 40
        super.init()
        type = "DecoratedTorusKnot5a"
    }

    public convenience init(_ scale: CGFloat = 40) {
        self.init()
        self.scale = scale
    }

    public override func getPoint(_ t: CGFloat) -> Vector3 {
        let fi = t * CGFloat.pi * 2
        let twist = 1 + 0.3 * cos(5 * fi) + 0.5 * cos(10 * fi)
        let x = cos(3 * fi) * twist
        let y = sin(3 * fi) * twist
        let z = 0.2 * sin(20 * fi)
        var point = Vector3(x, y, z)
        point.multiplyScalar(scale)
        return point
    }
}

/// A decorated (4, 20) torus knot with a folded twist.
///
/// ```js
/// const curve = new DecoratedTorusKnot5c( 40 );
/// const points = curve.getPoints( 50 );
/// ```
///
/// ```swift
/// let curve = DecoratedTorusKnot5c(40)
/// let points = curve.getPoints(50)
/// ```
@MainActor
open class DecoratedTorusKnot5c: Curve<Vector3> {
    public var scale: CGFloat

    public required init() {
        scale = 40
        super.init()
        type = "DecoratedTorusKnot5c"
    }

    public convenience init(_ scale: CGFloat = 40) {
        self.init()
        self.scale = scale
    }

    public override func getPoint(_ t: CGFloat) -> Vector3 {
        let fi = t * CGFloat.pi * 2
        let twist = 1 + 0.5 * (cos(5 * fi) + 0.4 * cos(20 * fi))
        let x = cos(4 * fi) * twist
        let y = sin(4 * fi) * twist
        let z = 0.35 * sin(15 * fi)
        var point = Vector3(x, y, z)
        point.multiplyScalar(scale)
        return point
    }
}
