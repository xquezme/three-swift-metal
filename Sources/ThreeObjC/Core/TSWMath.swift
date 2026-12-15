import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWVector2)
@MainActor
public final class TSWVector2: NSObject {
    var value: Vector2
    public override init() {
        value = Vector2()
        super.init()
    }
    init(value: Vector2) {
        self.value = value
        super.init()
    }
    @objc public init(x: CGFloat, y: CGFloat) {
        value = Vector2(x, y)
        super.init()
    }
    @objc public var x: CGFloat {
        get { value.x }
        set { value.x = newValue }
    }
    @objc public var y: CGFloat {
        get { value.y }
        set { value.y = newValue }
    }
    @objc(setX:y:) public func set(_ x: CGFloat, _ y: CGFloat) { value.set(x, y) }
    @objc public func clone() -> TSWVector2 { TSWVector2(value: value.clone()) }
    @objc public func add(_ other: TSWVector2) -> TSWVector2 {
        value.add(other.value)
        return self
    }
    @objc public func sub(_ other: TSWVector2) -> TSWVector2 {
        value.sub(other.value)
        return self
    }
    @objc public func multiplyScalar(_ scalar: CGFloat) -> TSWVector2 {
        value.multiplyScalar(scalar)
        return self
    }
    @objc public func length() -> CGFloat { value.length() }
    @objc public func dot(_ other: TSWVector2) -> CGFloat { value.dot(other.value) }
    @objc public func distanceTo(_ other: TSWVector2) -> CGFloat { value.distanceTo(other.value) }
}

@objc(TSWVector3)
@MainActor
public final class TSWVector3: NSObject {
    var value: Vector3
    public override init() {
        value = Vector3()
        super.init()
    }
    init(value: Vector3) {
        self.value = value
        super.init()
    }
    @objc public init(x: CGFloat, y: CGFloat, z: CGFloat) {
        value = Vector3(x, y, z)
        super.init()
    }
    @objc public var x: CGFloat {
        get { value.x }
        set { value.x = newValue }
    }
    @objc public var y: CGFloat {
        get { value.y }
        set { value.y = newValue }
    }
    @objc public var z: CGFloat {
        get { value.z }
        set { value.z = newValue }
    }
    @objc(setX:y:z:) public func set(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) { value.set(x, y, z) }
    @objc public func clone() -> TSWVector3 { TSWVector3(value: value.clone()) }
    @objc public func copy(_ other: TSWVector3) -> TSWVector3 {
        value.copy(other.value)
        return self
    }
    @objc public func add(_ other: TSWVector3) -> TSWVector3 {
        value.add(other.value)
        return self
    }
    @objc public func sub(_ other: TSWVector3) -> TSWVector3 {
        value.sub(other.value)
        return self
    }
    @objc public func addScalar(_ scalar: CGFloat) -> TSWVector3 {
        value.addScalar(scalar)
        return self
    }
    @objc public func subScalar(_ scalar: CGFloat) -> TSWVector3 {
        value.subScalar(scalar)
        return self
    }
    @objc public func multiplyScalar(_ scalar: CGFloat) -> TSWVector3 {
        value.multiplyScalar(scalar)
        return self
    }
    @objc public func divideScalar(_ scalar: CGFloat) -> TSWVector3 {
        value.divideScalar(scalar)
        return self
    }
    @objc public func normalize() -> TSWVector3 {
        value.normalize()
        return self
    }
    @objc public func negate() -> TSWVector3 {
        value.negate()
        return self
    }
    @objc public func length() -> CGFloat { value.length() }
    @objc public func lengthSq() -> CGFloat { value.lengthSq() }
    @objc public func dot(_ other: TSWVector3) -> CGFloat { value.dot(other.value) }
    @objc public func distanceTo(_ other: TSWVector3) -> CGFloat { value.distanceTo(other.value) }
    @objc public func cross(_ other: TSWVector3) -> TSWVector3 {
        value.cross(other.value)
        return self
    }
    @objc(lerpVectors:v:t:) public func lerpVectors(_ a: TSWVector3, _ b: TSWVector3, _ t: CGFloat) {
        value.lerpVectors(a.value, b.value, t)
    }
    @objc public func applyQuaternion(_ quaternion: TSWQuaternion) -> TSWVector3 {
        value.applyQuaternion(quaternion.value)
        return self
    }
    @objc public func applyMatrix4(_ matrix: TSWMatrix4) -> TSWVector3 {
        value.applyMatrix4(matrix.value)
        return self
    }
}

@objc(TSWVector4)
@MainActor
public final class TSWVector4: NSObject {
    var value: Vector4
    public override init() {
        value = Vector4()
        super.init()
    }
    init(value: Vector4) {
        self.value = value
        super.init()
    }
    @objc public init(x: CGFloat, y: CGFloat, z: CGFloat, w: CGFloat) {
        value = Vector4(x, y, z, w)
        super.init()
    }
    @objc public var x: CGFloat {
        get { value.x }
        set { value.x = newValue }
    }
    @objc public var y: CGFloat {
        get { value.y }
        set { value.y = newValue }
    }
    @objc public var z: CGFloat {
        get { value.z }
        set { value.z = newValue }
    }
    @objc public var w: CGFloat {
        get { value.w }
        set { value.w = newValue }
    }
    @objc(setX:y:z:w:) public func set(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat) {
        value.set(x, y, z, w)
    }
    @objc public func clone() -> TSWVector4 { TSWVector4(value: value.clone()) }
}

@objc(TSWColor)
@MainActor
public final class TSWColor: NSObject {
    var value: Color
    public override init() {
        value = Color()
        super.init()
    }
    init(value: Color) {
        self.value = value
        super.init()
    }
    @objc public init(hex: Int) {
        value = Color(hex)
        super.init()
    }
    @objc public init(red: CGFloat, green: CGFloat, blue: CGFloat) {
        value = Color(red, green, blue)
        super.init()
    }
    @objc public var r: CGFloat {
        get { value.r }
        set { value.r = newValue }
    }
    @objc public var g: CGFloat {
        get { value.g }
        set { value.g = newValue }
    }
    @objc public var b: CGFloat {
        get { value.b }
        set { value.b = newValue }
    }
    @objc(setHex:) public func setHex(_ hex: Int) { value.setHex(hex) }
    @objc public func getHex() -> Int { value.getHex() }
    @objc public func getHexString() -> String { value.getHexString() }
    @objc public func clone() -> TSWColor { TSWColor(value: value.clone()) }
    @objc public func copy(_ other: TSWColor) -> TSWColor {
        value.copy(other.value)
        return self
    }
    @objc(setRGBRed:green:blue:) public func setRGB(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat) { value.setRGB(r, g, b) }
    @objc public func multiplyScalar(_ scalar: CGFloat) -> TSWColor {
        value.multiplyScalar(scalar)
        return self
    }
    @objc(lerpColors:toColor:alpha:) public func lerpColors(_ a: TSWColor, _ b: TSWColor, _ alpha: CGFloat) {
        value.lerpColors(a.value, b.value, alpha)
    }
}

@objc(TSWQuaternion)
@MainActor
public final class TSWQuaternion: NSObject {
    var value: Quaternion
    public override init() {
        value = Quaternion()
        super.init()
    }
    init(value: Quaternion) {
        self.value = value
        super.init()
    }
    @objc public init(x: CGFloat, y: CGFloat, z: CGFloat, w: CGFloat) {
        value = Quaternion(x, y, z, w)
        super.init()
    }
    @objc public var x: CGFloat {
        get { value.x }
        set { value.x = newValue }
    }
    @objc public var y: CGFloat {
        get { value.y }
        set { value.y = newValue }
    }
    @objc public var z: CGFloat {
        get { value.z }
        set { value.z = newValue }
    }
    @objc public var w: CGFloat {
        get { value.w }
        set { value.w = newValue }
    }
    @objc(setX:y:z:w:) public func set(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat) {
        value.set(x, y, z, w)
    }
    @objc public func clone() -> TSWQuaternion { TSWQuaternion(value: value.clone()) }
    @objc public func copy(_ other: TSWQuaternion) -> TSWQuaternion {
        value.copy(other.value)
        return self
    }
    @objc public func multiply(_ other: TSWQuaternion) -> TSWQuaternion {
        value.multiply(other.value)
        return self
    }
    @objc public func normalize() -> TSWQuaternion {
        value.normalize()
        return self
    }
    @objc(setFromAxisAngle:angle:) public func setFromAxisAngle(_ axis: TSWVector3, _ angle: CGFloat) {
        value.setFromAxisAngle(axis.value, angle)
    }
    @objc(setFromEuler:) public func setFromEuler(_ euler: TSWEuler) { value.setFromEuler(euler.value) }
}

@objc(TSWEuler)
@MainActor
public final class TSWEuler: NSObject {
    var value: Euler
    public override init() {
        value = Euler()
        super.init()
    }
    init(value: Euler) {
        self.value = value
        super.init()
    }
    @objc public init(x: CGFloat, y: CGFloat, z: CGFloat) {
        value = Euler(x, y, z)
        super.init()
    }
    @objc public var x: CGFloat {
        get { value.x }
        set { value.x = newValue }
    }
    @objc public var y: CGFloat {
        get { value.y }
        set { value.y = newValue }
    }
    @objc public var z: CGFloat {
        get { value.z }
        set { value.z = newValue }
    }
    @objc(setX:y:z:) public func set(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) { value.set(x, y, z) }
    @objc public func clone() -> TSWEuler { TSWEuler(value: value.clone()) }
}

@objc(TSWMatrix4)
@MainActor
public final class TSWMatrix4: NSObject {
    var value: Matrix4
    public override init() {
        value = Matrix4()
        super.init()
    }
    init(value: Matrix4) {
        self.value = value
        super.init()
    }
    @objc public var elements: [CGFloat] { value.elements }
    @objc public func identity() -> TSWMatrix4 {
        value.identity()
        return self
    }
    @objc public func clone() -> TSWMatrix4 { TSWMatrix4(value: value.clone()) }
    @objc public func copy(_ other: TSWMatrix4) -> TSWMatrix4 {
        value.copy(other.value)
        return self
    }
    @objc public func multiply(_ other: TSWMatrix4) -> TSWMatrix4 {
        value.multiply(other.value)
        return self
    }
    @objc public func invert() -> TSWMatrix4 {
        value.invert()
        return self
    }
    @objc public func transpose() -> TSWMatrix4 {
        value.transpose()
        return self
    }
    @objc(makeTranslationX:y:z:) public func makeTranslation(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) {
        value.makeTranslation(x, y, z)
    }
    @objc(makeScaleX:y:z:) public func makeScale(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) { value.makeScale(x, y, z) }
    @objc(makeRotationX:) public func makeRotationX(_ theta: CGFloat) { value.makeRotationX(theta) }
    @objc(makeRotationY:) public func makeRotationY(_ theta: CGFloat) { value.makeRotationY(theta) }
    @objc(makeRotationZ:) public func makeRotationZ(_ theta: CGFloat) { value.makeRotationZ(theta) }
    @objc public func determinant() -> CGFloat { value.determinant() }
}

@objc(TSWPlane)
@MainActor
public final class TSWPlane: NSObject {
    var value: Plane
    public override init() {
        value = Plane()
        super.init()
    }
    init(value: Plane) {
        self.value = value
        super.init()
    }
    @objc public init(normal: TSWVector3, constant: CGFloat) {
        value = Plane(normal.value, constant)
        super.init()
    }
    @objc public var normal: TSWVector3 { TSWVector3(value: value.normal) }
    @objc public var constant: CGFloat {
        get { value.constant }
        set { value.constant = newValue }
    }
    @objc public func distanceToPoint(_ point: TSWVector3) -> CGFloat { value.distanceToPoint(point.value) }
}

@objc(TSWRay)
@MainActor
public final class TSWRay: NSObject {
    var value: Ray
    public override init() {
        value = Ray()
        super.init()
    }
    init(value: Ray) {
        self.value = value
        super.init()
    }
    @objc public init(origin: TSWVector3, direction: TSWVector3) {
        value = Ray(origin.value, direction.value)
        super.init()
    }
    @objc public var origin: TSWVector3 {
        get { TSWVector3(value: value.origin) }
        set { value.origin.copy(newValue.value) }
    }
    @objc public var direction: TSWVector3 {
        get { TSWVector3(value: value.direction) }
        set { value.direction.copy(newValue.value) }
    }
    @objc(intersectSphere:) public func intersectSphere(_ sphere: TSWSphere) -> TSWVector3? {
        var target = Vector3()
        guard let result = value.intersectSphere(sphere.value, &target) else { return nil }
        return TSWVector3(value: result)
    }
    @objc(distanceToPoint:) public func distanceToPoint(_ point: TSWVector3) -> CGFloat {
        value.distanceToPoint(point.value)
    }
}

@objc(TSWSphere)
@MainActor
public final class TSWSphere: NSObject {
    var value: Sphere
    public override init() {
        value = Sphere()
        super.init()
    }
    init(value: Sphere) {
        self.value = value
        super.init()
    }
    @objc public init(center: TSWVector3, radius: CGFloat) {
        value = Sphere(center.value, radius)
        super.init()
    }
    @objc public var center: TSWVector3 {
        get { TSWVector3(value: value.center) }
        set { value.center.copy(newValue.value) }
    }
    @objc public var radius: CGFloat {
        get { value.radius }
        set { value.radius = newValue }
    }
    @objc public func containsPoint(_ point: TSWVector3) -> Bool { value.containsPoint(point.value) }
    @objc public func distanceToPoint(_ point: TSWVector3) -> CGFloat { value.distanceToPoint(point.value) }
}

@objc(TSWBox3)
@MainActor
public final class TSWBox3: NSObject {
    var value: Box3
    public override init() {
        value = Box3()
        super.init()
    }
    init(value: Box3) {
        self.value = value
        super.init()
    }
    @objc public init(min: TSWVector3, max: TSWVector3) {
        value = Box3(min.value, max.value)
        super.init()
    }
    @objc public var min: TSWVector3 {
        get { TSWVector3(value: value.min) }
        set { value.min.copy(newValue.value) }
    }
    @objc public var max: TSWVector3 {
        get { TSWVector3(value: value.max) }
        set { value.max.copy(newValue.value) }
    }
    @objc public func containsPoint(_ point: TSWVector3) -> Bool { value.containsPoint(point.value) }
    @objc public func getSize() -> TSWVector3 {
        var size = Vector3()
        value.getSize(&size)
        return TSWVector3(value: size)
    }
    @objc public func intersect(_ other: TSWBox3) -> TSWBox3 {
        var copy = value
        copy.intersect(other.value)
        return TSWBox3(value: copy)
    }
}

@objc(TSWSimplexNoise)
@MainActor
public final class TSWSimplexNoise: NSObject {
    private let noiseValue: SimplexNoise

    public override init() {
        noiseValue = SimplexNoise()
        super.init()
    }

    @objc(noiseX:y:) public func noise(_ x: CGFloat, _ y: CGFloat) -> CGFloat {
        noiseValue.noise(x, y)
    }

    @objc(noise3dX:y:z:) public func noise3d(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> CGFloat {
        noiseValue.noise3d(x, y, z)
    }

    @objc(noise4dX:y:z:w:) public func noise4d(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat) -> CGFloat {
        noiseValue.noise4d(x, y, z, w)
    }
}

@objc(TSWDecalVertex)
@MainActor
public final class TSWDecalVertex: NSObject {
    var value: DecalVertex

    public override init() {
        value = DecalVertex(Vector3())
        super.init()
    }

    init(value: DecalVertex) {
        self.value = value
        super.init()
    }

    @objc(initWithPosition:normal:)
    public init(position: TSWVector3, normal: TSWVector3?) {
        value = DecalVertex(position.value, normal?.value)
        super.init()
    }

    @objc public var position: TSWVector3 {
        get { TSWVector3(value: value.position) }
        set { value.position = newValue.value }
    }

    @objc public var normal: TSWVector3? {
        get { value.normal.map { TSWVector3(value: $0) } }
        set { value.normal = newValue?.value }
    }

    @objc public func clone() -> TSWDecalVertex {
        TSWDecalVertex(value: value.clone())
    }
}
