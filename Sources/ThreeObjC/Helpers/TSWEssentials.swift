import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWMathUtils)
@MainActor
public final class TSWMathUtils: NSObject {
    @objc public static func generateUUID() -> String { MathUtils.generateUUID() }
    @objc public static func clamp(_ value: CGFloat, min: CGFloat, max: CGFloat) -> CGFloat {
        MathUtils.clamp(value, min, max)
    }
    @objc public static func euclideanModulo(_ n: CGFloat, m: CGFloat) -> CGFloat {
        MathUtils.euclideanModulo(n, m)
    }
    @objc public static func lerp(_ x: CGFloat, y: CGFloat, t: CGFloat) -> CGFloat {
        MathUtils.lerp(x, y, t)
    }
    @objc public static func degToRad(_ degrees: CGFloat) -> CGFloat {
        MathUtils.degToRad(degrees)
    }
    @objc public static func radToDeg(_ radians: CGFloat) -> CGFloat {
        MathUtils.radToDeg(radians)
    }
    @objc public static func smoothstep(_ x: CGFloat, min: CGFloat, max: CGFloat) -> CGFloat {
        MathUtils.smoothstep(x, min, max)
    }
    @objc public static func randFloat(low: CGFloat, high: CGFloat) -> CGFloat {
        MathUtils.randFloat(low, high)
    }
}

@objc(TSWRawShaderMaterial)
@MainActor
public final class TSWRawShaderMaterial: TSWMaterial {
    private var rawMaterial: RawShaderMaterial { material as! RawShaderMaterial }
    @objc public override init() {
        super.init(material: RawShaderMaterial())
    }
    @objc public init(vertexShader: String, fragmentShader: String) {
        super.init(material: RawShaderMaterial())
        rawMaterial.vertexShader = vertexShader
        rawMaterial.fragmentShader = fragmentShader
    }
    @objc public var vertexShader: String {
        get { rawMaterial.vertexShader }
        set { rawMaterial.vertexShader = newValue }
    }
    @objc public var fragmentShader: String {
        get { rawMaterial.fragmentShader }
        set { rawMaterial.fragmentShader = newValue }
    }
}

@objc(TSWUniform)
@MainActor
public final class TSWUniform: NSObject {
    var uniform: Uniform?
    public override init() { super.init() }
    init(uniform: Uniform) {
        self.uniform = uniform
        super.init()
    }
    @objc public var floatValue: CGFloat {
        get { (uniform?.value as? CGFloat) ?? 0 }
        set { uniform?.value = newValue }
    }
    @objc public var vector3Value: TSWVector3? {
        get { (uniform?.value as? Vector3).map(TSWVector3.init(value:)) }
        set {
            if let newValue { uniform?.value = newValue.value }
        }
    }
    @objc public var textureValue: TSWTexture? {
        get { (uniform?.value as? Texture).map(TSWTexture.init(texture:)) }
        set {
            if let newValue { uniform?.value = newValue.texture }
        }
    }
}
