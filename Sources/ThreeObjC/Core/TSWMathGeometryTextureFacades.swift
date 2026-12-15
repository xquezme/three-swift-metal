import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWMatrix2)
@MainActor
public final class TSWMatrix2: NSObject {
    var value: Matrix2
    public override init() {
        value = Matrix2()
        super.init()
    }
    @objc(initWithElements:) public init(elements: [CGFloat]) {
        if elements.count == 4 {
            value = Matrix2(elements[0], elements[1], elements[2], elements[3])
        } else {
            value = Matrix2()
        }
        super.init()
    }
    @objc public var elements: [NSNumber] { value.elements.map { NSNumber(value: $0) } }
}

@objc(TSWCylindrical)
@MainActor
public final class TSWCylindrical: NSObject {
    var value: Cylindrical
    public override init() {
        value = Cylindrical()
        super.init()
    }
    @objc(initWithRadius:theta:y:) public init(radius: CGFloat, theta: CGFloat, y: CGFloat) {
        value = Cylindrical(radius, theta, y)
        super.init()
    }
    init(value: Cylindrical) {
        self.value = value
        super.init()
    }
    @objc public var radius: CGFloat {
        get { value.radius }
        set { value.radius = newValue }
    }
    @objc public var theta: CGFloat {
        get { value.theta }
        set { value.theta = newValue }
    }
    @objc public var y: CGFloat {
        get { value.y }
        set { value.y = newValue }
    }
    @objc public func clone() -> TSWCylindrical { TSWCylindrical(value: value.clone()) }
}

@objc(TSWSpherical)
@MainActor
public final class TSWSpherical: NSObject {
    var value: Spherical
    public override init() {
        value = Spherical()
        super.init()
    }
    @objc(initWithRadius:phi:theta:) public init(radius: CGFloat, phi: CGFloat, theta: CGFloat) {
        value = Spherical(radius, phi, theta)
        super.init()
    }
    init(value: Spherical) {
        self.value = value
        super.init()
    }
    @objc public var radius: CGFloat {
        get { value.radius }
        set { value.radius = newValue }
    }
    @objc public var phi: CGFloat {
        get { value.phi }
        set { value.phi = newValue }
    }
    @objc public var theta: CGFloat {
        get { value.theta }
        set { value.theta = newValue }
    }
    @objc public func clone() -> TSWSpherical { TSWSpherical(value: value.clone()) }
}

@objc(TSWTriangle)
@MainActor
public final class TSWTriangle: NSObject {
    var value: Triangle
    public override init() {
        value = Triangle()
        super.init()
    }
    @objc(initWithA:b:c:) public init(a: TSWVector3, b: TSWVector3, c: TSWVector3) {
        value = Triangle(a.value, b.value, c.value)
        super.init()
    }
    @objc public var a: TSWVector3 {
        get { TSWVector3(value: value.a) }
        set { value.a = newValue.value }
    }
    @objc public var b: TSWVector3 {
        get { TSWVector3(value: value.b) }
        set { value.b = newValue.value }
    }
    @objc public var c: TSWVector3 {
        get { TSWVector3(value: value.c) }
        set { value.c = newValue.value }
    }
    @objc public func clone() -> TSWTriangle {
        let t = TSWTriangle()
        t.value = value.clone()
        return t
    }
    @objc public func getArea() -> CGFloat { value.getArea() }
    @objc(midpoint:) public func getMidpoint(_ target: TSWVector3) -> TSWVector3 {
        var out = Vector3()
        value.getMidpoint(&out)
        target.value = out
        return target
    }
    @objc(normal:) public func getNormal(_ target: TSWVector3) -> TSWVector3 {
        var out = Vector3()
        value.getNormal(&out)
        target.value = out
        return target
    }
    @objc(containsPoint:) public func containsPoint(_ point: TSWVector3) -> Bool { value.containsPoint(point.value) }
    @objc(isFrontFacing:) public func isFrontFacing(_ direction: TSWVector3) -> Bool {
        value.isFrontFacing(direction.value)
    }
    @objc(intersectsBox:) public func intersectsBox(_ box: TSWBox3) -> Bool { value.intersectsBox(box.value) }
    @objc(equals:) public func equals(_ triangle: TSWTriangle) -> Bool { value.equals(triangle.value) }
}

@objc(TSWCapsule)
@MainActor
public final class TSWCapsule: NSObject {
    var value: Capsule
    public override init() {
        value = Capsule()
        super.init()
    }
    @objc(initWithStart:end:radius:) public init(start: TSWVector3, end: TSWVector3, radius: CGFloat) {
        value = Capsule(start.value, end.value, radius)
        super.init()
    }
    @objc public var start: TSWVector3 {
        get { TSWVector3(value: value.start) }
        set { value.start = newValue.value }
    }
    @objc public var end: TSWVector3 {
        get { TSWVector3(value: value.end) }
        set { value.end = newValue.value }
    }
    @objc public var radius: CGFloat {
        get { value.radius }
        set { value.radius = newValue }
    }
    @objc public func clone() -> TSWCapsule {
        let c = TSWCapsule()
        c.value = value.clone()
        return c
    }
    @objc(center:) public func getCenter(_ target: TSWVector3) -> TSWVector3 {
        var out = Vector3()
        value.getCenter(&out)
        target.value = out
        return target
    }
    @objc(intersectsBox:) public func intersectsBox(_ box: TSWBox3) -> Bool { value.intersectsBox(box.value) }
}

@objc(TSWLut)
@MainActor
public final class TSWLut: NSObject {
    var value: Lut
    public override init() {
        value = Lut()
        super.init()
    }
    @objc(initWithColorMap:count:) public init(colorMap: String, count: Int) {
        value = Lut(colorMap, count)
        super.init()
    }
    @objc public var n: Int { value.n }
    @objc public var minV: CGFloat { value.minV }
    @objc public var maxV: CGFloat { value.maxV }
    @objc public var mapCount: Int { value.map.count }
    @objc(colorForAlpha:) public func getColor(_ alpha: CGFloat) -> TSWColor { TSWColor(value: value.getColor(alpha)) }
}

@objc(TSWSphericalHarmonics3)
@MainActor
public final class TSWSphericalHarmonics3: NSObject {
    var value: SphericalHarmonics3
    public override init() {
        value = SphericalHarmonics3()
        super.init()
    }
    @objc public var coefficients: [TSWVector3] { value.coefficients.map { TSWVector3(value: $0) } }
    @objc(setCoefficients:) public func setCoefficients(_ coefficients: [TSWVector3]) {
        value.coefficients = coefficients.map(\.value)
    }
    @objc(getAt:target:) public func getAt(_ normal: TSWVector3, target: TSWVector3) -> TSWVector3 {
        var out = Vector3()
        value.getAt(normal.value, &out)
        target.value = out
        return target
    }
    @objc(getIrradianceAt:target:) public func getIrradianceAt(_ normal: TSWVector3, target: TSWVector3) -> TSWVector3 {
        var out = Vector3()
        value.getIrradianceAt(normal.value, &out)
        target.value = out
        return target
    }
    @objc(equals:) public func equals(_ sh: TSWSphericalHarmonics3) -> Bool { value.equals(sh.value) }
    @objc public func clone() -> TSWSphericalHarmonics3 {
        let s = TSWSphericalHarmonics3()
        s.value = value.clone()
        return s
    }
    @objc public func toArray() -> [NSNumber] { value.toArray().map { NSNumber(value: $0) } }
}

@objc(TSWImprovedNoise)
@MainActor
public final class TSWImprovedNoise: NSObject {
    var value = ImprovedNoise()
    public override init() { super.init() }
    @objc(noiseX:y:z:) public func noise(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> CGFloat {
        value.noise(x, y, z)
    }
}

@objc(TSWTextureUtils)
@MainActor
public final class TSWTextureUtils: NSObject {
    @objc(contain:aspect:) @discardableResult
    public static func contain(_ texture: TSWTexture, aspect: CGFloat) -> TSWTexture {
        TSWTexture(texture: TextureUtils.contain(texture.texture, aspect: aspect))
    }
    @objc(cover:aspect:) @discardableResult
    public static func cover(_ texture: TSWTexture, aspect: CGFloat) -> TSWTexture {
        TSWTexture(texture: TextureUtils.cover(texture.texture, aspect: aspect))
    }
    @objc(fill:) @discardableResult
    public static func fill(_ texture: TSWTexture) -> TSWTexture {
        TSWTexture(texture: TextureUtils.fill(texture.texture))
    }
}

@objc(TSWTextureMipmap)
@MainActor
public final class TSWTextureMipmap: NSObject {
    var value = TextureMipmap()
    public override init() { super.init() }
    @objc(initWithWidth:height:depth:) public init(width: Int, height: Int, depth: Int) {
        value = TextureMipmap(data: nil, width: width, height: height, depth: depth)
        super.init()
    }
    @objc public var width: Int {
        get { value.width }
        set { value.width = newValue }
    }
    @objc public var height: Int {
        get { value.height }
        set { value.height = newValue }
    }
    @objc public var depth: Int {
        get { value.depth }
        set { value.depth = newValue }
    }
    @objc public var hasData: Bool { value.data != nil }
}

@objc(TSWGeometryGroup)
@MainActor
public final class TSWGeometryGroup: NSObject {
    var value: GeometryGroup
    @objc(initWithStart:count:materialIndex:) public init(start: Int, count: Int, materialIndex: Int) {
        value = GeometryGroup(start: start, count: count, materialIndex: materialIndex)
        super.init()
    }
    public override init() {
        value = GeometryGroup(start: 0, count: 0, materialIndex: 0)
        super.init()
    }
    @objc public var start: Int {
        get { value.start }
        set { value.start = newValue }
    }
    @objc public var count: Int {
        get { value.count }
        set { value.count = newValue }
    }
    @objc public var materialIndex: Int {
        get { value.materialIndex }
        set { value.materialIndex = newValue }
    }
}

@objc(TSWDrawRange)
@MainActor
public final class TSWDrawRange: NSObject {
    var value: DrawRange
    public override init() {
        value = DrawRange()
        super.init()
    }
    @objc(initWithStart:count:) public init(start: Int, count: CGFloat) {
        value = DrawRange(start: start, count: count)
        super.init()
    }
    @objc public var start: Int {
        get { value.start }
        set { value.start = newValue }
    }
    @objc public var count: CGFloat {
        get { value.count }
        set { value.count = newValue }
    }
}
