import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWAnaglyphEffect)
@MainActor
public final class TSWAnaglyphEffect: NSObject {
    private var effect: AnaglyphEffect?

    @objc(initWithRenderer:width:height:)
    public init(renderer: TSWOffscreenRenderer, width: Int, height: Int) {
        if let metalRenderer = renderer.renderer {
            effect = AnaglyphEffect(renderer: metalRenderer, width: width, height: height)
        }
        super.init()
    }

    @objc public var colorMatrixLeft: [CGFloat] {
        get { effect?.colorMatrixLeft.elements ?? [] }
        set {
            if var matrix = effect?.colorMatrixLeft {
                matrix.fromArray(newValue)
                effect?.colorMatrixLeft = matrix
            }
        }
    }

    @objc public var colorMatrixRight: [CGFloat] {
        get { effect?.colorMatrixRight.elements ?? [] }
        set {
            if var matrix = effect?.colorMatrixRight {
                matrix.fromArray(newValue)
                effect?.colorMatrixRight = matrix
            }
        }
    }

    @objc public var eyeSep: CGFloat {
        get { effect?.eyeSep ?? 0.064 }
        set { effect?.eyeSep = newValue }
    }

    @objc public var planeDistance: CGFloat {
        get { effect?.planeDistance ?? 0.5 }
        set { effect?.planeDistance = newValue }
    }

    @objc(setSizeWidth:height:)
    public func setSize(width: Int, height: Int) {
        effect?.setSize(width: width, height: height)
    }

    @objc(renderScene:camera:)
    public func render(_ scene: TSWScene, camera: TSWPerspectiveCamera) {
        effect?.render(scene.scene, camera.camera)
    }

    @objc public func dispose() {
        effect?.dispose()
        effect = nil
    }
}
