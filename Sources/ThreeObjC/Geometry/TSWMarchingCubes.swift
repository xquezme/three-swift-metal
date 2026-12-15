import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWMarchingCubes)
@MainActor
public final class TSWMarchingCubes: TSWObject3D {
    private var cubes: MarchingCubes { object as! MarchingCubes }
    public override init() {
        super.init(object: MarchingCubes(resolution: 28))
    }
    @objc(initWithResolution:material:) public init(resolution: Int, material: TSWMaterial) {
        super.init(object: MarchingCubes(resolution: resolution, material: material.material))
    }
    @objc public var isMarchingCubes: Bool { cubes.isMarchingCubes }
    @objc public var isolation: CGFloat {
        get { cubes.isolation }
        set { cubes.isolation = newValue }
    }
    @objc public var enableUvs: Bool {
        get { cubes.enableUvs }
        set { cubes.enableUvs = newValue }
    }
    @objc public var enableColors: Bool {
        get { cubes.enableColors }
        set { cubes.enableColors = newValue }
    }
    @objc(initFieldWithResolution:) public func initField(_ resolution: Int) { cubes.initField(resolution) }
    @objc(addBallX:y:z:strength:subtract:color:) public func addBall(
        ballx: CGFloat,
        bally: CGFloat,
        ballz: CGFloat,
        strength: CGFloat,
        subtract: CGFloat,
        color: TSWColor?,
    ) {
        cubes.addBall(
            ballx: ballx,
            bally: bally,
            ballz: ballz,
            strength: strength,
            subtract: subtract,
            colors: color?.value,
        )
    }
    @objc(addPlaneXWithStrength:subtract:) public func addPlaneX(strength: CGFloat, subtract: CGFloat) {
        cubes.addPlaneX(strength: strength, subtract: subtract)
    }
    @objc(addPlaneYWithStrength:subtract:) public func addPlaneY(strength: CGFloat, subtract: CGFloat) {
        cubes.addPlaneY(strength: strength, subtract: subtract)
    }
    @objc(addPlaneZWithStrength:subtract:) public func addPlaneZ(strength: CGFloat, subtract: CGFloat) {
        cubes.addPlaneZ(strength: strength, subtract: subtract)
    }
    @objc public func reset() { cubes.reset() }
    @objc public func update() { cubes.update() }
}
