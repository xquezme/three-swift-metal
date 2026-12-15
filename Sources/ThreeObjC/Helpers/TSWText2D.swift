import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWText2D)
@MainActor
public final class TSWText2D: NSObject {
    @objc(createTextWithMessage:height:) public static func createText(_ message: String, height: CGFloat) -> TSWMesh {
        TSWMesh(mesh: ThreeHelpers.createText(message, height: height))
    }
}
