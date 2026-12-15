import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWVOXChunk)
@MainActor
public final class TSWVOXChunk: NSObject {
    var value: VOXChunk
    public override init() {
        value = VOXChunk()
        super.init()
    }
    @objc public var data: [UInt8] {
        get { value.data }
        set { value.data = newValue }
    }
    @objc public var palette: [UInt32] {
        get { value.palette }
        set { value.palette = newValue }
    }
}

@objc(TSWVOXMesh)
@MainActor
public final class TSWVOXMesh: TSWObject3D {
    public override init() { super.init(object: VOXMesh()) }
    @objc(initWithChunk:) public init(chunk: TSWVOXChunk) {
        super.init(object: VOXMesh(chunk: chunk.value))
    }
}

@objc(TSWVOXData3DTexture)
@MainActor
public final class TSWVOXData3DTexture: NSObject {
    let value: VOXData3DTexture
    public override init() {
        value = VOXData3DTexture()
        super.init()
    }
    @objc(initWithChunk:) public init(chunk: TSWVOXChunk) {
        value = VOXData3DTexture(chunk: chunk.value)
        super.init()
    }
}

@objc(TSWSkyMesh)
@MainActor
public final class TSWSkyMesh: TSWObject3D {
    public override init() { super.init(object: SkyMesh()) }
    private var sky: SkyMesh { object as! SkyMesh }
    @objc public var turbidity: CGFloat {
        get { sky.turbidity }
        set { sky.turbidity = newValue }
    }
    @objc public var rayleigh: CGFloat {
        get { sky.rayleigh }
        set { sky.rayleigh = newValue }
    }
    @objc public var mieCoefficient: CGFloat {
        get { sky.mieCoefficient }
        set { sky.mieCoefficient = newValue }
    }
    @objc public var mieDirectionalG: CGFloat {
        get { sky.mieDirectionalG }
        set { sky.mieDirectionalG = newValue }
    }
    @objc public var cloudCoverage: CGFloat {
        get { sky.cloudCoverage }
        set { sky.cloudCoverage = newValue }
    }
    @objc public var showSunDisc: CGFloat {
        get { sky.showSunDisc }
        set { sky.showSunDisc = newValue }
    }
}

@objc(TSWWaterMeshOptions)
@MainActor
public final class TSWWaterMeshOptions: NSObject {
    @objc public var resolutionScale: CGFloat = 0.5
    @objc public var alpha: CGFloat = 1
    @objc public var size: CGFloat = 1
    @objc public var distortionScale: CGFloat = 20
    public override init() { super.init() }
}

@objc(TSWWaterMesh)
@MainActor
public final class TSWWaterMesh: TSWObject3D {
    public override init() { super.init(object: WaterMesh(geometry: PlaneGeometry(1, 1))) }
    @objc(initWithGeometry:options:) public init(geometry: TSWGeometry, options: TSWWaterMeshOptions) {
        super.init(
            object: WaterMesh(
                geometry: geometry.geometry,
                options: .init(
                    resolutionScale: options.resolutionScale,
                    alpha: options.alpha,
                    size: options.size,
                    distortionScale: options.distortionScale,
                ),
            )
        )
    }
    private var water: WaterMesh { object as! WaterMesh }
    @objc public var alpha: CGFloat {
        get { water.alpha }
        set { water.alpha = newValue }
    }
    @objc public var size: CGFloat {
        get { water.size }
        set { water.size = newValue }
    }
    @objc public var distortionScale: CGFloat {
        get { water.distortionScale }
        set { water.distortionScale = newValue }
    }
}

@objc(TSWWater2MeshOptions)
@MainActor
public final class TSWWater2MeshOptions: NSObject {
    @objc public var flowSpeed: CGFloat = 0.03
    @objc public var reflectivity: CGFloat = 0.02
    @objc public var scale: CGFloat = 1
    public override init() { super.init() }
}

@objc(TSWWater2Mesh)
@MainActor
public final class TSWWater2Mesh: TSWObject3D {
    public override init() { super.init(object: Water2Mesh(geometry: PlaneGeometry(1, 1))) }
    @objc(initWithGeometry:options:) public init(geometry: TSWGeometry, options: TSWWater2MeshOptions) {
        super.init(
            object: Water2Mesh(
                geometry: geometry.geometry,
                options: .init(
                    flowSpeed: options.flowSpeed,
                    reflectivity: options.reflectivity,
                    scale: options.scale,
                ),
            )
        )
    }
    private var water: Water2Mesh { object as! Water2Mesh }
    @objc public var flowSpeed: CGFloat {
        get { water.flowSpeed }
        set { water.flowSpeed = newValue }
    }
    @objc public var reflectivity: CGFloat {
        get { water.reflectivity }
        set { water.reflectivity = newValue }
    }
    @objc public var normalScale: CGFloat {
        get { water.normalScale }
        set { water.normalScale = newValue }
    }
}
