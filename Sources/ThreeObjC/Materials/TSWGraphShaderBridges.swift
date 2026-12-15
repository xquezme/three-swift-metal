import Foundation
import ThreeSwift

@objc(TSWSSRShader)
@MainActor
public final class TSWSSRShader: NSObject {
    let value = SSRShader()
    public override init() { super.init() }
    @objc public var name: String { value.name }
    @objc public var defines: [String: String] { value.defines }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
}

@objc(TSWSSRDepthShader)
@MainActor
public final class TSWSSRDepthShader: NSObject {
    let value = SSRDepthShader()
    public override init() { super.init() }
    @objc public var name: String { value.name }
    @objc public var defines: [String: String] { value.defines }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
}

@objc(TSWSSRBlurShader)
@MainActor
public final class TSWSSRBlurShader: NSObject {
    let value = SSRBlurShader()
    public override init() { super.init() }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
}

@objc(TSWGTAOShader)
@MainActor
public final class TSWGTAOShader: NSObject {
    let value = GTAOShader()
    public override init() { super.init() }
    @objc public var name: String { value.name }
    @objc public var defines: [String: String] { value.defines }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
}

@objc(TSWGTAODepthShader)
@MainActor
public final class TSWGTAODepthShader: NSObject {
    let value = GTAODepthShader()
    public override init() { super.init() }
    @objc public var name: String { value.name }
    @objc public var defines: [String: String] { value.defines }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
}

@objc(TSWGTAOBlendShader)
@MainActor
public final class TSWGTAOBlendShader: NSObject {
    let value = GTAOBlendShader()
    public override init() { super.init() }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
}
