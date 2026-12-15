import Foundation
import ThreeSwift

@objc(TSWCSMShader)
@MainActor
public final class TSWCSMShader: NSObject {
    @objc public static var lightsFragment: String { CSMShader.lightsFragment }
    @objc public static var shader: [String: String] { CSMShader.shader }
    @objc(lightMaterialWithDefines:) public static func lightMaterial(_ defines: [String: String]) -> TSWMaterial {
        TSWMaterial(material: CSMShader.lightMaterial(defines))
    }
}
