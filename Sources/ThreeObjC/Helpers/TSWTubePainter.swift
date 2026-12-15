import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWTubePainter)
@MainActor
public final class TSWTubePainter: NSObject {
    private let painter = TubePainter()

    @objc public override init() {
        super.init()
    }

    @objc public var mesh: TSWMesh {
        TSWMesh(mesh: painter.mesh)
    }

    @objc(moveTo:) public func moveTo(_ position: TSWVector3) {
        painter.moveTo(position.value)
    }

    @objc(lineTo:) public func lineTo(_ position: TSWVector3) {
        painter.lineTo(position.value)
    }

    @objc(setSize:) public func setSize(_ size: CGFloat) {
        painter.setSize(size)
    }

    @objc(setColor:) public func setColor(_ color: TSWColor) {
        painter.setColor(color.value)
    }

    @objc public func update() {
        painter.update()
    }
}
