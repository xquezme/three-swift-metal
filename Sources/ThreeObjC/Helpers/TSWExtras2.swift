import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWClock)
@MainActor
public final class TSWClock: NSObject {
    private let clock = Clock()
    @objc public override init() { super.init() }
    @objc public func start() { clock.start() }
    @objc public func stop() { clock.stop() }
    @objc public func getElapsedTime() -> CGFloat { clock.getElapsedTime() }
    @objc public func getDelta() -> CGFloat { clock.getDelta() }
    @objc public var autoStart: Bool {
        get { clock.autoStart }
        set { clock.autoStart = newValue }
    }
}

@objc(TSWBufferAttribute)
@MainActor
public class TSWBufferAttribute: NSObject {
    let attribute: BufferAttribute
    init(attribute: BufferAttribute) {
        self.attribute = attribute
        super.init()
    }
    @objc(initWithFloatValues:itemSize:normalized:)
    public init(values: [CGFloat], itemSize: Int, normalized: Bool) {
        attribute = BufferAttribute(TypedArray(values, kind: .float32), itemSize, normalized)
        super.init()
    }
    @objc public var name: String {
        get { attribute.name }
        set { attribute.name = newValue }
    }
    @objc public var count: Int { attribute.count }
    @objc public var itemSize: Int {
        get { attribute.itemSize }
        set { attribute.itemSize = newValue }
    }
    @objc public var normalized: Bool {
        get { attribute.normalized }
        set { attribute.normalized = newValue }
    }
    @objc public var isPacked: Bool {
        get { attribute.isPacked }
        set { attribute.isPacked = newValue }
    }
    @objc public var packingMethod: String? {
        get { attribute.packingMethod }
        set { attribute.packingMethod = newValue }
    }
    @objc public var bytes: Int {
        get { attribute.bytes ?? 0 }
        set { attribute.bytes = newValue }
    }
    @objc(getX:) public func getX(_ index: Int) -> CGFloat { attribute.getX(index) }
    @objc(getY:) public func getY(_ index: Int) -> CGFloat { attribute.getY(index) }
    @objc(getZ:) public func getZ(_ index: Int) -> CGFloat { attribute.getZ(index) }
    @objc(setX:atIndex:) public func setX(_ value: CGFloat, at index: Int) { attribute.setX(index, value) }
    @objc(setY:atIndex:) public func setY(_ value: CGFloat, at index: Int) { attribute.setY(index, value) }
    @objc(setZ:atIndex:) public func setZ(_ value: CGFloat, at index: Int) { attribute.setZ(index, value) }
}

@objc(TSWFloat32BufferAttribute)
@MainActor
public final class TSWFloat32BufferAttribute: TSWBufferAttribute {
    @objc(initWithValues:itemSize:normalized:)
    public init(floatValues values: [CGFloat], itemSize: Int, normalized: Bool) {
        super.init(attribute: Float32BufferAttribute(values, itemSize, normalized))
    }
}

@objc(TSWFog)
@MainActor
public final class TSWFog: NSObject {
    let fog: Fog
    @objc(initWithColorHex:near:far:)
    public init(colorHex: UInt32, near: CGFloat, far: CGFloat) {
        fog = Fog(Color(Int(colorHex)), near, far)
        super.init()
    }
    @objc public var colorHex: UInt32 {
        get { UInt32(fog.color.getHex()) }
        set { fog.color.setHex(Int(newValue)) }
    }
    @objc public var near: CGFloat {
        get { fog.near }
        set { fog.near = newValue }
    }
    @objc public var far: CGFloat {
        get { fog.far }
        set { fog.far = newValue }
    }
}

@objc(TSWFogExp2)
@MainActor
public final class TSWFogExp2: NSObject {
    let fog: FogExp2
    @objc(initWithColorHex:density:)
    public init(colorHex: UInt32, density: CGFloat) {
        fog = FogExp2(Color(Int(colorHex)), density)
        super.init()
    }
    @objc public var colorHex: UInt32 {
        get { UInt32(fog.color.getHex()) }
        set { fog.color.setHex(Int(newValue)) }
    }
    @objc public var density: CGFloat {
        get { fog.density }
        set { fog.density = newValue }
    }
}

extension TSWScene {
    @objc(setFog:) public func setFog(_ fog: TSWFog?) {
        scene.fog = fog?.fog
    }
    @objc(setFogExp2:) public func setFogExp2(_ fog: TSWFogExp2?) {
        scene.fog = fog?.fog
    }
    @objc public func clearFog() { scene.fog = nil }
}

@objc(TSWColorCorrectionPass)
@MainActor
public final class TSWColorCorrectionPass: TSWPass {
    @objc public init() { super.init(pass: ColorCorrectionPass()) }
    @objc public var powRGB: TSWVector3 {
        get { TSWVector3(value: (pass as! ColorCorrectionPass).powRGB) }
        set { (pass as! ColorCorrectionPass).powRGB = newValue.value }
    }
    @objc public var mulRGB: TSWVector3 {
        get { TSWVector3(value: (pass as! ColorCorrectionPass).mulRGB) }
        set { (pass as! ColorCorrectionPass).mulRGB = newValue.value }
    }
    @objc public var addRGB: TSWVector3 {
        get { TSWVector3(value: (pass as! ColorCorrectionPass).addRGB) }
        set { (pass as! ColorCorrectionPass).addRGB = newValue.value }
    }
}

@objc(TSWDotScreenPass)
@MainActor
public final class TSWDotScreenPass: TSWPass {
    @objc public init() { super.init(pass: DotScreenPass()) }
}

@objc(TSWFXAAPass)
@MainActor
public final class TSWFXAAPass: TSWPass {
    @objc public init() { super.init(pass: FXAAPass()) }
}

@objc(TSWFilmPass)
@MainActor
public final class TSWFilmPass: TSWPass {
    @objc(initWithIntensity:grayscale:)
    public init(intensity: CGFloat, grayscale: Bool) {
        super.init(pass: FilmPass(intensity: intensity, grayscale: grayscale))
    }
}

@objc(TSWGammaCorrectionPass)
@MainActor
public final class TSWGammaCorrectionPass: TSWPass {
    @objc public init() { super.init(pass: GammaCorrectionPass()) }
}

@objc(TSWHalftonePass)
@MainActor
public final class TSWHalftonePass: TSWPass {
    @objc public init() { super.init(pass: HalftonePass()) }
}

@objc(TSWPixelationPass)
@MainActor
public final class TSWPixelationPass: TSWPass {
    @objc(initWithPixelSize:)
    public init(pixelSize: CGFloat) {
        super.init(pass: PixelationPass(pixelSize: pixelSize))
    }
}

@objc(TSWRGBShiftPass)
@MainActor
public final class TSWRGBShiftPass: TSWPass {
    @objc public init() { super.init(pass: RGBShiftPass()) }
}

@objc(TSWSobelPass)
@MainActor
public final class TSWSobelPass: TSWPass {
    @objc public init() { super.init(pass: SobelPass()) }
}

@objc(TSWTechnicolorPass)
@MainActor
public final class TSWTechnicolorPass: TSWPass {
    @objc public init() { super.init(pass: TechnicolorPass()) }
}

@objc(TSWTiltShiftPass)
@MainActor
public final class TSWTiltShiftPass: TSWPass {
    @objc(initWithFocus:)
    public init(focus: CGFloat) {
        super.init(pass: TiltShiftPass(focus: focus))
    }
}

@objc(TSWVignettePass)
@MainActor
public final class TSWVignettePass: TSWPass {
    @objc public init() { super.init(pass: VignettePass()) }
    @objc public var offset: CGFloat {
        get { (pass as! VignettePass).offset }
        set { (pass as! VignettePass).offset = newValue }
    }
    @objc public var darkness: CGFloat {
        get { (pass as! VignettePass).darkness }
        set { (pass as! VignettePass).darkness = newValue }
    }
}

@objc(TSWBokehPass)
@MainActor
public final class TSWBokehPass: TSWPass {
    @objc(initWithScene:camera:focus:aperture:maxblur:)
    public init(scene: TSWScene, camera: TSWObject3D, focus: CGFloat, aperture: CGFloat, maxblur: CGFloat) {
        let cameraObject = (camera.object as? Camera) ?? PerspectiveCamera()
        super.init(
            pass: BokehPass(
                scene: scene.scene,
                camera: cameraObject,
                focus: focus,
                aperture: aperture,
                maxblur: maxblur,
            )
        )
    }
}
