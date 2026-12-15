import Foundation
import ThreeSwift

@objc(TSWBlendEquation)
@MainActor
public final class TSWBlendEquation: NSObject {
    let value: BlendEquation
    let valid: Bool

    @objc(initWithRawValue:)
    public init(rawValue: Int) {
        if let resolved = BlendEquation(rawValue: rawValue) {
            value = resolved
            valid = true
        } else {
            value = .add
            valid = false
        }
        super.init()
    }

    init(value: BlendEquation) {
        self.value = value
        valid = true
        super.init()
    }

    @objc public var rawValue: Int { value.rawValue }
    @objc public var isValid: Bool { valid }

    @objc(equals:)
    public func equals(_ other: TSWBlendEquation) -> Bool {
        value == other.value
    }

    @objc public static var add: TSWBlendEquation { TSWBlendEquation(value: .add) }
    @objc public static var subtract: TSWBlendEquation { TSWBlendEquation(value: .subtract) }
    @objc public static var reverseSubtract: TSWBlendEquation { TSWBlendEquation(value: .reverseSubtract) }
    @objc(minCase) public static var min: TSWBlendEquation { TSWBlendEquation(value: .min) }
    @objc(maxCase) public static var max: TSWBlendEquation { TSWBlendEquation(value: .max) }
    @objc public static var addEquation: TSWBlendEquation { TSWBlendEquation(value: AddEquation) }
    @objc public static var subtractEquation: TSWBlendEquation { TSWBlendEquation(value: SubtractEquation) }
    @objc public static var reverseSubtractEquation: TSWBlendEquation {
        TSWBlendEquation(value: ReverseSubtractEquation)
    }
    @objc public static var minEquation: TSWBlendEquation { TSWBlendEquation(value: MinEquation) }
    @objc public static var maxEquation: TSWBlendEquation { TSWBlendEquation(value: MaxEquation) }
}

@objc(TSWBlendFactor)
@MainActor
public final class TSWBlendFactor: NSObject {
    let value: BlendFactor
    let valid: Bool

    @objc(initWithRawValue:)
    public init(rawValue: Int) {
        if let resolved = BlendFactor(rawValue: rawValue) {
            value = resolved
            valid = true
        } else {
            value = .zero
            valid = false
        }
        super.init()
    }

    init(value: BlendFactor) {
        self.value = value
        valid = true
        super.init()
    }

    @objc public var rawValue: Int { value.rawValue }
    @objc public var isValid: Bool { valid }

    @objc(equals:)
    public func equals(_ other: TSWBlendFactor) -> Bool {
        value == other.value
    }

    @objc public static var zero: TSWBlendFactor { TSWBlendFactor(value: .zero) }
    @objc public static var one: TSWBlendFactor { TSWBlendFactor(value: .one) }
    @objc public static var srcColor: TSWBlendFactor { TSWBlendFactor(value: .srcColor) }
    @objc public static var oneMinusSrcColor: TSWBlendFactor { TSWBlendFactor(value: .oneMinusSrcColor) }
    @objc public static var srcAlpha: TSWBlendFactor { TSWBlendFactor(value: .srcAlpha) }
    @objc public static var oneMinusSrcAlpha: TSWBlendFactor { TSWBlendFactor(value: .oneMinusSrcAlpha) }
    @objc public static var dstAlpha: TSWBlendFactor { TSWBlendFactor(value: .dstAlpha) }
    @objc public static var oneMinusDstAlpha: TSWBlendFactor { TSWBlendFactor(value: .oneMinusDstAlpha) }
    @objc public static var dstColor: TSWBlendFactor { TSWBlendFactor(value: .dstColor) }
    @objc public static var oneMinusDstColor: TSWBlendFactor { TSWBlendFactor(value: .oneMinusDstColor) }
    @objc public static var srcAlphaSaturate: TSWBlendFactor { TSWBlendFactor(value: .srcAlphaSaturate) }
    @objc public static var constantColor: TSWBlendFactor { TSWBlendFactor(value: .constantColor) }
    @objc public static var oneMinusConstantColor: TSWBlendFactor { TSWBlendFactor(value: .oneMinusConstantColor) }
    @objc public static var constantAlpha: TSWBlendFactor { TSWBlendFactor(value: .constantAlpha) }
    @objc public static var oneMinusConstantAlpha: TSWBlendFactor { TSWBlendFactor(value: .oneMinusConstantAlpha) }

    @objc public static var zeroFactor: TSWBlendFactor { TSWBlendFactor(value: ZeroFactor) }
    @objc public static var oneFactor: TSWBlendFactor { TSWBlendFactor(value: OneFactor) }
    @objc public static var srcColorFactor: TSWBlendFactor { TSWBlendFactor(value: SrcColorFactor) }
    @objc public static var oneMinusSrcColorFactor: TSWBlendFactor { TSWBlendFactor(value: OneMinusSrcColorFactor) }
    @objc public static var srcAlphaFactor: TSWBlendFactor { TSWBlendFactor(value: SrcAlphaFactor) }
    @objc public static var oneMinusSrcAlphaFactor: TSWBlendFactor { TSWBlendFactor(value: OneMinusSrcAlphaFactor) }
    @objc public static var dstAlphaFactor: TSWBlendFactor { TSWBlendFactor(value: DstAlphaFactor) }
    @objc public static var oneMinusDstAlphaFactor: TSWBlendFactor { TSWBlendFactor(value: OneMinusDstAlphaFactor) }
    @objc public static var dstColorFactor: TSWBlendFactor { TSWBlendFactor(value: DstColorFactor) }
    @objc public static var oneMinusDstColorFactor: TSWBlendFactor { TSWBlendFactor(value: OneMinusDstColorFactor) }
    @objc public static var srcAlphaSaturateFactor: TSWBlendFactor { TSWBlendFactor(value: SrcAlphaSaturateFactor) }
    @objc public static var constantColorFactor: TSWBlendFactor { TSWBlendFactor(value: ConstantColorFactor) }
    @objc public static var oneMinusConstantColorFactor: TSWBlendFactor {
        TSWBlendFactor(value: OneMinusConstantColorFactor)
    }
    @objc public static var constantAlphaFactor: TSWBlendFactor { TSWBlendFactor(value: ConstantAlphaFactor) }
    @objc public static var oneMinusConstantAlphaFactor: TSWBlendFactor {
        TSWBlendFactor(value: OneMinusConstantAlphaFactor)
    }
}

@objc(TSWBlending)
@MainActor
public final class TSWBlending: NSObject {
    let value: Blending
    let valid: Bool

    @objc(initWithRawValue:)
    public init(rawValue: Int) {
        if let resolved = Blending(rawValue: rawValue) {
            value = resolved
            valid = true
        } else {
            value = .noBlending
            valid = false
        }
        super.init()
    }

    init(value: Blending) {
        self.value = value
        valid = true
        super.init()
    }

    @objc public var rawValue: Int { value.rawValue }
    @objc public var isValid: Bool { valid }

    @objc(equals:)
    public func equals(_ other: TSWBlending) -> Bool {
        value == other.value
    }

    @objc public static var noBlending: TSWBlending { TSWBlending(value: .noBlending) }
    @objc public static var normalBlending: TSWBlending { TSWBlending(value: .normalBlending) }
    @objc public static var additiveBlending: TSWBlending { TSWBlending(value: .additiveBlending) }
    @objc public static var subtractiveBlending: TSWBlending { TSWBlending(value: .subtractiveBlending) }
    @objc public static var multiplyBlending: TSWBlending { TSWBlending(value: .multiplyBlending) }
    @objc public static var customBlending: TSWBlending { TSWBlending(value: .customBlending) }
    @objc public static var materialBlending: TSWBlending { TSWBlending(value: .materialBlending) }
    @objc public static var none: TSWBlending { TSWBlending(value: .none) }
    @objc public static var normal: TSWBlending { TSWBlending(value: .normal) }
    @objc public static var additive: TSWBlending { TSWBlending(value: .additive) }
    @objc public static var subtractive: TSWBlending { TSWBlending(value: .subtractive) }
    @objc public static var multiply: TSWBlending { TSWBlending(value: .multiply) }
    @objc public static var custom: TSWBlending { TSWBlending(value: .custom) }
    @objc public static var material: TSWBlending { TSWBlending(value: .material) }
}

@objc(TSWCombineOperation)
@MainActor
public final class TSWCombineOperation: NSObject {
    let value: CombineOperation
    let valid: Bool

    @objc(initWithRawValue:)
    public init(rawValue: Int) {
        if let resolved = CombineOperation(rawValue: rawValue) {
            value = resolved
            valid = true
        } else {
            value = .multiply
            valid = false
        }
        super.init()
    }

    init(value: CombineOperation) {
        self.value = value
        valid = true
        super.init()
    }

    @objc public var rawValue: Int { value.rawValue }
    @objc public var isValid: Bool { valid }

    @objc(equals:)
    public func equals(_ other: TSWCombineOperation) -> Bool {
        value == other.value
    }

    @objc public static var multiply: TSWCombineOperation { TSWCombineOperation(value: .multiply) }
    @objc public static var mix: TSWCombineOperation { TSWCombineOperation(value: .mix) }
    @objc public static var add: TSWCombineOperation { TSWCombineOperation(value: .add) }
    @objc public static var multiplyOperation: TSWCombineOperation { TSWCombineOperation(value: MultiplyOperation) }
    @objc public static var mixOperation: TSWCombineOperation { TSWCombineOperation(value: MixOperation) }
    @objc public static var addOperation: TSWCombineOperation { TSWCombineOperation(value: AddOperation) }
}

@objc(TSWCullFace)
@MainActor
public final class TSWCullFace: NSObject {
    let value: CullFace
    let valid: Bool

    @objc(initWithRawValue:)
    public init(rawValue: Int) {
        if let resolved = CullFace(rawValue: rawValue) {
            value = resolved
            valid = true
        } else {
            value = .none
            valid = false
        }
        super.init()
    }

    init(value: CullFace) {
        self.value = value
        valid = true
        super.init()
    }

    @objc public var rawValue: Int { value.rawValue }
    @objc public var isValid: Bool { valid }

    @objc(equals:)
    public func equals(_ other: TSWCullFace) -> Bool {
        value == other.value
    }

    @objc public static var none: TSWCullFace { TSWCullFace(value: .none) }
    @objc public static var back: TSWCullFace { TSWCullFace(value: .back) }
    @objc public static var front: TSWCullFace { TSWCullFace(value: .front) }
    @objc public static var frontBack: TSWCullFace { TSWCullFace(value: .frontBack) }
    @objc public static var cullFaceNone: Int { CullFaceNone }
    @objc public static var cullFaceBack: Int { CullFaceBack }
    @objc public static var cullFaceFront: Int { CullFaceFront }
    @objc public static var cullFaceFrontBack: Int { CullFaceFrontBack }
}

@objc(TSWDepthFunc)
@MainActor
public final class TSWDepthFunc: NSObject {
    let value: DepthFunc
    let valid: Bool

    @objc(initWithRawValue:)
    public init(rawValue: Int) {
        if let resolved = DepthFunc(rawValue: rawValue) {
            value = resolved
            valid = true
        } else {
            value = .never
            valid = false
        }
        super.init()
    }

    init(value: DepthFunc) {
        self.value = value
        valid = true
        super.init()
    }

    @objc public var rawValue: Int { value.rawValue }
    @objc public var isValid: Bool { valid }

    @objc(equals:)
    public func equals(_ other: TSWDepthFunc) -> Bool {
        value == other.value
    }

    @objc public static var never: TSWDepthFunc { TSWDepthFunc(value: .never) }
    @objc public static var always: TSWDepthFunc { TSWDepthFunc(value: .always) }
    @objc public static var less: TSWDepthFunc { TSWDepthFunc(value: .less) }
    @objc public static var lessEqual: TSWDepthFunc { TSWDepthFunc(value: .lessEqual) }
    @objc public static var equal: TSWDepthFunc { TSWDepthFunc(value: .equal) }
    @objc public static var greaterEqual: TSWDepthFunc { TSWDepthFunc(value: .greaterEqual) }
    @objc public static var greater: TSWDepthFunc { TSWDepthFunc(value: .greater) }
    @objc public static var notEqual: TSWDepthFunc { TSWDepthFunc(value: .notEqual) }
    @objc public static var neverDepth: TSWDepthFunc { TSWDepthFunc(value: NeverDepth) }
    @objc public static var alwaysDepth: TSWDepthFunc { TSWDepthFunc(value: AlwaysDepth) }
    @objc public static var lessDepth: TSWDepthFunc { TSWDepthFunc(value: LessDepth) }
    @objc public static var lessEqualDepth: TSWDepthFunc { TSWDepthFunc(value: LessEqualDepth) }
    @objc public static var equalDepth: TSWDepthFunc { TSWDepthFunc(value: EqualDepth) }
    @objc public static var greaterEqualDepth: TSWDepthFunc { TSWDepthFunc(value: GreaterEqualDepth) }
    @objc public static var greaterDepth: TSWDepthFunc { TSWDepthFunc(value: GreaterDepth) }
    @objc public static var notEqualDepth: TSWDepthFunc { TSWDepthFunc(value: NotEqualDepth) }
}

@objc(TSWDepthPacking)
@MainActor
public final class TSWDepthPacking: NSObject {
    let value: DepthPacking
    let valid: Bool

    @objc(initWithRawValue:)
    public init(rawValue: Int) {
        if let resolved = DepthPacking(rawValue: rawValue) {
            value = resolved
            valid = true
        } else {
            value = .basic
            valid = false
        }
        super.init()
    }

    init(value: DepthPacking) {
        self.value = value
        valid = true
        super.init()
    }

    @objc public var rawValue: Int { value.rawValue }
    @objc public var isValid: Bool { valid }

    @objc(equals:)
    public func equals(_ other: TSWDepthPacking) -> Bool {
        value == other.value
    }

    @objc public static var basic: TSWDepthPacking { TSWDepthPacking(value: .basic) }
    @objc public static var rgba: TSWDepthPacking { TSWDepthPacking(value: .rgba) }
    @objc public static var rgb: TSWDepthPacking { TSWDepthPacking(value: .rgb) }
    @objc public static var rg: TSWDepthPacking { TSWDepthPacking(value: .rg) }
    @objc public static var basicDepthPacking: TSWDepthPacking { TSWDepthPacking(value: BasicDepthPacking) }
    @objc public static var rgbaDepthPacking: TSWDepthPacking { TSWDepthPacking(value: RGBADepthPacking) }
    @objc public static var rgbDepthPacking: TSWDepthPacking { TSWDepthPacking(value: RGBDepthPacking) }
    @objc public static var rgDepthPacking: TSWDepthPacking { TSWDepthPacking(value: RGDepthPacking) }
}

@objc(TSWGLSLVersion)
@MainActor
public final class TSWGLSLVersion: NSObject {
    let value: GLSLVersion
    let valid: Bool

    @objc(initWithRawValue:)
    public init(rawValue: String) {
        if let resolved = GLSLVersion(rawValue: rawValue) {
            value = resolved
            valid = true
        } else {
            value = .glsl1
            valid = false
        }
        super.init()
    }

    init(value: GLSLVersion) {
        self.value = value
        valid = true
        super.init()
    }

    @objc public var rawValue: String { value.rawValue }
    @objc public var isValid: Bool { valid }

    @objc(equals:)
    public func equals(_ other: TSWGLSLVersion) -> Bool {
        value == other.value
    }

    @objc public static var glsl1: TSWGLSLVersion { TSWGLSLVersion(value: .glsl1) }
    @objc public static var glsl3: TSWGLSLVersion { TSWGLSLVersion(value: .glsl3) }
    @objc public static var glsl1Constant: TSWGLSLVersion { TSWGLSLVersion(value: GLSL1) }
    @objc public static var glsl3Constant: TSWGLSLVersion { TSWGLSLVersion(value: GLSL3) }
}

@objc(TSWNormalMapType)
@MainActor
public final class TSWNormalMapType: NSObject {
    let value: NormalMapType
    let valid: Bool

    @objc(initWithRawValue:)
    public init(rawValue: Int) {
        if let resolved = NormalMapType(rawValue: rawValue) {
            value = resolved
            valid = true
        } else {
            value = .tangentSpace
            valid = false
        }
        super.init()
    }

    init(value: NormalMapType) {
        self.value = value
        valid = true
        super.init()
    }

    @objc public var rawValue: Int { value.rawValue }
    @objc public var isValid: Bool { valid }

    @objc(equals:)
    public func equals(_ other: TSWNormalMapType) -> Bool {
        value == other.value
    }

    @objc public static var tangentSpace: TSWNormalMapType { TSWNormalMapType(value: .tangentSpace) }
    @objc public static var objectSpace: TSWNormalMapType { TSWNormalMapType(value: .objectSpace) }
    @objc public static var tangentSpaceNormalMap: TSWNormalMapType { TSWNormalMapType(value: TangentSpaceNormalMap) }
    @objc public static var objectSpaceNormalMap: TSWNormalMapType { TSWNormalMapType(value: ObjectSpaceNormalMap) }
}

@objc(TSWPrecision)
@MainActor
public final class TSWPrecision: NSObject {
    let value: Precision
    let valid: Bool

    @objc(initWithRawValue:)
    public init(rawValue: String) {
        if let resolved = Precision(rawValue: rawValue) {
            value = resolved
            valid = true
        } else {
            value = .highp
            valid = false
        }
        super.init()
    }

    init(value: Precision) {
        self.value = value
        valid = true
        super.init()
    }

    @objc public var rawValue: String { value.rawValue }
    @objc public var isValid: Bool { valid }

    @objc(equals:)
    public func equals(_ other: TSWPrecision) -> Bool {
        value == other.value
    }

    @objc public static var highp: TSWPrecision { TSWPrecision(value: .highp) }
    @objc public static var mediump: TSWPrecision { TSWPrecision(value: .mediump) }
    @objc public static var lowp: TSWPrecision { TSWPrecision(value: .lowp) }
}

@objc(TSWSide)
@MainActor
public final class TSWSide: NSObject {
    let value: Side
    let valid: Bool

    @objc(initWithRawValue:)
    public init(rawValue: Int) {
        if let resolved = Side(rawValue: rawValue) {
            value = resolved
            valid = true
        } else {
            value = .front
            valid = false
        }
        super.init()
    }

    init(value: Side) {
        self.value = value
        valid = true
        super.init()
    }

    @objc public var rawValue: Int { value.rawValue }
    @objc public var isValid: Bool { valid }

    @objc(equals:)
    public func equals(_ other: TSWSide) -> Bool {
        value == other.value
    }

    @objc public static var front: TSWSide { TSWSide(value: .front) }
    @objc public static var back: TSWSide { TSWSide(value: .back) }
    @objc public static var double: TSWSide { TSWSide(value: .double) }
    @objc public static var frontSide: TSWSide { TSWSide(value: FrontSide) }
    @objc public static var backSide: TSWSide { TSWSide(value: BackSide) }
    @objc public static var doubleSide: TSWSide { TSWSide(value: DoubleSide) }
}

@objc(TSWStencilFunc)
@MainActor
public final class TSWStencilFunc: NSObject {
    let value: StencilFunc
    let valid: Bool

    @objc(initWithRawValue:)
    public init(rawValue: Int) {
        if let resolved = StencilFunc(rawValue: rawValue) {
            value = resolved
            valid = true
        } else {
            value = .never
            valid = false
        }
        super.init()
    }

    init(value: StencilFunc) {
        self.value = value
        valid = true
        super.init()
    }

    @objc public var rawValue: Int { value.rawValue }
    @objc public var isValid: Bool { valid }

    @objc(equals:)
    public func equals(_ other: TSWStencilFunc) -> Bool {
        value == other.value
    }

    @objc public static var never: TSWStencilFunc { TSWStencilFunc(value: .never) }
    @objc public static var less: TSWStencilFunc { TSWStencilFunc(value: .less) }
    @objc public static var equal: TSWStencilFunc { TSWStencilFunc(value: .equal) }
    @objc public static var lessEqual: TSWStencilFunc { TSWStencilFunc(value: .lessEqual) }
    @objc public static var greater: TSWStencilFunc { TSWStencilFunc(value: .greater) }
    @objc public static var notEqual: TSWStencilFunc { TSWStencilFunc(value: .notEqual) }
    @objc public static var greaterEqual: TSWStencilFunc { TSWStencilFunc(value: .greaterEqual) }
    @objc public static var always: TSWStencilFunc { TSWStencilFunc(value: .always) }
    @objc public static var neverStencilFunc: TSWStencilFunc { TSWStencilFunc(value: NeverStencilFunc) }
    @objc public static var lessStencilFunc: TSWStencilFunc { TSWStencilFunc(value: LessStencilFunc) }
    @objc public static var equalStencilFunc: TSWStencilFunc { TSWStencilFunc(value: EqualStencilFunc) }
    @objc public static var lessEqualStencilFunc: TSWStencilFunc { TSWStencilFunc(value: LessEqualStencilFunc) }
    @objc public static var greaterStencilFunc: TSWStencilFunc { TSWStencilFunc(value: GreaterStencilFunc) }
    @objc public static var notEqualStencilFunc: TSWStencilFunc { TSWStencilFunc(value: NotEqualStencilFunc) }
    @objc public static var greaterEqualStencilFunc: TSWStencilFunc { TSWStencilFunc(value: GreaterEqualStencilFunc) }
    @objc public static var alwaysStencilFunc: TSWStencilFunc { TSWStencilFunc(value: AlwaysStencilFunc) }
}

@objc(TSWStencilOp)
@MainActor
public final class TSWStencilOp: NSObject {
    let value: StencilOp
    let valid: Bool

    @objc(initWithRawValue:)
    public init(rawValue: Int) {
        if let resolved = StencilOp(rawValue: rawValue) {
            value = resolved
            valid = true
        } else {
            value = .zero
            valid = false
        }
        super.init()
    }

    init(value: StencilOp) {
        self.value = value
        valid = true
        super.init()
    }

    @objc public var rawValue: Int { value.rawValue }
    @objc public var isValid: Bool { valid }

    @objc(equals:)
    public func equals(_ other: TSWStencilOp) -> Bool {
        value == other.value
    }

    @objc public static var zero: TSWStencilOp { TSWStencilOp(value: .zero) }
    @objc public static var keep: TSWStencilOp { TSWStencilOp(value: .keep) }
    @objc public static var replace: TSWStencilOp { TSWStencilOp(value: .replace) }
    @objc public static var increment: TSWStencilOp { TSWStencilOp(value: .increment) }
    @objc public static var decrement: TSWStencilOp { TSWStencilOp(value: .decrement) }
    @objc public static var incrementWrap: TSWStencilOp { TSWStencilOp(value: .incrementWrap) }
    @objc public static var decrementWrap: TSWStencilOp { TSWStencilOp(value: .decrementWrap) }
    @objc public static var invert: TSWStencilOp { TSWStencilOp(value: .invert) }
    @objc public static var zeroStencilOp: TSWStencilOp { TSWStencilOp(value: ZeroStencilOp) }
    @objc public static var keepStencilOp: TSWStencilOp { TSWStencilOp(value: KeepStencilOp) }
    @objc public static var replaceStencilOp: TSWStencilOp { TSWStencilOp(value: ReplaceStencilOp) }
    @objc public static var incrementStencilOp: TSWStencilOp { TSWStencilOp(value: IncrementStencilOp) }
    @objc public static var decrementStencilOp: TSWStencilOp { TSWStencilOp(value: DecrementStencilOp) }
    @objc public static var incrementWrapStencilOp: TSWStencilOp { TSWStencilOp(value: IncrementWrapStencilOp) }
    @objc public static var decrementWrapStencilOp: TSWStencilOp { TSWStencilOp(value: DecrementWrapStencilOp) }
    @objc public static var invertStencilOp: TSWStencilOp { TSWStencilOp(value: InvertStencilOp) }
}

@objc(TSWShaderSource)
@MainActor
public final class TSWShaderSource: NSObject {
    var source: ShaderSource

    public override init() {
        source = ShaderSource()
        super.init()
    }

    init(source: ShaderSource) {
        self.source = source
        super.init()
    }

    @objc(initWithVertexShader:fragmentShader:defines:)
    public init(vertexShader: String, fragmentShader: String, defines: [String: String]) {
        source = ShaderSource(vertexShader: vertexShader, fragmentShader: fragmentShader, defines: defines)
        super.init()
    }

    @objc public var vertexShader: String {
        get { source.vertexShader }
        set { source.vertexShader = newValue }
    }

    @objc public var fragmentShader: String {
        get { source.fragmentShader }
        set { source.fragmentShader = newValue }
    }

    @objc public var defines: [String: String] {
        get { source.defines }
        set { source.defines = newValue }
    }

    @objc(copy:) @discardableResult
    public func copy(_ other: TSWShaderSource) -> TSWShaderSource {
        source = other.source
        return self
    }

    @objc public func clone() -> TSWShaderSource {
        TSWShaderSource(source: source)
    }

    @objc(equals:)
    public func equals(_ other: TSWShaderSource) -> Bool {
        source == other.source
    }
}

@objc(TSWMaterialColorConvertible)
@MainActor
public final class TSWMaterialColorConvertible: NSObject {
    let value: any MaterialColorConvertible

    public override init() {
        value = Color(0xffffff)
        super.init()
    }

    init(value: any MaterialColorConvertible) {
        self.value = value
        super.init()
    }

    @objc(initWithColor:)
    public init(color: TSWColor) {
        value = color.value
        super.init()
    }

    @objc(initWithHex:)
    public init(hex: Int) {
        value = hex
        super.init()
    }

    @objc(initWithStyle:)
    public init(style: String) {
        value = style
        super.init()
    }

    @objc public var materialColor: TSWColor {
        TSWColor(value: value.materialColor)
    }
}

@objc(TSWMaterials)
@MainActor
public final class TSWMaterials: NSObject {
    @objc public static var typeNames: [String] { Materials.typeNames }

    @objc(create:)
    public static func create(_ type: String) -> TSWMaterial? {
        switch type {
        case "Material":
            return TSWMaterial()
        case "MeshBasicMaterial":
            return TSWMeshBasicMaterial()
        case "MeshDepthMaterial":
            return TSWMeshDepthMaterial()
        case "MeshDistanceMaterial":
            return TSWMeshDistanceMaterial()
        case "MeshLambertMaterial":
            return TSWMeshLambertMaterial()
        case "MeshMatcapMaterial":
            return TSWMeshMatcapMaterial()
        case "MeshNormalMaterial":
            return TSWMeshNormalMaterial()
        case "MeshPhongMaterial":
            return TSWMeshPhongMaterial()
        case "MeshPhysicalMaterial":
            return TSWMeshPhysicalMaterial()
        case "MeshStandardMaterial":
            return TSWMeshStandardMaterial()
        case "MeshToonMaterial":
            return TSWMeshToonMaterial()
        case "PointsMaterial":
            return TSWPointsMaterial()
        case "LineBasicMaterial":
            return TSWLineBasicMaterial()
        case "LineDashedMaterial":
            return TSWLineDashedMaterial()
        case "SpriteMaterial":
            return TSWSpriteMaterial()
        case "ShadowMaterial":
            return TSWShadowMaterial()
        case "ShaderMaterial":
            return TSWShaderMaterial()
        case "RawShaderMaterial":
            return TSWRawShaderMaterial()
        default:
            return nil
        }
    }
}
