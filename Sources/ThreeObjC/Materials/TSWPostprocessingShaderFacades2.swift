import Foundation
import ThreeSwift

@objc(TSWFilmShader)
@MainActor
public final class TSWFilmShader: NSObject {
    var value: FilmShader
    public override init() {
        value = FilmShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWFocusShader)
@MainActor
public final class TSWFocusShader: NSObject {
    var value: FocusShader
    public override init() {
        value = FocusShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWFreiChenShader)
@MainActor
public final class TSWFreiChenShader: NSObject {
    var value: FreiChenShader
    public override init() {
        value = FreiChenShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWGammaCorrectionShader)
@MainActor
public final class TSWGammaCorrectionShader: NSObject {
    var value: GammaCorrectionShader
    public override init() {
        value = GammaCorrectionShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWHalftoneShader)
@MainActor
public final class TSWHalftoneShader: NSObject {
    var value: HalftoneShader
    public override init() {
        value = HalftoneShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWHorizontalBlurShader)
@MainActor
public final class TSWHorizontalBlurShader: NSObject {
    var value: HorizontalBlurShader
    public override init() {
        value = HorizontalBlurShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWHorizontalTiltShiftShader)
@MainActor
public final class TSWHorizontalTiltShiftShader: NSObject {
    var value: HorizontalTiltShiftShader
    public override init() {
        value = HorizontalTiltShiftShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWHueSaturationShader)
@MainActor
public final class TSWHueSaturationShader: NSObject {
    var value: HueSaturationShader
    public override init() {
        value = HueSaturationShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWKaleidoShader)
@MainActor
public final class TSWKaleidoShader: NSObject {
    var value: KaleidoShader
    public override init() {
        value = KaleidoShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWLuminosityHighPassShader)
@MainActor
public final class TSWLuminosityHighPassShader: NSObject {
    var value: LuminosityHighPassShader
    public override init() {
        value = LuminosityHighPassShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWLuminosityShader)
@MainActor
public final class TSWLuminosityShader: NSObject {
    var value: LuminosityShader
    public override init() {
        value = LuminosityShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWMirrorShader)
@MainActor
public final class TSWMirrorShader: NSObject {
    var value: MirrorShader
    public override init() {
        value = MirrorShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWNormalMapShader)
@MainActor
public final class TSWNormalMapShader: NSObject {
    var value: NormalMapShader
    public override init() {
        value = NormalMapShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWOutputShader)
@MainActor
public final class TSWOutputShader: NSObject {
    var value: OutputShader
    public override init() {
        value = OutputShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWRGBShiftShader)
@MainActor
public final class TSWRGBShiftShader: NSObject {
    var value: RGBShiftShader
    public override init() {
        value = RGBShiftShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWSepiaShader)
@MainActor
public final class TSWSepiaShader: NSObject {
    var value: SepiaShader
    public override init() {
        value = SepiaShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWSobelOperatorShader)
@MainActor
public final class TSWSobelOperatorShader: NSObject {
    var value: SobelOperatorShader
    public override init() {
        value = SobelOperatorShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWTechnicolorShader)
@MainActor
public final class TSWTechnicolorShader: NSObject {
    var value: TechnicolorShader
    public override init() {
        value = TechnicolorShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}
