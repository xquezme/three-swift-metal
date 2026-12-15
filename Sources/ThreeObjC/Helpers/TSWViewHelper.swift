import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWViewHelper)
@MainActor
public final class TSWViewHelper: TSWObject3D {
    public override init() { super.init(object: ViewHelper(camera: PerspectiveCamera())) }
    @objc(initWithCamera:) public init(camera: TSWPerspectiveCamera) {
        super.init(object: ViewHelper(camera: camera.camera))
    }
    private var helper: ViewHelper { object as! ViewHelper }
    @objc public var isViewHelper: Bool { helper.isViewHelper }
    @objc public var animating: Bool { helper.animating }
    @objc public var labelFont: String {
        get { helper.labelFont }
        set { helper.labelFont = newValue }
    }
    @objc public var labelRadius: CGFloat {
        get { helper.labelRadius }
        set { helper.labelRadius = newValue }
    }
    @objc(setLabelsX:y:z:) public func setLabels(_ x: String, _ y: String, _ z: String) { helper.setLabels(x, y, z) }
    @objc(setLabelStyleFont:color:radius:) public func setLabelStyle(font: String, color: TSWColor, radius: CGFloat) {
        helper.setLabelStyle(font: font, color: color.value, radius: radius)
    }
    @objc(handleClickX:y:) public func handleClick(_ x: CGFloat, _ y: CGFloat) -> Bool { helper.handleClick(x, y) }
    @objc(updateDelta:) public func update(delta: CGFloat) { helper.update(delta: delta) }
    @objc(renderWithRenderer:) public func render(renderer: TSWOffscreenRenderer) {
        guard let metal = renderer.renderer else { return }
        helper.render(renderer: metal)
    }
    @objc public func dispose() { helper.dispose() }
}
