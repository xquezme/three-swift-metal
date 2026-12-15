import CoreGraphics
import Foundation
import ThreePostprocessing
import ThreeSwift

@objc(TSWOutlinePass)
@MainActor
public final class TSWOutlinePass: NSObject {
    let value: OutlinePass
    @objc(initWithWidth:height:scene:camera:) public init(
        width: CGFloat,
        height: CGFloat,
        scene: TSWScene,
        camera: TSWPerspectiveCamera,
    ) {
        value = OutlinePass(resolution: Vector2(width, height), scene: scene.scene, camera: camera.camera)
        super.init()
    }
    @objc public var edgeStrength: CGFloat {
        get { value.edgeStrength }
        set { value.edgeStrength = newValue }
    }
    @objc public var edgeThickness: CGFloat {
        get { value.edgeThickness }
        set { value.edgeThickness = newValue }
    }
    @objc public var edgeGlow: CGFloat {
        get { value.edgeGlow }
        set { value.edgeGlow = newValue }
    }
    @objc public var pulsePeriod: CGFloat {
        get { value.pulsePeriod }
        set { value.pulsePeriod = newValue }
    }
    @objc public var downSampleRatio: CGFloat {
        get { value.downSampleRatio }
        set { value.downSampleRatio = newValue }
    }
    @objc public var usePatternTexture: Bool {
        get { value.usePatternTexture }
        set { value.usePatternTexture = newValue }
    }
    @objc(setSelectedObjects:) public func setSelectedObjects(_ objects: [TSWObject3D]) {
        value.selectedObjects = objects.map(\.object)
    }
    @objc(setSizeWidth:height:) public func setSize(width: Int, height: Int) {
        value.setSize(width: width, height: height)
    }
    @objc public func dispose() { value.dispose() }
}
