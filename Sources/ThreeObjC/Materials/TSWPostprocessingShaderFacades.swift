import Foundation
import ThreeSwift

@objc(TSWACESFilmicToneMappingShader)
@MainActor
public final class TSWACESFilmicToneMappingShader: NSObject {
    var value: ACESFilmicToneMappingShader
    public override init() {
        value = ACESFilmicToneMappingShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWAfterimageShader)
@MainActor
public final class TSWAfterimageShader: NSObject {
    var value: AfterimageShader
    public override init() {
        value = AfterimageShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWBasicShader)
@MainActor
public final class TSWBasicShader: NSObject {
    var value: BasicShader
    public override init() {
        value = BasicShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWBleachBypassShader)
@MainActor
public final class TSWBleachBypassShader: NSObject {
    var value: BleachBypassShader
    public override init() {
        value = BleachBypassShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWBlendShader)
@MainActor
public final class TSWBlendShader: NSObject {
    var value: BlendShader
    public override init() {
        value = BlendShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWBokehShader)
@MainActor
public final class TSWBokehShader: NSObject {
    var value: BokehShader
    public override init() {
        value = BokehShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWBrightnessContrastShader)
@MainActor
public final class TSWBrightnessContrastShader: NSObject {
    var value: BrightnessContrastShader
    public override init() {
        value = BrightnessContrastShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWColorCorrectionShader)
@MainActor
public final class TSWColorCorrectionShader: NSObject {
    var value: ColorCorrectionShader
    public override init() {
        value = ColorCorrectionShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWColorifyShader)
@MainActor
public final class TSWColorifyShader: NSObject {
    var value: ColorifyShader
    public override init() {
        value = ColorifyShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWConvolutionShader)
@MainActor
public final class TSWConvolutionShader: NSObject {
    var value: ConvolutionShader
    public override init() {
        value = ConvolutionShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWCopyShader)
@MainActor
public final class TSWCopyShader: NSObject {
    var value: CopyShader
    public override init() {
        value = CopyShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWDOFMipMapShader)
@MainActor
public final class TSWDOFMipMapShader: NSObject {
    var value: DOFMipMapShader
    public override init() {
        value = DOFMipMapShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWDigitalGlitch)
@MainActor
public final class TSWDigitalGlitch: NSObject {
    var value: DigitalGlitch
    public override init() {
        value = DigitalGlitch()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWDotScreenShader)
@MainActor
public final class TSWDotScreenShader: NSObject {
    var value: DotScreenShader
    public override init() {
        value = DotScreenShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWExposureShader)
@MainActor
public final class TSWExposureShader: NSObject {
    var value: ExposureShader
    public override init() {
        value = ExposureShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWFXAAShader)
@MainActor
public final class TSWFXAAShader: NSObject {
    var value: FXAAShader
    public override init() {
        value = FXAAShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}
