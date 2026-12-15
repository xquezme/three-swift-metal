import Foundation
import ThreeSwift

@objc(TSWMaskPass)
@MainActor
public final class TSWMaskPass: TSWPass {
    private var maskPass: MaskPass { pass as! MaskPass }

    @objc(initWithScene:camera:)
    public init(scene: TSWScene, camera: TSWObject3D) {
        let cameraObject = (camera.object as? Camera) ?? PerspectiveCamera()
        super.init(pass: MaskPass(scene: scene.scene, camera: cameraObject))
    }

    @objc public var inverse: Bool {
        get { maskPass.inverse }
        set { maskPass.inverse = newValue }
    }
}

@objc(TSWClearMaskPass)
@MainActor
public final class TSWClearMaskPass: TSWPass {
    @objc public init() {
        super.init(pass: ClearMaskPass())
    }
}
