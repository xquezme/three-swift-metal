import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWWater2Options)
@MainActor
public final class TSWWater2Options: NSObject {
    @objc public var color: TSWColor = TSWColor(hex: 0xffffff)
    @objc public var textureWidth: Int = 512
    @objc public var textureHeight: Int = 512
    @objc public var clipBias: CGFloat = 0
    @objc public var flowDirection: TSWVector2 = TSWVector2(x: 1, y: 0)
    @objc public var flowSpeed: CGFloat = 0.03
    @objc public var reflectivity: CGFloat = 0.02
    @objc public var scale: CGFloat = 1
    public override init() { super.init() }
}

@objc(TSWWater2)
@MainActor
public final class TSWWater2: TSWObject3D {
    private var water: Water2 { object as! Water2 }

    public override init() {
        super.init(object: Water2(geometry: PlaneGeometry(1, 1)))
    }

    @objc(initWithGeometry:options:)
    public init(geometry: TSWGeometry, options: TSWWater2Options) {
        super.init(
            object: Water2(
                geometry: geometry.geometry,
                options: .init(
                    color: options.color.value,
                    textureWidth: options.textureWidth,
                    textureHeight: options.textureHeight,
                    clipBias: options.clipBias,
                    flowDirection: options.flowDirection.value,
                    flowSpeed: options.flowSpeed,
                    reflectivity: options.reflectivity,
                    scale: options.scale,
                ),
            )
        )
    }

    @objc public func dispose() { water.dispose() }
}

@objc(TSWReflectorForSSRPassOptions)
@MainActor
public final class TSWReflectorForSSRPassOptions: NSObject {
    @objc public var color: TSWColor = TSWColor(hex: 0x7F7F7F)
    @objc public var textureWidth: Int = 512
    @objc public var textureHeight: Int = 512
    @objc public var clipBias: CGFloat = 0
    @objc public var resolution: TSWVector2 = TSWVector2(x: 512, y: 512)
    @objc public var maxDistance: CGFloat = 180
    @objc public var opacity: CGFloat = 0.5
    public override init() { super.init() }
}

@objc(TSWReflectorForSSRPass)
@MainActor
public final class TSWReflectorForSSRPass: TSWObject3D {
    private var reflector: ReflectorForSSRPass { object as! ReflectorForSSRPass }

    public override init() {
        super.init(object: ReflectorForSSRPass(geometry: PlaneGeometry(1, 1)))
    }

    @objc(initWithGeometry:options:)
    public init(geometry: TSWGeometry, options: TSWReflectorForSSRPassOptions) {
        super.init(
            object: ReflectorForSSRPass(
                geometry: geometry.geometry,
                options: .init(
                    color: options.color.value,
                    textureWidth: options.textureWidth,
                    textureHeight: options.textureHeight,
                    clipBias: options.clipBias,
                    resolution: options.resolution.value,
                    maxDistance: options.maxDistance,
                    opacity: options.opacity,
                ),
            )
        )
    }

    @objc public var maxDistance: CGFloat {
        get { reflector.maxDistance }
        set { reflector.maxDistance = newValue }
    }

    @objc public var opacity: CGFloat {
        get { reflector.opacity }
        set { reflector.opacity = newValue }
    }

    @objc(doRenderWithRenderer:scene:camera:)
    public func doRender(renderer: TSWOffscreenRenderer, scene: TSWScene, camera: TSWPerspectiveCamera) {
        guard let metalRenderer = renderer.renderer else { return }
        reflector.doRender(renderer: metalRenderer, scene: scene.scene, camera: camera.camera)
    }

    @objc public func dispose() { reflector.dispose() }
}

@objc(TSWSculptorUtils)
@MainActor
public final class TSWSculptorUtils: NSObject {
    @objc(triangleInsideSphere:radiusSquared:v1:v2:v3:)
    public static func triangleInsideSphere(
        _ point: TSWVector3,
        radiusSquared: CGFloat,
        v1: TSWVector3,
        v2: TSWVector3,
        v3: TSWVector3,
    ) -> Bool {
        SculptorUtils.triangleInsideSphere(point.value, radiusSquared, v1.value, v2.value, v3.value)
    }

    @objc public static func falloff(_ dist: CGFloat) -> CGFloat {
        SculptorUtils.falloff(dist)
    }

    @objc(tidy:)
    public static func tidy(_ array: [NSNumber]) -> [NSNumber] {
        var values = array.map(\.intValue)
        SculptorUtils.tidy(&values)
        return values.map { NSNumber(value: $0) }
    }

    @objc public static func getMemory(_ byteLength: Int) -> Int {
        SculptorUtils.getMemory(byteLength)
    }

    @objc public static var TRI_INDEX: UInt32 { SculptorUtils.TRI_INDEX }
    @objc public static var MAX_FLAG: Int32 { SculptorUtils.MAX_FLAG }
}

@objc(TSWWebGL)
@MainActor
public final class TSWWebGL: NSObject {
    @objc public static func isWebGL2Available() -> Bool { WebGL.isWebGL2Available() }
    @objc(isColorSpaceAvailable:) public static func isColorSpaceAvailable(_ colorSpace: String) -> Bool {
        WebGL.isColorSpaceAvailable(colorSpace)
    }
    @objc public static func getWebGL2ErrorMessage() -> String { WebGL.getWebGL2ErrorMessage() }
}

@objc(TSWWebGPU)
@MainActor
public final class TSWWebGPU: NSObject {
    @objc public static func isAvailable() -> Bool { WebGPU.isAvailable() }
    @objc public static func getErrorMessage() -> String { WebGPU.getErrorMessage() }
}
