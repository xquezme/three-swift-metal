import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWSSAOPass)
@MainActor
public final class TSWSSAOPass: NSObject {
    let value: SSAOPass
    @objc(initWithScene:camera:width:height:kernelSize:) public init(
        scene: TSWScene,
        camera: TSWPerspectiveCamera,
        width: Int,
        height: Int,
        kernelSize: Int,
    ) {
        value = SSAOPass(
            scene: scene.scene,
            camera: camera.camera,
            width: width,
            height: height,
            kernelSize: kernelSize,
        )
        super.init()
    }
    @objc public var kernelRadius: CGFloat {
        get { value.kernelRadius }
        set { value.kernelRadius = newValue }
    }
    @objc public var minDistance: CGFloat {
        get { value.minDistance }
        set { value.minDistance = newValue }
    }
    @objc public var maxDistance: CGFloat {
        get { value.maxDistance }
        set { value.maxDistance = newValue }
    }
    @objc public var output: Int {
        get { value.output }
        set { value.output = newValue }
    }
    @objc(setSizeWidth:height:) public func setSize(_ width: Int, _ height: Int) {
        value.setSize(width: width, height: height)
    }
    @objc public func dispose() { value.dispose() }
}

@objc(TSWSAOPass)
@MainActor
public final class TSWSAOPass: NSObject {
    let value: SAOPass
    @objc(initWithScene:camera:width:height:) public init(
        scene: TSWScene,
        camera: TSWPerspectiveCamera,
        width: Int,
        height: Int,
    ) {
        value = SAOPass(
            scene: scene.scene,
            camera: camera.camera,
            resolution: Vector2(CGFloat(width), CGFloat(height)),
        )
        super.init()
    }
    @objc public var output: Int {
        get { value.output.rawValue }
        set { value.output = SAOPass.Output(rawValue: newValue) ?? .beauty }
    }
    @objc public var saoIntensity: CGFloat {
        get { value.params.saoIntensity }
        set { value.params.saoIntensity = newValue }
    }
    @objc public var kernelRadius: CGFloat {
        get { value.params.saoKernelRadius }
        set { value.params.saoKernelRadius = newValue }
    }
    @objc public var blur: Bool {
        get { value.params.saoBlur }
        set { value.params.saoBlur = newValue }
    }
    @objc(setSizeWidth:height:) public func setSize(_ width: Int, _ height: Int) {
        value.setSize(width: width, height: height)
    }
    @objc public func dispose() { value.dispose() }
}

@objc(TSWGTAOPass)
@MainActor
public final class TSWGTAOPass: NSObject {
    let value: GTAOPass
    @objc(initWithScene:camera:width:height:) public init(
        scene: TSWScene,
        camera: TSWPerspectiveCamera,
        width: Int,
        height: Int,
    ) {
        value = GTAOPass(scene: scene.scene, camera: camera.camera, width: width, height: height)
        super.init()
    }
    @objc public var output: Int {
        get { value.output }
        set { value.output = newValue }
    }
    @objc public var blendIntensity: CGFloat {
        get { value.blendIntensity }
        set { value.blendIntensity = newValue }
    }
    @objc public var pdRings: CGFloat {
        get { value.pdRings }
        set { value.pdRings = newValue }
    }
    @objc public var pdSamples: Int {
        get { value.pdSamples }
        set { value.pdSamples = newValue }
    }
    @objc(setSizeWidth:height:) public func setSize(_ width: Int, _ height: Int) {
        value.setSize(width: width, height: height)
    }
    @objc public func dispose() { value.dispose() }
}
