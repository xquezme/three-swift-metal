import Foundation
import ThreeSwift

@objc(TSWSubsurfaceScatteringShader)
@MainActor
public final class TSWSubsurfaceScatteringShader: NSObject {
    var value: SubsurfaceScatteringShader
    public override init() {
        value = SubsurfaceScatteringShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}
