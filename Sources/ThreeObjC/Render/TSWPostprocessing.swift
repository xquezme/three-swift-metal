import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWPass)
@MainActor
public class TSWPass: NSObject {
    let pass: Pass
    init(pass: Pass) {
        self.pass = pass
        super.init()
    }
    @objc public var enabled: Bool {
        get { pass.enabled }
        set { pass.enabled = newValue }
    }
    @objc public var needsSwap: Bool {
        get { pass.needsSwap }
        set { pass.needsSwap = newValue }
    }
    @objc public var clear: Bool {
        get { pass.clear }
        set { pass.clear = newValue }
    }
    @objc public var renderToScreen: Bool {
        get { pass.renderToScreen }
        set { pass.renderToScreen = newValue }
    }
    @objc public func dispose() { pass.dispose() }
}

@objc(TSWRenderPass)
@MainActor
public final class TSWRenderPass: TSWPass {
    private var renderPass: RenderPass { pass as! RenderPass }
    @objc(initWithScene:camera:)
    public init(scene: TSWScene, camera: TSWObject3D) {
        let cameraObject = (camera.object as? Camera) ?? PerspectiveCamera()
        super.init(pass: RenderPass(scene: scene.scene, camera: cameraObject))
    }
    @objc public var clearDepth: Bool {
        get { renderPass.clearDepth }
        set { renderPass.clearDepth = newValue }
    }
}

@objc(TSWShaderPass)
@MainActor
public final class TSWShaderPass: TSWPass {
    private var shaderPass: ShaderPass { pass as! ShaderPass }
    @objc(initWithVertexShader:fragmentShader:)
    public init(vertexShader: String, fragmentShader: String) {
        let shader = ShaderPass.Shader(
            name: "shader",
            uniforms: ["tDiffuse": Uniform(Texture())],
            vertexShader: vertexShader,
            fragmentShader: fragmentShader,
            defines: [:],
        )
        super.init(pass: ShaderPass(shader: shader))
    }
    @objc public var textureID: String { shaderPass.textureID }
}

@objc(TSWClearPass)
@MainActor
public final class TSWClearPass: TSWPass {
    @objc(initWithColorHex:alpha:clearDepth:)
    public init(colorHex: UInt32, alpha: CGFloat, clearDepth: Bool) {
        super.init(pass: ClearPass(color: Color(Int(colorHex)), alpha: alpha, clearDepth: clearDepth))
    }
}

@objc(TSWOutputPass)
@MainActor
public final class TSWOutputPass: TSWPass {
    @objc public init() {
        super.init(pass: OutputPass())
    }
}

@objc(TSWBloomPass)
@MainActor
public final class TSWBloomPass: TSWPass {
    @objc(initWithStrength:kernelSize:sigma:)
    public init(strength: CGFloat, kernelSize: Int, sigma: CGFloat) {
        super.init(pass: BloomPass(strength: strength, kernelSize: kernelSize, sigma: sigma))
    }
}

@objc(TSWUnrealBloomPass)
@MainActor
public final class TSWUnrealBloomPass: TSWPass {
    @objc(initWithResolutionWidth:height:strength:radius:threshold:)
    public init(resolutionWidth: CGFloat, height: CGFloat, strength: CGFloat, radius: CGFloat, threshold: CGFloat) {
        super.init(
            pass: UnrealBloomPass(
                resolution: Vector2(resolutionWidth, height),
                strength: strength,
                radius: radius,
                threshold: threshold,
            )
        )
    }
}

@objc(TSWAfterimagePass)
@MainActor
public final class TSWAfterimagePass: TSWPass {
    @objc(initWithDamp:)
    public init(damp: CGFloat) {
        super.init(pass: AfterimagePass(damp: damp))
    }
}

@objc(TSWTexturePass)
@MainActor
public final class TSWTexturePass: TSWPass {
    @objc(initWithMap:opacity:premultiplyAlpha:)
    public init(map: TSWTexture, opacity: CGFloat, premultiplyAlpha: Bool) {
        super.init(pass: TexturePass(map: map.texture, opacity: opacity, premultiplyAlpha: premultiplyAlpha))
    }
}

@objc(TSWEffectComposer)
@MainActor
public final class TSWEffectComposer: NSObject {
    private let composer: EffectComposer?
    @objc public private(set) var errorDescription: String?
    @objc(initWithRenderer:)
    public init(renderer: TSWRenderer) {
        do {
            composer = try EffectComposer(renderer: renderer.renderer)
        } catch {
            composer = nil
            errorDescription = String(describing: error)
        }
        super.init()
    }
    @objc public var passCount: Int { composer?.passes.count ?? 0 }
    @objc(addPass:) public func addPass(_ pass: TSWPass) { composer?.addPass(pass.pass) }
    @objc(removePass:) public func removePass(_ pass: TSWPass) { composer?.removePass(pass.pass) }
    @objc(renderDeltaTime:) public func render(deltaTime: CGFloat) { composer?.render(deltaTime: deltaTime) }
    @objc public func render() { composer?.render() }
    @objc(sizeWidth:height:) public func setSize(width: Int, height: Int) {
        composer?.setSize(width: width, height: height)
    }
    @objc(setPixelRatio:) public func setPixelRatio(_ ratio: CGFloat) { composer?.setPixelRatio(ratio) }
    @objc public func dispose() { composer?.dispose() }
}

@objc(TSWSSAARenderPass)
@MainActor
public final class TSWSSAARenderPass: TSWPass {
    private var ssaaPass: SSAARenderPass { pass as! SSAARenderPass }

    @objc(initWithScene:camera:)
    public convenience init(scene: TSWScene, camera: TSWObject3D) {
        let cameraObject = (camera.object as? Camera) ?? PerspectiveCamera()
        self.init(pass: SSAARenderPass(scene: scene.scene, camera: cameraObject))
    }

    @objc public var sampleLevel: Int {
        get { ssaaPass.sampleLevel }
        set { ssaaPass.sampleLevel = newValue }
    }

    @objc public var unbiased: Bool {
        get { ssaaPass.unbiased }
        set { ssaaPass.unbiased = newValue }
    }

    @objc public var stencilBuffer: Bool {
        get { ssaaPass.stencilBuffer }
        set { ssaaPass.stencilBuffer = newValue }
    }

    @objc public var clearAlpha: CGFloat {
        get { ssaaPass.clearAlpha }
        set { ssaaPass.clearAlpha = newValue }
    }

    @objc public var clearColorHex: UInt32 {
        get { UInt32(ssaaPass.clearColor.getHex()) }
        set { ssaaPass.clearColor.setHex(Int(newValue)) }
    }
}

@objc(TSWTAARenderPass)
@MainActor
public final class TSWTAARenderPass: TSWPass {
    private var taaPass: TAARenderPass { pass as! TAARenderPass }

    @objc(initWithScene:camera:)
    public convenience init(scene: TSWScene, camera: TSWObject3D) {
        let cameraObject = (camera.object as? Camera) ?? PerspectiveCamera()
        self.init(pass: TAARenderPass(scene: scene.scene, camera: cameraObject))
    }

    @objc public var sampleLevel: Int {
        get { taaPass.sampleLevel }
        set { taaPass.sampleLevel = newValue }
    }

    @objc public var unbiased: Bool {
        get { taaPass.unbiased }
        set { taaPass.unbiased = newValue }
    }

    @objc public var stencilBuffer: Bool {
        get { taaPass.stencilBuffer }
        set { taaPass.stencilBuffer = newValue }
    }

    @objc public var clearAlpha: CGFloat {
        get { taaPass.clearAlpha }
        set { taaPass.clearAlpha = newValue }
    }

    @objc public var clearColorHex: UInt32 {
        get { UInt32(taaPass.clearColor.getHex()) }
        set { taaPass.clearColor.setHex(Int(newValue)) }
    }

    @objc public var accumulate: Bool {
        get { taaPass.accumulate }
        set { taaPass.accumulate = newValue }
    }

    @objc public var accumulateIndex: Int {
        get { taaPass.accumulateIndex }
        set { taaPass.accumulateIndex = newValue }
    }
}

@objc(TSWSSAOShader)
@MainActor
public final class TSWSSAOShader: NSObject {
    let value: SSAOShader
    public override init() {
        value = SSAOShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var defines: [String: String] { value.defines }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
}

@objc(TSWToonShader1)
@MainActor
public final class TSWToonShader1: NSObject {
    let value: ToonShader1
    public override init() {
        value = ToonShader1()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
}

@objc(TSWToonShader2)
@MainActor
public final class TSWToonShader2: NSObject {
    let value: ToonShader2
    public override init() {
        value = ToonShader2()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
}

@objc(TSWToonShaderHatching)
@MainActor
public final class TSWToonShaderHatching: NSObject {
    let value: ToonShaderHatching
    public override init() {
        value = ToonShaderHatching()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
}

@objc(TSWToonShaderDotted)
@MainActor
public final class TSWToonShaderDotted: NSObject {
    let value: ToonShaderDotted
    public override init() {
        value = ToonShaderDotted()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
}

@objc(TSWPoissonDenoiseShader)
@MainActor
public final class TSWPoissonDenoiseShader: NSObject {
    let value: PoissonDenoiseShader
    public override init() {
        value = PoissonDenoiseShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var defines: [String: String] { value.defines }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
}

@objc(TSWBokehDepthShader)
@MainActor
public final class TSWBokehDepthShader: NSObject {
    let value: BokehDepthShader
    public override init() {
        value = BokehDepthShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
}

@objc(TSWSSAODepthShader)
@MainActor
public final class TSWSSAODepthShader: NSObject {
    let value: SSAODepthShader
    public override init() {
        value = SSAODepthShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var defines: [String: String] { value.defines }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
}

@objc(TSWSSAOBlurShader)
@MainActor
public final class TSWSSAOBlurShader: NSObject {
    let value: SSAOBlurShader
    public override init() {
        value = SSAOBlurShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var defines: [String: String] { value.defines }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
}

@objc(TSWSAOShader)
@MainActor
public final class TSWSAOShader: NSObject {
    let value: SAOShader
    public override init() {
        value = SAOShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var defines: [String: String] { value.defines }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
}
