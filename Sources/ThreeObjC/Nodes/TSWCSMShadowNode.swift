import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWCSMShadowNodeOptions)
@MainActor
public final class TSWCSMShadowNodeOptions: NSObject {
    var value = CSMShadowNode.Options()
    public override init() { super.init() }
    @objc public var cascades: Int {
        get { value.cascades }
        set { value.cascades = newValue }
    }
    @objc public var maxFar: CGFloat {
        get { value.maxFar }
        set { value.maxFar = newValue }
    }
    @objc public var mode: String {
        get { value.mode }
        set { value.mode = newValue }
    }
    @objc public var lightMargin: CGFloat {
        get { value.lightMargin }
        set { value.lightMargin = newValue }
    }
}

@objc(TSWCSMShadowNode)
@MainActor
public final class TSWCSMShadowNode: NSObject {
    private let node: CSMShadowNode
    @objc(initWithLight:options:) public init(light: TSWDirectionalLight, options: TSWCSMShadowNodeOptions) {
        node = CSMShadowNode(light: light.object as! DirectionalLight, data: options.value)
        super.init()
    }
    @objc public var cascades: Int { node.cascades }
    @objc public var maxFar: CGFloat { node.maxFar }
    @objc public var mode: String { node.mode }
    @objc public var fade: Bool {
        get { node.fade }
        set { node.fade = newValue }
    }
    @objc public var breaks: [CGFloat] { node.breaks }
    @objc public var lightCount: Int { node.lights.count }
    @objc public var frustumCount: Int { node.frustums.count }
    @objc(setupCamera:) public func setup(camera: TSWPerspectiveCamera) { node.setup(camera: camera.camera) }
    @objc public func updateFrustums() { node.updateFrustums() }
    @objc public func dispose() { node.dispose() }
}
