import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWSculptor)
@MainActor
public final class TSWSculptor: NSObject {
    private let sculptor: Sculptor

    @objc(initWithMesh:camera:) public init(mesh: TSWMesh, camera: TSWObject3D) {
        let cameraObject = (camera.object as? Camera) ?? PerspectiveCamera()
        self.sculptor = Sculptor(mesh: mesh.mesh, camera: cameraObject)
        super.init()
    }

    @objc public var enabled: Bool {
        get { sculptor.enabled }
        set { sculptor.enabled = newValue }
    }
    @objc public var tool: String {
        get { sculptor.getTool() }
        set { sculptor.setTool(newValue) }
    }
    @objc public var size: CGFloat {
        get { sculptor.getSize() }
        set { sculptor.setSize(newValue) }
    }
    @objc public var strength: CGFloat {
        get { sculptor.getStrength() }
        set { sculptor.setStrength(newValue) }
    }
    @objc public var negative: Bool {
        get { sculptor.getNegative() }
        set { sculptor.setNegative(newValue) }
    }
    @objc public var detail: CGFloat {
        get { sculptor.getDetail() }
        set { sculptor.setDetail(newValue) }
    }
    @objc public var isSculpting: Bool { sculptor.isSculpting() }
    @objc public var hasHit: Bool { sculptor.hasHit() }
    @objc public var worldRadius: CGFloat { sculptor.getWorldRadius() }
    @objc(setViewportX:y:width:height:) public func setViewport(x: Double, y: Double, width: Double, height: Double) {
        sculptor.setViewportRect(CGRect(x: x, y: y, width: width, height: height))
    }
    @objc public func beginStroke() { sculptor.beginStroke() }
    @objc public func endStroke() { sculptor.endStroke() }
    @objc public func disconnect() { sculptor.disconnect() }
    @objc public func dispose() { sculptor.dispose() }
}
