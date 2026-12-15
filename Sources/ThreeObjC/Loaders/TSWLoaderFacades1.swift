// Objective-C facades for Collada loader data types.

import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWColladaKinematicsTransformValue)
@MainActor
public final class TSWColladaKinematicsTransformValue: NSObject {
    private let value: ColladaKinematicsTransformValue
    init(value: ColladaKinematicsTransformValue) {
        self.value = value
        super.init()
    }
    @objc public var isMatrix: Bool {
        if case .matrix = value { return true }
        return false
    }
    @objc public var isVector: Bool {
        if case .vector = value { return true }
        return false
    }
    @objc public var matrix: TSWMatrix4? {
        if case .matrix(let matrix) = value { return TSWMatrix4(value: matrix) }
        return nil
    }
    @objc public var vector: TSWVector3? {
        if case .vector(let vector) = value { return TSWVector3(value: vector) }
        return nil
    }
}

@objc(TSWColladaDocument)
@MainActor
public final class TSWColladaDocument: NSObject {
    var documentValue: ColladaDocument?
    @objc public var library: TSWColladaLibrary = TSWColladaLibrary()
    @objc public var asset: TSWColladaAsset = TSWColladaAsset()
    @objc public var collada: TSWXMLNode = TSWXMLNode()
    public override init() {
        documentValue = nil
        super.init()
    }
    init(value: ColladaDocument) {
        documentValue = value
        library = TSWColladaLibrary(value: value.library)
        asset = TSWColladaAsset(value: value.asset)
        collada = TSWXMLNode(node: value.collada)
        super.init()
    }
}

@objc(TSWColladaAsset)
@MainActor
public final class TSWColladaAsset: NSObject {
    var swiftValue: ColladaAsset?
    @objc public var unit: CGFloat = 1
    @objc public var upAxis: String = "Y_UP"
    public override init() { super.init() }
    init(value: ColladaAsset) {
        swiftValue = value
        unit = value.unit
        upAxis = value.upAxis
        super.init()
    }
}

@objc(TSWColladaLibrary)
@MainActor
public final class TSWColladaLibrary: NSObject {
    var swiftValue: ColladaLibrary?
    @objc public var animations: [String: TSWColladaAnimation] = [:]
    @objc public var clips: [String: TSWColladaAnimationClip] = [:]
    @objc public var controllers: [String: TSWColladaController] = [:]
    @objc public var images: [String: TSWColladaImage] = [:]
    @objc public var effects: [String: TSWColladaEffect] = [:]
    @objc public var materials: [String: TSWColladaMaterial] = [:]
    @objc public var cameras: [String: TSWColladaCamera] = [:]
    @objc public var lights: [String: TSWColladaLight] = [:]
    @objc public var geometries: [String: TSWColladaGeometry] = [:]
    @objc public var nodes: [String: TSWColladaParserNode] = [:]
    @objc public var visualScenes: [String: TSWColladaVisualScene] = [:]
    @objc public var kinematicsModels: [String: TSWColladaKinematicsModel] = [:]
    @objc public var physicsModels: [String: TSWColladaPhysicsModel] = [:]
    @objc public var kinematicsScenes: [String: TSWColladaKinematicsScene] = [:]
    @objc public var joints: [String: TSWColladaKinematicsJoint] = [:]
    public override init() { super.init() }
    init(value: ColladaLibrary) {
        swiftValue = value
        animations = value.animations.mapValues { TSWColladaAnimation(value: $0) }
        clips = value.clips.mapValues { TSWColladaAnimationClip(value: $0) }
        controllers = value.controllers.mapValues { TSWColladaController(value: $0) }
        images = value.images.mapValues { TSWColladaImage(value: $0) }
        effects = value.effects.mapValues { TSWColladaEffect(value: $0) }
        materials = value.materials.mapValues { TSWColladaMaterial(value: $0) }
        cameras = value.cameras.mapValues { TSWColladaCamera(value: $0) }
        lights = value.lights.mapValues { TSWColladaLight(value: $0) }
        geometries = value.geometries.mapValues { TSWColladaGeometry(value: $0) }
        nodes = value.nodes.mapValues { TSWColladaParserNode(value: $0) }
        visualScenes = value.visualScenes.mapValues { TSWColladaVisualScene(value: $0) }
        kinematicsModels = value.kinematicsModels.mapValues { TSWColladaKinematicsModel(value: $0) }
        physicsModels = value.physicsModels.mapValues { TSWColladaPhysicsModel(value: $0) }
        kinematicsScenes = value.kinematicsScenes.mapValues { TSWColladaKinematicsScene(value: $0) }
        joints = value.joints.mapValues { TSWColladaKinematicsJoint(value: $0) }
        super.init()
    }
}

@objc(TSWColladaAnimation)
@MainActor
public final class TSWColladaAnimation: NSObject {
    var swiftValue: ColladaAnimation?
    @objc public var sources: [String: TSWColladaParserSource] = [:]
    @objc public var samplers: [String: TSWColladaAnimationSampler] = [:]
    @objc public var channels: [String: TSWColladaAnimationChannel] = [:]
    public override init() { super.init() }
    init(value: ColladaAnimation) {
        swiftValue = value
        sources = value.sources.mapValues { TSWColladaParserSource(value: $0) }
        samplers = value.samplers.mapValues { TSWColladaAnimationSampler(value: $0) }
        channels = value.channels.mapValues { TSWColladaAnimationChannel(value: $0) }
        super.init()
    }
}

@objc(TSWColladaAnimationSampler)
@MainActor
public final class TSWColladaAnimationSampler: NSObject {
    var swiftValue: ColladaAnimationSampler?
    @objc public var inputs: [String: String] = [:]
    public override init() { super.init() }
    init(value: ColladaAnimationSampler) {
        swiftValue = value
        inputs = value.inputs
        super.init()
    }
}

@objc(TSWColladaAnimationChannel)
@MainActor
public final class TSWColladaAnimationChannel: NSObject {
    var swiftValue: ColladaAnimationChannel?
    @objc public var id: String = ""
    @objc public var sid: String = ""
    @objc public var member: String? = nil
    @objc public var indices: [Int]? = nil
    @objc public var arraySyntax: Bool = false
    @objc public var memberSyntax: Bool = false
    @objc public var sampler: String = ""
    public override init() { super.init() }
    init(value: ColladaAnimationChannel) {
        swiftValue = value
        id = value.id
        sid = value.sid
        member = value.member
        indices = value.indices
        arraySyntax = value.arraySyntax
        memberSyntax = value.memberSyntax
        sampler = value.sampler
        super.init()
    }
}

@objc(TSWColladaAnimationClip)
@MainActor
public final class TSWColladaAnimationClip: NSObject {
    var swiftValue: ColladaAnimationClip?
    @objc public var name: String = "default"
    @objc public var start: CGFloat = 0
    @objc public var end: CGFloat = 0
    @objc public var animations: [String] = []
    public override init() { super.init() }
    init(value: ColladaAnimationClip) {
        swiftValue = value
        name = value.name
        start = value.start
        end = value.end
        animations = value.animations
        super.init()
    }
}

@objc(TSWColladaController)
@MainActor
public final class TSWColladaController: NSObject {
    var swiftValue: ColladaController?
    @objc public var id: String? = nil
    @objc public var skin: TSWColladaSkin? = nil
    public override init() { super.init() }
    init(value: ColladaController) {
        swiftValue = value
        id = value.id
        skin = value.skin.map { TSWColladaSkin(value: $0) }
        super.init()
    }
}

@objc(TSWColladaSkin)
@MainActor
public final class TSWColladaSkin: NSObject {
    var swiftValue: ColladaSkin?
    @objc public var sources: [String: TSWColladaParserSource] = [:]
    @objc public var bindShapeMatrix: [CGFloat]? = nil
    @objc public var joints: TSWColladaJoints? = nil
    @objc public var vertexWeights: TSWColladaVertexWeights? = nil
    public override init() { super.init() }
    init(value: ColladaSkin) {
        swiftValue = value
        sources = value.sources.mapValues { TSWColladaParserSource(value: $0) }
        bindShapeMatrix = value.bindShapeMatrix
        joints = value.joints.map { TSWColladaJoints(value: $0) }
        vertexWeights = value.vertexWeights.map { TSWColladaVertexWeights(value: $0) }
        super.init()
    }
}

@objc(TSWColladaJoints)
@MainActor
public final class TSWColladaJoints: NSObject {
    var swiftValue: ColladaJoints?
    @objc public var inputs: [String: String] = [:]
    public override init() { super.init() }
    init(value: ColladaJoints) {
        swiftValue = value
        inputs = value.inputs
        super.init()
    }
}

@objc(TSWColladaVertexWeights)
@MainActor
public final class TSWColladaVertexWeights: NSObject {
    var swiftValue: ColladaVertexWeights?
    @objc public var inputs: [String: TSWColladaVertexWeightInput] = [:]
    @objc public var vcount: [Int]? = nil
    @objc public var v: [Int]? = nil
    public override init() { super.init() }
    init(value: ColladaVertexWeights) {
        swiftValue = value
        inputs = value.inputs.mapValues { TSWColladaVertexWeightInput(value: $0) }
        vcount = value.vcount
        v = value.v
        super.init()
    }
}

@objc(TSWColladaVertexWeightInput)
@MainActor
public final class TSWColladaVertexWeightInput: NSObject {
    var swiftValue: ColladaVertexWeightInput?
    @objc public var id: String = ""
    @objc public var offset: Int = 0
    public override init() { super.init() }
    init(value: ColladaVertexWeightInput) {
        swiftValue = value
        id = value.id
        offset = value.offset
        super.init()
    }
}

@objc(TSWColladaImage)
@MainActor
public final class TSWColladaImage: NSObject {
    var swiftValue: ColladaImage?
    @objc(sourcePath) public var initFrom: String = ""
    public override init() { super.init() }
    init(value: ColladaImage) {
        swiftValue = value
        initFrom = value.initFrom
        super.init()
    }
}

@objc(TSWColladaEffect)
@MainActor
public final class TSWColladaEffect: NSObject {
    var swiftValue: ColladaEffect?
    @objc public var profile: TSWColladaEffectProfileCommon? = nil
    public override init() { super.init() }
    init(value: ColladaEffect) {
        swiftValue = value
        profile = value.profile.map { TSWColladaEffectProfileCommon(value: $0) }
        super.init()
    }
}

@objc(TSWColladaEffectProfileCommon)
@MainActor
public final class TSWColladaEffectProfileCommon: NSObject {
    var swiftValue: ColladaEffectProfileCommon?
    @objc public var surfaces: [String: TSWColladaEffectSurface] = [:]
    @objc public var samplers: [String: TSWColladaEffectSampler] = [:]
    @objc public var technique: TSWColladaEffectTechnique? = nil
    @objc public var extra: TSWColladaEffectExtra? = nil
    public override init() { super.init() }
    init(value: ColladaEffectProfileCommon) {
        swiftValue = value
        surfaces = value.surfaces.mapValues { TSWColladaEffectSurface(value: $0) }
        samplers = value.samplers.mapValues { TSWColladaEffectSampler(value: $0) }
        technique = value.technique.map { TSWColladaEffectTechnique(value: $0) }
        extra = value.extra.map { TSWColladaEffectExtra(value: $0) }
        super.init()
    }
}

@objc(TSWColladaEffectSurface)
@MainActor
public final class TSWColladaEffectSurface: NSObject {
    var swiftValue: ColladaEffectSurface?
    @objc(sourcePath) public var initFrom: String? = nil
    public override init() { super.init() }
    init(value: ColladaEffectSurface) {
        swiftValue = value
        initFrom = value.initFrom
        super.init()
    }
}

@objc(TSWColladaEffectSampler)
@MainActor
public final class TSWColladaEffectSampler: NSObject {
    var swiftValue: ColladaEffectSampler?
    @objc public var source: String? = nil
    public override init() { super.init() }
    init(value: ColladaEffectSampler) {
        swiftValue = value
        source = value.source
        super.init()
    }
}

@objc(TSWColladaEffectTechnique)
@MainActor
public final class TSWColladaEffectTechnique: NSObject {
    var swiftValue: ColladaEffectTechnique?
    @objc public var type: String? = nil
    @objc public var parameters: TSWColladaEffectParameters? = nil
    @objc public var extra: TSWColladaEffectExtra? = nil
    public override init() { super.init() }
    init(value: ColladaEffectTechnique) {
        swiftValue = value
        type = value.type
        parameters = value.parameters.map { TSWColladaEffectParameters(value: $0) }
        extra = value.extra.map { TSWColladaEffectExtra(value: $0) }
        super.init()
    }
}

@objc(TSWColladaEffectParameters)
@MainActor
public final class TSWColladaEffectParameters: NSObject {
    var swiftValue: ColladaEffectParameters?
    @objc public var emission: TSWColladaParserEffectParameter? = nil
    @objc public var diffuse: TSWColladaParserEffectParameter? = nil
    @objc public var specular: TSWColladaParserEffectParameter? = nil
    @objc public var bump: TSWColladaParserEffectParameter? = nil
    @objc public var ambient: TSWColladaParserEffectParameter? = nil
    @objc public var shininess: TSWColladaParserEffectParameter? = nil
    @objc public var transparency: TSWColladaParserEffectParameter? = nil
    @objc public var transparent: TSWColladaEffectTransparent? = nil
    public override init() { super.init() }
    init(value: ColladaEffectParameters) {
        swiftValue = value
        emission = value.emission.map { TSWColladaParserEffectParameter(value: $0) }
        diffuse = value.diffuse.map { TSWColladaParserEffectParameter(value: $0) }
        specular = value.specular.map { TSWColladaParserEffectParameter(value: $0) }
        bump = value.bump.map { TSWColladaParserEffectParameter(value: $0) }
        ambient = value.ambient.map { TSWColladaParserEffectParameter(value: $0) }
        shininess = value.shininess.map { TSWColladaParserEffectParameter(value: $0) }
        transparency = value.transparency.map { TSWColladaParserEffectParameter(value: $0) }
        transparent = value.transparent.map { TSWColladaEffectTransparent(value: $0) }
        super.init()
    }
}

@objc(TSWColladaParserEffectParameter)
@MainActor
public final class TSWColladaParserEffectParameter: NSObject {
    var swiftValue: ColladaParserEffectParameter?
    @objc public var color: [CGFloat]? = nil
    @objc public var floatValue: NSNumber? = nil
    @objc public var texture: TSWColladaEffectTexture? = nil
    public override init() { super.init() }
    init(value: ColladaParserEffectParameter) {
        swiftValue = value
        color = value.color
        floatValue = value.float.map { NSNumber(value: $0) }
        texture = value.texture.map { TSWColladaEffectTexture(value: $0) }
        super.init()
    }
}

@objc(TSWColladaEffectTexture)
@MainActor
public final class TSWColladaEffectTexture: NSObject {
    var swiftValue: ColladaEffectTexture?
    @objc public var id: String = ""
    @objc public var extra: TSWColladaEffectParameterTexture = TSWColladaEffectParameterTexture()
    public override init() { super.init() }
    init(value: ColladaEffectTexture) {
        swiftValue = value
        id = value.id
        extra = TSWColladaEffectParameterTexture(value: value.extra)
        super.init()
    }
}

@objc(TSWColladaEffectTransparent)
@MainActor
public final class TSWColladaEffectTransparent: NSObject {
    var swiftValue: ColladaEffectTransparent?
    @objc public var opaque: String = "A_ONE"
    @objc public var data: TSWColladaParserEffectParameter = TSWColladaParserEffectParameter()
    public override init() { super.init() }
    init(value: ColladaEffectTransparent) {
        swiftValue = value
        opaque = value.opaque
        data = TSWColladaParserEffectParameter(value: value.data)
        super.init()
    }
}

@objc(TSWColladaEffectParameterTexture)
@MainActor
public final class TSWColladaEffectParameterTexture: NSObject {
    var swiftValue: ColladaEffectParameterTexture?
    @objc public var technique: TSWColladaEffectTextureTechnique = TSWColladaEffectTextureTechnique()
    @objc public var bump: TSWColladaEffectExtraTechniqueBump? = nil
    public override init() { super.init() }
    init(value: ColladaEffectParameterTexture) {
        swiftValue = value
        technique = TSWColladaEffectTextureTechnique(value: value.technique)
        bump = value.bump.map { TSWColladaEffectExtraTechniqueBump(value: $0) }
        super.init()
    }
}

@objc(TSWColladaEffectTextureTechnique)
@MainActor
public final class TSWColladaEffectTextureTechnique: NSObject {
    var swiftValue: ColladaEffectTextureTechnique?
    @objc public var repeatU: NSNumber? = nil
    @objc public var repeatV: NSNumber? = nil
    @objc public var offsetU: NSNumber? = nil
    @objc public var offsetV: NSNumber? = nil
    @objc public var wrapU: NSNumber? = nil
    @objc public var wrapV: NSNumber? = nil
    public override init() { super.init() }
    init(value: ColladaEffectTextureTechnique) {
        swiftValue = value
        repeatU = value.repeatU.map { NSNumber(value: $0) }
        repeatV = value.repeatV.map { NSNumber(value: $0) }
        offsetU = value.offsetU.map { NSNumber(value: $0) }
        offsetV = value.offsetV.map { NSNumber(value: $0) }
        wrapU = value.wrapU.map { NSNumber(value: $0) }
        wrapV = value.wrapV.map { NSNumber(value: $0) }
        super.init()
    }
}

@objc(TSWColladaEffectExtraTechniqueBump)
@MainActor
public final class TSWColladaEffectExtraTechniqueBump: NSObject {
    var swiftValue: ColladaEffectExtraTechniqueBump?
    @objc public var texture: TSWColladaEffectExtraTechniqueBumpTexture? = nil
    public override init() { super.init() }
    init(value: ColladaEffectExtraTechniqueBump) {
        swiftValue = value
        texture = value.texture.map { TSWColladaEffectExtraTechniqueBumpTexture(value: $0) }
        super.init()
    }
}

@objc(TSWColladaEffectExtraTechniqueBumpTexture)
@MainActor
public final class TSWColladaEffectExtraTechniqueBumpTexture: NSObject {
    var swiftValue: ColladaEffectExtraTechniqueBumpTexture?
    @objc public var id: String = ""
    @objc public var texcoord: String = ""
    @objc public var extra: TSWColladaEffectParameterTexture? = nil
    public override init() { super.init() }
    init(value: ColladaEffectExtraTechniqueBumpTexture) {
        swiftValue = value
        id = value.id
        texcoord = value.texcoord
        extra = value.extra.flatMap { box -> TSWColladaEffectParameterTexture? in
            if case .texture(let t) = box { return TSWColladaEffectParameterTexture(value: t) }
            return nil
        }
        super.init()
    }
}

@objc(TSWColladaEffectExtra)
@MainActor
public final class TSWColladaEffectExtra: NSObject {
    var swiftValue: ColladaEffectExtra?
    @objc public var technique: TSWColladaEffectExtraTechnique? = nil
    public override init() { super.init() }
    init(value: ColladaEffectExtra) {
        swiftValue = value
        technique = value.technique.map { TSWColladaEffectExtraTechnique(value: $0) }
        super.init()
    }
}

@objc(TSWColladaEffectExtraTechnique)
@MainActor
public final class TSWColladaEffectExtraTechnique: NSObject {
    var swiftValue: ColladaEffectExtraTechnique?
    @objc public var doubleSided: NSNumber? = nil
    @objc public var bump: TSWColladaEffectExtraTechniqueBump? = nil
    public override init() { super.init() }
    init(value: ColladaEffectExtraTechnique) {
        swiftValue = value
        doubleSided = value.doubleSided.map { NSNumber(value: $0) }
        bump = value.bump.map { TSWColladaEffectExtraTechniqueBump(value: $0) }
        super.init()
    }
}

@objc(TSWColladaMaterial)
@MainActor
public final class TSWColladaMaterial: NSObject {
    var swiftValue: ColladaMaterial?
    @objc public var name: String? = nil
    @objc public var url: String? = nil
    public override init() { super.init() }
    init(value: ColladaMaterial) {
        swiftValue = value
        name = value.name
        url = value.url
        super.init()
    }
}

@objc(TSWColladaCamera)
@MainActor
public final class TSWColladaCamera: NSObject {
    var swiftValue: ColladaCamera?
    @objc public var name: String? = nil
    @objc public var optics: TSWColladaCameraOptics? = nil
    public override init() { super.init() }
    init(value: ColladaCamera) {
        swiftValue = value
        name = value.name
        optics = value.optics.map { TSWColladaCameraOptics(value: $0) }
        super.init()
    }
}

@objc(TSWColladaCameraOptics)
@MainActor
public final class TSWColladaCameraOptics: NSObject {
    var swiftValue: ColladaCameraOptics?
    @objc public var technique: String? = nil
    @objc public var parameters: TSWColladaCameraParameters? = nil
    public override init() { super.init() }
    init(value: ColladaCameraOptics) {
        swiftValue = value
        technique = value.technique
        parameters = value.parameters.map { TSWColladaCameraParameters(value: $0) }
        super.init()
    }
}

@objc(TSWColladaCameraParameters)
@MainActor
public final class TSWColladaCameraParameters: NSObject {
    var swiftValue: ColladaCameraParameters?
    @objc public var xfov: NSNumber? = nil
    @objc public var yfov: NSNumber? = nil
    @objc public var xmag: NSNumber? = nil
    @objc public var ymag: NSNumber? = nil
    @objc public var znear: NSNumber? = nil
    @objc public var zfar: NSNumber? = nil
    @objc public var aspectRatio: NSNumber? = nil
    public override init() { super.init() }
    init(value: ColladaCameraParameters) {
        swiftValue = value
        xfov = value.xfov.map { NSNumber(value: $0) }
        yfov = value.yfov.map { NSNumber(value: $0) }
        xmag = value.xmag.map { NSNumber(value: $0) }
        ymag = value.ymag.map { NSNumber(value: $0) }
        znear = value.znear.map { NSNumber(value: $0) }
        zfar = value.zfar.map { NSNumber(value: $0) }
        aspectRatio = value.aspectRatio.map { NSNumber(value: $0) }
        super.init()
    }
}

@objc(TSWColladaLight)
@MainActor
public final class TSWColladaLight: NSObject {
    var swiftValue: ColladaLight?
    @objc public var technique: String? = nil
    @objc public var parameters: TSWColladaLightParameters? = nil
    public override init() { super.init() }
    init(value: ColladaLight) {
        swiftValue = value
        technique = value.technique
        parameters = value.parameters.map { TSWColladaLightParameters(value: $0) }
        super.init()
    }
}

@objc(TSWColladaLightParameters)
@MainActor
public final class TSWColladaLightParameters: NSObject {
    var swiftValue: ColladaLightParameters?
    @objc public var color: TSWColor? = nil
    @objc public var falloffAngle: NSNumber? = nil
    @objc public var distance: NSNumber? = nil
    public override init() { super.init() }
    init(value: ColladaLightParameters) {
        swiftValue = value
        color = value.color.map { TSWColor(value: $0) }
        falloffAngle = value.falloffAngle.map { NSNumber(value: $0) }
        distance = value.distance.map { NSNumber(value: $0) }
        super.init()
    }
}

@objc(TSWColladaGeometry)
@MainActor
public final class TSWColladaGeometry: NSObject {
    var swiftValue: ColladaGeometry?
    @objc public var name: String? = nil
    @objc public var sources: [String: TSWColladaParserSource] = [:]
    @objc public var vertices: [String: String] = [:]
    @objc public var primitives: [TSWColladaGeometryPrimitive] = []
    public override init() { super.init() }
    init(value: ColladaGeometry) {
        swiftValue = value
        name = value.name
        sources = value.sources.mapValues { TSWColladaParserSource(value: $0) }
        vertices = value.vertices
        primitives = value.primitives.map { TSWColladaGeometryPrimitive(value: $0) }
        super.init()
    }
}

@objc(TSWColladaParserSource)
@MainActor
public final class TSWColladaParserSource: NSObject {
    var swiftValue: ColladaParserSource?
    @objc public var array: [CGFloat] = []
    @objc public var names: [String] = []
    @objc public var stride: Int = 3
    public override init() { super.init() }
    init(value: ColladaParserSource) {
        swiftValue = value
        array = value.array
        names = value.names
        stride = value.stride
        super.init()
    }
}

@objc(TSWColladaGeometryPrimitive)
@MainActor
public final class TSWColladaGeometryPrimitive: NSObject {
    var swiftValue: ColladaGeometryPrimitive?
    @objc public var type: String = ""
    @objc public var material: String? = nil
    @objc public var count: Int = 0
    @objc public var inputs: [String: TSWColladaPrimitiveInput] = [:]
    @objc public var stride: Int = 0
    @objc public var hasUV: Bool = false
    @objc public var vcount: [Int]? = nil
    @objc public var p: [Int]? = nil
    public override init() { super.init() }
    init(value: ColladaGeometryPrimitive) {
        swiftValue = value
        type = value.type
        material = value.material
        count = value.count
        inputs = value.inputs.mapValues { TSWColladaPrimitiveInput(value: $0) }
        stride = value.stride
        hasUV = value.hasUV
        vcount = value.vcount
        p = value.p
        super.init()
    }
}

@objc(TSWColladaPrimitiveInput)
@MainActor
public final class TSWColladaPrimitiveInput: NSObject {
    var swiftValue: ColladaPrimitiveInput?
    @objc public var id: String = ""
    @objc public var offset: Int = 0
    public override init() { super.init() }
    init(value: ColladaPrimitiveInput) {
        swiftValue = value
        id = value.id
        offset = value.offset
        super.init()
    }
}

@objc(TSWColladaKinematicsJoint)
@MainActor
public final class TSWColladaKinematicsJoint: NSObject {
    var swiftValue: ColladaKinematicsJoint?
    @objc public var sid: String? = nil
    @objc public var name: String = ""
    @objc public var axis: TSWVector3 = TSWVector3()
    @objc public var limits: TSWColladaJointLimits = TSWColladaJointLimits()
    @objc public var type: String = ""
    @objc public var isStatic: Bool = false
    @objc public var zeroPosition: CGFloat = 0
    @objc public var middlePosition: CGFloat = 0
    public override init() { super.init() }
    init(value: ColladaKinematicsJoint) {
        swiftValue = value
        sid = value.sid
        name = value.name
        axis = TSWVector3(value: value.axis)
        limits = TSWColladaJointLimits(value: value.limits)
        type = value.type
        isStatic = value.isStatic
        zeroPosition = value.zeroPosition
        middlePosition = value.middlePosition
        super.init()
    }
}

@objc(TSWColladaJointLimits)
@MainActor
public final class TSWColladaJointLimits: NSObject {
    var swiftValue: ColladaJointLimits?
    @objc public var min: CGFloat = 0
    @objc public var max: CGFloat = 0
    public override init() { super.init() }
    init(value: ColladaJointLimits) {
        swiftValue = value
        min = value.min
        max = value.max
        super.init()
    }
}

@objc(TSWColladaKinematicsModel)
@MainActor
public final class TSWColladaKinematicsModel: NSObject {
    var swiftValue: ColladaKinematicsModel?
    @objc public var name: String = ""
    @objc public var joints: [String: TSWColladaKinematicsJoint] = [:]
    @objc public var links: [TSWColladaKinematicsLink] = []
    public override init() { super.init() }
    init(value: ColladaKinematicsModel) {
        swiftValue = value
        name = value.name
        joints = value.joints.mapValues { TSWColladaKinematicsJoint(value: $0) }
        links = value.links.map { TSWColladaKinematicsLink(value: $0) }
        super.init()
    }
}

@objc(TSWColladaKinematicsLink)
@MainActor
public final class TSWColladaKinematicsLink: NSObject {
    var swiftValue: ColladaKinematicsLink?
    @objc public var sid: String? = nil
    @objc public var name: String = ""
    @objc public var attachments: [TSWColladaKinematicsAttachment] = []
    @objc public var transforms: [TSWColladaKinematicsTransform] = []
    public override init() { super.init() }
    init(value: ColladaKinematicsLink) {
        swiftValue = value
        sid = value.sid
        name = value.name
        attachments = value.attachments.map { TSWColladaKinematicsAttachment(value: $0) }
        transforms = value.transforms.map { TSWColladaKinematicsTransform(value: $0) }
        super.init()
    }
}

@objc(TSWColladaKinematicsAttachment)
@MainActor
public final class TSWColladaKinematicsAttachment: NSObject {
    var swiftValue: ColladaKinematicsAttachment?
    @objc public var joint: String = ""
    @objc public var transforms: [TSWColladaKinematicsTransform] = []
    @objc public var links: [TSWColladaKinematicsLink] = []
    public override init() { super.init() }
    init(value: ColladaKinematicsAttachment) {
        swiftValue = value
        joint = value.joint
        transforms = value.transforms.map { TSWColladaKinematicsTransform(value: $0) }
        links = value.links.map { TSWColladaKinematicsLink(value: $0) }
        super.init()
    }
}

@objc(TSWColladaKinematicsTransform)
@MainActor
public final class TSWColladaKinematicsTransform: NSObject {
    var swiftValue: ColladaKinematicsTransform?
    @objc public var type: String = ""
    @objc public var obj: TSWColladaKinematicsTransformValue? = nil
    @objc public var angle: NSNumber? = nil
    public override init() { super.init() }
    init(value: ColladaKinematicsTransform) {
        swiftValue = value
        type = value.type
        obj = value.obj.map { TSWColladaKinematicsTransformValue(value: $0) }
        angle = value.angle.map { NSNumber(value: $0) }
        super.init()
    }
}

@objc(TSWColladaPhysicsModel)
@MainActor
public final class TSWColladaPhysicsModel: NSObject {
    var swiftValue: ColladaPhysicsModel?
    @objc public var name: String = ""
    @objc public var rigidBodies: [String: TSWColladaPhysicsRigidBody] = [:]
    public override init() { super.init() }
    init(value: ColladaPhysicsModel) {
        swiftValue = value
        name = value.name
        rigidBodies = value.rigidBodies.mapValues { TSWColladaPhysicsRigidBody(value: $0) }
        super.init()
    }
}

@objc(TSWColladaPhysicsRigidBody)
@MainActor
public final class TSWColladaPhysicsRigidBody: NSObject {
    var swiftValue: ColladaPhysicsRigidBody?
    @objc public var inertia: [CGFloat]? = nil
    @objc public var mass: NSNumber? = nil
    public override init() { super.init() }
    init(value: ColladaPhysicsRigidBody) {
        swiftValue = value
        inertia = value.inertia
        mass = value.mass.map { NSNumber(value: $0) }
        super.init()
    }
}

@objc(TSWColladaKinematicsScene)
@MainActor
public final class TSWColladaKinematicsScene: NSObject {
    var swiftValue: ColladaKinematicsScene?
    @objc public var bindJointAxis: [TSWColladaBindJointAxis] = []
    public override init() { super.init() }
    init(value: ColladaKinematicsScene) {
        swiftValue = value
        bindJointAxis = value.bindJointAxis.map { TSWColladaBindJointAxis(value: $0) }
        super.init()
    }
}

@objc(TSWColladaBindJointAxis)
@MainActor
public final class TSWColladaBindJointAxis: NSObject {
    var swiftValue: ColladaBindJointAxis?
    @objc public var target: String = ""
    @objc public var axis: String? = nil
    @objc public var jointIndex: String? = nil
    public override init() { super.init() }
    init(value: ColladaBindJointAxis) {
        swiftValue = value
        target = value.target
        axis = value.axis
        jointIndex = value.jointIndex
        super.init()
    }
}

@objc(TSWColladaNodeInstance)
@MainActor
public final class TSWColladaNodeInstance: NSObject {
    var swiftValue: ColladaNodeInstance?
    @objc public var id: String = ""
    @objc public var materials: [String: String] = [:]
    @objc public var skeletons: [String] = []
    public override init() { super.init() }
    init(value: ColladaNodeInstance) {
        swiftValue = value
        id = value.id
        materials = value.materials
        skeletons = value.skeletons
        super.init()
    }
}

@objc(TSWColladaTransformData)
@MainActor
public final class TSWColladaTransformData: NSObject {
    var swiftValue: ColladaTransformData?
    @objc public var type: String = ""
    @objc public var array: [CGFloat]? = nil
    @objc public var x: NSNumber? = nil
    @objc public var y: NSNumber? = nil
    @objc public var z: NSNumber? = nil
    @objc public var axis: [CGFloat]? = nil
    @objc public var angle: NSNumber? = nil
    public override init() { super.init() }
    init(value: ColladaTransformData) {
        swiftValue = value
        type = value.type
        array = value.array
        x = value.x.map { NSNumber(value: $0) }
        y = value.y.map { NSNumber(value: $0) }
        z = value.z.map { NSNumber(value: $0) }
        axis = value.axis
        angle = value.angle.map { NSNumber(value: $0) }
        super.init()
    }
}

@objc(TSWColladaParserNode)
@MainActor
public final class TSWColladaParserNode: NSObject {
    var swiftValue: ColladaParserNode?
    @objc public var name: String = ""
    @objc public var type: String? = nil
    @objc public var id: String? = nil
    @objc public var sid: String? = nil
    @objc public var matrix: TSWMatrix4 = TSWMatrix4()
    @objc public var nodes: [String] = []
    @objc public var instanceCameras: [String] = []
    @objc public var instanceControllers: [TSWColladaNodeInstance] = []
    @objc public var instanceLights: [String] = []
    @objc public var instanceGeometries: [TSWColladaNodeInstance] = []
    @objc public var instanceNodes: [String] = []
    @objc public var transforms: [String: String] = [:]
    @objc public var transformData: [String: TSWColladaTransformData] = [:]
    @objc public var transformOrder: [String] = []
    public override init() { super.init() }
    init(value: ColladaParserNode) {
        swiftValue = value
        name = value.name
        type = value.type
        id = value.id
        sid = value.sid
        matrix = TSWMatrix4(value: value.matrix)
        nodes = value.nodes
        instanceCameras = value.instanceCameras
        instanceControllers = value.instanceControllers.map { TSWColladaNodeInstance(value: $0) }
        instanceLights = value.instanceLights
        instanceGeometries = value.instanceGeometries.map { TSWColladaNodeInstance(value: $0) }
        instanceNodes = value.instanceNodes
        transforms = value.transforms
        transformData = value.transformData.mapValues { TSWColladaTransformData(value: $0) }
        transformOrder = value.transformOrder
        super.init()
    }
}

@objc(TSWColladaVisualScene)
@MainActor
public final class TSWColladaVisualScene: NSObject {
    var swiftValue: ColladaVisualScene?
    @objc public var name: String? = nil
    @objc public var children: [TSWColladaParserNode] = []
    public override init() { super.init() }
    init(value: ColladaVisualScene) {
        swiftValue = value
        name = value.name
        children = value.children.map { TSWColladaParserNode(value: $0) }
        super.init()
    }
}

// MARK: - Composer value types

@objc(TSWColladaInterpolationInfo)
@MainActor
public final class TSWColladaInterpolationInfo: NSObject {
    var value: ColladaInterpolationInfo
    @objc public override init() {
        value = ColladaInterpolationInfo()
        super.init()
    }
    @objc(initWithType:uniform:)
    public init(type: String, uniform: Bool) {
        value = ColladaInterpolationInfo(type: type, uniform: uniform)
        super.init()
    }
    init(value: ColladaInterpolationInfo) {
        self.value = value
        super.init()
    }
    @objc public var type: String {
        get { value.type }
        set { value.type = newValue }
    }
    @objc public var uniform: Bool {
        get { value.uniform }
        set { value.uniform = newValue }
    }
}

@objc(TSWColladaAnimationComponent)
@MainActor
public final class TSWColladaAnimationComponent: NSObject {
    @objc public var times: [CGFloat]
    @objc public var values: [CGFloat]
    @objc public var stride: Int
    @objc public var arraySyntax: Bool
    @objc public var indices: [Int]?
    @objc public var interpolation: [String]?
    @objc public var inTangent: [CGFloat]?
    @objc public var outTangent: [CGFloat]?
    @objc public var inTangentStride: Int
    @objc public var outTangentStride: Int

    public override init() {
        times = []
        values = []
        stride = 0
        arraySyntax = false
        indices = nil
        interpolation = nil
        inTangent = nil
        outTangent = nil
        inTangentStride = 0
        outTangentStride = 0
        super.init()
    }

    @objc(
        initWithTimes:
        values:
        stride:
        arraySyntax:
        indices:
        interpolation:
        inTangent:
        outTangent:
        inTangentStride:
        outTangentStride:
    )
    public init(
        times: [CGFloat],
        values: [CGFloat],
        stride: Int,
        arraySyntax: Bool,
        indices: [Int]?,
        interpolation: [String]?,
        inTangent: [CGFloat]?,
        outTangent: [CGFloat]?,
        inTangentStride: Int,
        outTangentStride: Int,
    ) {
        self.times = times
        self.values = values
        self.stride = stride
        self.arraySyntax = arraySyntax
        self.indices = indices
        self.interpolation = interpolation
        self.inTangent = inTangent
        self.outTangent = outTangent
        self.inTangentStride = inTangentStride
        self.outTangentStride = outTangentStride
        super.init()
    }

    init(value: ColladaAnimationComponent) {
        times = value.times
        values = value.values
        stride = value.stride
        arraySyntax = value.arraySyntax
        indices = value.indices
        interpolation = value.interpolation
        inTangent = value.inTangent
        outTangent = value.outTangent
        inTangentStride = value.inTangentStride
        outTangentStride = value.outTangentStride
        super.init()
    }
}

@objc(TSWColladaMatrixKeyframe)
@MainActor
public final class TSWColladaMatrixKeyframe: NSObject {
    @objc public var time: CGFloat
    @objc public var value: [Any]

    public override init() {
        time = 0
        value = []
        super.init()
    }

    @objc(initWithTime:value:)
    public init(time: CGFloat, value: [Any]) {
        self.time = time
        self.value = value
        super.init()
    }

    init(value source: ColladaMatrixKeyframe) {
        time = source.time
        value = source.value.map { element in
            if let element { return NSNumber(value: element) }
            return NSNull()
        }
        super.init()
    }

    func swiftValue() -> ColladaMatrixKeyframe {
        ColladaMatrixKeyframe(
            time: time,
            value: value.compactMap { ($0 as? NSNumber).map { CGFloat($0.doubleValue) } },
        )
    }
}

@objc(TSWColladaSkinJoint)
@MainActor
public final class TSWColladaSkinJoint: NSObject {
    @objc public var name: String
    @objc public var boneInverse: TSWMatrix4

    public override init() {
        name = ""
        boneInverse = TSWMatrix4()
        super.init()
    }

    @objc(initWithName:boneInverse:)
    public init(name: String, boneInverse: TSWMatrix4) {
        self.name = name
        self.boneInverse = boneInverse
        super.init()
    }

    init(value: ColladaSkinJoint) {
        name = value.name
        boneInverse = TSWMatrix4(value: value.boneInverse)
        super.init()
    }
}

@objc(TSWColladaSkinBuild)
@MainActor
public final class TSWColladaSkinBuild: NSObject {
    @objc public var joints: [TSWColladaSkinJoint]
    @objc public var indices: TSWColladaParserSource
    @objc public var weights: TSWColladaParserSource
    @objc public var bindMatrix: TSWMatrix4

    public override init() {
        joints = []
        indices = TSWColladaParserSource()
        weights = TSWColladaParserSource()
        bindMatrix = TSWMatrix4()
        super.init()
    }

    @objc(initWithJoints:indices:weights:bindMatrix:)
    public init(
        joints: [TSWColladaSkinJoint],
        indices: TSWColladaParserSource,
        weights: TSWColladaParserSource,
        bindMatrix: TSWMatrix4,
    ) {
        self.joints = joints
        self.indices = indices
        self.weights = weights
        self.bindMatrix = bindMatrix
        super.init()
    }

    init(value: ColladaSkinBuild) {
        joints = value.joints.map { TSWColladaSkinJoint(value: $0) }
        indices = TSWColladaParserSource(value: value.indices)
        weights = TSWColladaParserSource(value: value.weights)
        bindMatrix = TSWMatrix4(value: value.bindMatrix)
        super.init()
    }
}

@objc(TSWColladaControllerBuild)
@MainActor
public final class TSWColladaControllerBuild: NSObject {
    @objc public var id: String?
    @objc public var skin: TSWColladaSkinBuild?

    public override init() {
        id = nil
        skin = nil
        super.init()
    }

    @objc(initWithId:skin:)
    public init(id: String?, skin: TSWColladaSkinBuild?) {
        self.id = id
        self.skin = skin
        super.init()
    }

    init(value: ColladaControllerBuild) {
        id = value.id
        skin = value.skin.map { TSWColladaSkinBuild(value: $0) }
        super.init()
    }
}

@objc(TSWColladaGeometryBuild)
@MainActor
public final class TSWColladaGeometryBuild: NSObject {
    @objc public var data: TSWBufferGeometry
    @objc public var type: String
    @objc public var materialKeys: [String]

    public override init() {
        data = TSWBufferGeometry()
        type = ""
        materialKeys = []
        super.init()
    }

    @objc(initWithData:type:materialKeys:)
    public init(data: TSWBufferGeometry, type: String, materialKeys: [String]) {
        self.data = data
        self.type = type
        self.materialKeys = materialKeys
        super.init()
    }

    init(value: ColladaGeometryBuild) {
        data = TSWBufferGeometry(bufferGeometry: value.data)
        type = value.type
        materialKeys = value.materialKeys
        super.init()
    }
}

@objc(TSWColladaTransformEntry)
@MainActor
public final class TSWColladaTransformEntry: NSObject {
    @objc public var sid: String?
    @objc public var type: String
    @objc public var obj: TSWColladaKinematicsTransformValue?
    @objc public var angle: NSNumber?

    public override init() {
        sid = nil
        type = ""
        obj = nil
        angle = nil
        super.init()
    }

    @objc(initWithSid:type:obj:angle:)
    public init(sid: String?, type: String, obj: TSWColladaKinematicsTransformValue?, angle: NSNumber?) {
        self.sid = sid
        self.type = type
        self.obj = obj
        self.angle = angle
        super.init()
    }

    init(value: ColladaTransformEntry) {
        sid = value.sid
        type = value.type
        obj = value.obj.map { TSWColladaKinematicsTransformValue(value: $0) }
        angle = value.angle.map { NSNumber(value: $0) }
        super.init()
    }
}

@objc(TSWColladaBoneBuild)
@MainActor
public final class TSWColladaBoneBuild: NSObject {
    @objc public var bone: TSWBone
    @objc public var boneInverse: TSWMatrix4
    @objc public var processed: Bool

    public override init() {
        bone = TSWBone()
        boneInverse = TSWMatrix4()
        processed = false
        super.init()
    }

    @objc(initWithBone:boneInverse:processed:)
    public init(bone: TSWBone, boneInverse: TSWMatrix4, processed: Bool) {
        self.bone = bone
        self.boneInverse = boneInverse
        self.processed = processed
        super.init()
    }

    init(value: ColladaBoneBuild) {
        bone = TSWBone(bone: value.bone)
        boneInverse = TSWMatrix4(value: value.boneInverse)
        processed = value.processed
        super.init()
    }
}

extension TSWBone {
    convenience init(bone: Bone) {
        self.init()
        self.object = bone
    }
}

// MARK: - Kinematics

@objc(TSWColladaKinematics)
@MainActor
public final class TSWColladaKinematics: NSObject {
    private let value: ColladaKinematics

    public override init() {
        value = ColladaKinematics()
        super.init()
    }

    init(value: ColladaKinematics) {
        self.value = value
        super.init()
    }

    @objc public var joints: [String: TSWColladaKinematicsJoint]? {
        value.joints.map { joints in
            joints.mapValues { TSWColladaKinematicsJoint(value: $0) }
        }
    }

    @objc(getJointValue:) public func getJointValue(_ jointIndex: String) -> NSNumber? {
        value.getJointValue(jointIndex).map { NSNumber(value: $0) }
    }

    @objc(setJointValue:value:) public func setJointValue(_ jointIndex: String, _ jointValue: CGFloat) {
        value.setJointValue(jointIndex, jointValue)
    }
}

// MARK: - Collada parser

@objc(TSWColladaParser)
@MainActor
public final class TSWColladaParser: NSObject {
    private let parser = ColladaParser()

    @objc public override init() { super.init() }

    @objc public var count: Int {
        get { parser.count }
        set { parser.count = newValue }
    }

    @objc public var library: TSWColladaLibrary {
        TSWColladaLibrary(value: parser.library)
    }

    @objc public var collada: TSWXMLNode? {
        parser.collada.map { TSWXMLNode(node: $0) }
    }

    @objc public func generateId() -> String { parser.generateId() }

    @objc(parseText:) public func parse(_ text: String) -> TSWColladaDocument? {
        parser.parse(text).map(TSWColladaDocument.init(value:))
    }

    @objc(parserErrorToText:) public func parserErrorToText(_ parserError: TSWXMLNode) -> String {
        parser.parserErrorToText(parserError.node)
    }

    @objc(parseAsset:) public func parseAsset(_ xml: TSWXMLNode) -> TSWColladaAsset {
        TSWColladaAsset(value: parser.parseAsset(xml.node))
    }

    @objc(parseAssetUnit:) public func parseAssetUnit(_ xml: TSWXMLNode?) -> CGFloat {
        parser.parseAssetUnit(xml?.node)
    }

    @objc(parseAssetUpAxis:) public func parseAssetUpAxis(_ xml: TSWXMLNode?) -> String {
        parser.parseAssetUpAxis(xml?.node)
    }

    @objc(parseAnimation:) public func parseAnimation(_ xml: TSWXMLNode) -> TSWColladaAnimation {
        TSWColladaAnimation(value: parser.parseAnimation(xml.node))
    }

    @objc(parseAnimationSampler:) public func parseAnimationSampler(_ xml: TSWXMLNode) -> TSWColladaAnimationSampler {
        TSWColladaAnimationSampler(value: parser.parseAnimationSampler(xml.node))
    }

    @objc(parseAnimationChannel:) public func parseAnimationChannel(_ xml: TSWXMLNode) -> TSWColladaAnimationChannel {
        TSWColladaAnimationChannel(value: parser.parseAnimationChannel(xml.node))
    }

    @objc(parseAnimationClip:) public func parseAnimationClip(_ xml: TSWXMLNode) -> TSWColladaAnimationClip {
        TSWColladaAnimationClip(value: parser.parseAnimationClip(xml.node))
    }

    @objc(parseController:) public func parseController(_ xml: TSWXMLNode) -> TSWColladaController {
        TSWColladaController(value: parser.parseController(xml.node))
    }

    @objc(parseSkin:) public func parseSkin(_ xml: TSWXMLNode) -> TSWColladaSkin {
        TSWColladaSkin(value: parser.parseSkin(xml.node))
    }

    @objc(parseJoints:) public func parseJoints(_ xml: TSWXMLNode) -> TSWColladaJoints {
        TSWColladaJoints(value: parser.parseJoints(xml.node))
    }

    @objc(parseVertexWeights:) public func parseVertexWeights(_ xml: TSWXMLNode) -> TSWColladaVertexWeights {
        TSWColladaVertexWeights(value: parser.parseVertexWeights(xml.node))
    }

    @objc(parseImage:) public func parseImage(_ xml: TSWXMLNode) -> TSWColladaImage {
        TSWColladaImage(value: parser.parseImage(xml.node))
    }

    @objc(parseEffect:) public func parseEffect(_ xml: TSWXMLNode) -> TSWColladaEffect {
        TSWColladaEffect(value: parser.parseEffect(xml.node))
    }

    @objc(parseEffectProfileCOMMON:) public func parseEffectProfileCOMMON(
        _ xml: TSWXMLNode
    ) -> TSWColladaEffectProfileCommon {
        TSWColladaEffectProfileCommon(value: parser.parseEffectProfileCOMMON(xml.node))
    }

    @objc(parseEffectSurface:) public func parseEffectSurface(_ xml: TSWXMLNode) -> TSWColladaEffectSurface {
        TSWColladaEffectSurface(value: parser.parseEffectSurface(xml.node))
    }

    @objc(parseEffectSampler:) public func parseEffectSampler(_ xml: TSWXMLNode) -> TSWColladaEffectSampler {
        TSWColladaEffectSampler(value: parser.parseEffectSampler(xml.node))
    }

    @objc(parseEffectTechnique:) public func parseEffectTechnique(_ xml: TSWXMLNode) -> TSWColladaEffectTechnique {
        TSWColladaEffectTechnique(value: parser.parseEffectTechnique(xml.node))
    }

    @objc(parseEffectParameters:) public func parseEffectParameters(_ xml: TSWXMLNode) -> TSWColladaEffectParameters {
        TSWColladaEffectParameters(value: parser.parseEffectParameters(xml.node))
    }

    @objc(parseEffectParameter:) public func parseEffectParameter(_ xml: TSWXMLNode) -> TSWColladaParserEffectParameter
    {
        TSWColladaParserEffectParameter(value: parser.parseEffectParameter(xml.node))
    }

    @objc(parseEffectParameterTexture:) public func parseEffectParameterTexture(
        _ xml: TSWXMLNode
    ) -> TSWColladaEffectParameterTexture {
        TSWColladaEffectParameterTexture(value: parser.parseEffectParameterTexture(xml.node))
    }

    @objc(parseEffectExtra:) public func parseEffectExtra(_ xml: TSWXMLNode) -> TSWColladaEffectExtra {
        TSWColladaEffectExtra(value: parser.parseEffectExtra(xml.node))
    }

    @objc(parseEffectExtraTechnique:) public func parseEffectExtraTechnique(
        _ xml: TSWXMLNode
    ) -> TSWColladaEffectExtraTechnique {
        TSWColladaEffectExtraTechnique(value: parser.parseEffectExtraTechnique(xml.node))
    }

    @objc(parseEffectExtraTechniqueBump:) public func parseEffectExtraTechniqueBump(
        _ xml: TSWXMLNode
    ) -> TSWColladaEffectExtraTechniqueBump {
        TSWColladaEffectExtraTechniqueBump(value: parser.parseEffectExtraTechniqueBump(xml.node))
    }

    @objc(parseMaterial:) public func parseMaterial(_ xml: TSWXMLNode) -> TSWColladaMaterial {
        TSWColladaMaterial(value: parser.parseMaterial(xml.node))
    }

    @objc(parseCamera:) public func parseCamera(_ xml: TSWXMLNode) -> TSWColladaCamera {
        TSWColladaCamera(value: parser.parseCamera(xml.node))
    }

    @objc(parseCameraOptics:) public func parseCameraOptics(_ xml: TSWXMLNode) -> TSWColladaCameraOptics {
        TSWColladaCameraOptics(value: parser.parseCameraOptics(xml.node))
    }

    @objc(parseCameraTechnique:) public func parseCameraTechnique(_ xml: TSWXMLNode) -> TSWColladaCameraOptics {
        TSWColladaCameraOptics(value: parser.parseCameraTechnique(xml.node))
    }

    @objc(parseCameraParameters:) public func parseCameraParameters(_ xml: TSWXMLNode) -> TSWColladaCameraParameters {
        TSWColladaCameraParameters(value: parser.parseCameraParameters(xml.node))
    }

    @objc(parseLight:) public func parseLight(_ xml: TSWXMLNode) -> TSWColladaLight {
        TSWColladaLight(value: parser.parseLight(xml.node))
    }

    @objc(parseLightTechnique:) public func parseLightTechnique(_ xml: TSWXMLNode) -> TSWColladaLight {
        TSWColladaLight(value: parser.parseLightTechnique(xml.node))
    }

    @objc(parseLightParameters:) public func parseLightParameters(_ xml: TSWXMLNode) -> TSWColladaLightParameters {
        TSWColladaLightParameters(value: parser.parseLightParameters(xml.node))
    }

    @objc(parseGeometry:) public func parseGeometry(_ xml: TSWXMLNode) -> TSWColladaGeometry? {
        parser.parseGeometry(xml.node).map(TSWColladaGeometry.init(value:))
    }

    @objc(parseSource:) public func parseSource(_ xml: TSWXMLNode) -> TSWColladaParserSource {
        TSWColladaParserSource(value: parser.parseSource(xml.node))
    }

    @objc(parseGeometryVertices:) public func parseGeometryVertices(_ xml: TSWXMLNode) -> [String: String] {
        parser.parseGeometryVertices(xml.node)
    }

    @objc(parseGeometryPrimitive:) public func parseGeometryPrimitive(_ xml: TSWXMLNode) -> TSWColladaGeometryPrimitive?
    {
        parser.parseGeometryPrimitive(xml.node).map(TSWColladaGeometryPrimitive.init(value:))
    }

    @objc(parseLibraryJoint:) public func parseLibraryJoint(_ xml: TSWXMLNode) -> TSWColladaKinematicsJoint? {
        parser.parseLibraryJoint(xml.node).map(TSWColladaKinematicsJoint.init(value:))
    }

    @objc(parseKinematicsModel:) public func parseKinematicsModel(_ xml: TSWXMLNode) -> TSWColladaKinematicsModel {
        TSWColladaKinematicsModel(value: parser.parseKinematicsModel(xml.node))
    }

    @objc(parseKinematicsJoint:) public func parseKinematicsJoint(_ xml: TSWXMLNode) -> TSWColladaKinematicsJoint? {
        parser.parseKinematicsJoint(xml.node).map(TSWColladaKinematicsJoint.init(value:))
    }

    @objc(parseKinematicsJointParameter:) public func parseKinematicsJointParameter(
        _ xml: TSWXMLNode
    ) -> TSWColladaKinematicsJoint {
        TSWColladaKinematicsJoint(value: parser.parseKinematicsJointParameter(xml.node))
    }

    @objc(parseKinematicsLink:) public func parseKinematicsLink(_ xml: TSWXMLNode) -> TSWColladaKinematicsLink {
        TSWColladaKinematicsLink(value: parser.parseKinematicsLink(xml.node))
    }

    @objc(parseKinematicsAttachment:) public func parseKinematicsAttachment(
        _ xml: TSWXMLNode
    ) -> TSWColladaKinematicsAttachment {
        TSWColladaKinematicsAttachment(value: parser.parseKinematicsAttachment(xml.node))
    }

    @objc(parseKinematicsTransform:) public func parseKinematicsTransform(
        _ xml: TSWXMLNode
    ) -> TSWColladaKinematicsTransform {
        TSWColladaKinematicsTransform(value: parser.parseKinematicsTransform(xml.node))
    }

    @objc(parsePhysicsModel:) public func parsePhysicsModel(_ xml: TSWXMLNode) -> TSWColladaPhysicsModel {
        TSWColladaPhysicsModel(value: parser.parsePhysicsModel(xml.node))
    }

    @objc(parseKinematicsScene:) public func parseKinematicsScene(_ xml: TSWXMLNode) -> TSWColladaKinematicsScene {
        TSWColladaKinematicsScene(value: parser.parseKinematicsScene(xml.node))
    }

    @objc(parseKinematicsBindJointAxis:) public func parseKinematicsBindJointAxis(
        _ xml: TSWXMLNode
    ) -> TSWColladaBindJointAxis {
        TSWColladaBindJointAxis(value: parser.parseKinematicsBindJointAxis(xml.node))
    }

    @objc(prepareNodes:) public func prepareNodes(_ xml: TSWXMLNode) {
        parser.prepareNodes(xml.node)
    }

    @objc(parseNode:) public func parseNode(_ xml: TSWXMLNode) -> TSWColladaParserNode {
        TSWColladaParserNode(value: parser.parseNode(xml.node))
    }

    @objc(parseNodeInstance:) public func parseNodeInstance(_ xml: TSWXMLNode) -> TSWColladaNodeInstance {
        TSWColladaNodeInstance(value: parser.parseNodeInstance(xml.node))
    }

    @objc(parseVisualScene:) public func parseVisualScene(_ xml: TSWXMLNode) -> TSWColladaVisualScene {
        TSWColladaVisualScene(value: parser.parseVisualScene(xml.node))
    }

    @objc(hasNodeWithId:) public func hasNode(id: String) -> Bool {
        parser.hasNode(id: id)
    }
}

// MARK: - Collada composer

@objc(TSWColladaComposer)
@MainActor
public final class TSWColladaComposer: NSObject {
    private let composer: ColladaComposer

    @objc(initWithDocument:collada:tgaLoader:)
    public init?(
        document: TSWColladaDocument,
        collada: TSWXMLNode,
        tgaLoader: TSWTGALoader?,
    ) {
        guard let documentValue = document.documentValue else { return nil }
        composer = ColladaComposer(
            library: documentValue.library,
            collada: collada.node,
            textureLoader: nil,
            tgaLoader: tgaLoader?.specificLoader,
        )
        super.init()
    }

    @objc(initWithDocument:collada:)
    public convenience init?(document: TSWColladaDocument, collada: TSWXMLNode) {
        self.init(document: document, collada: collada, tgaLoader: nil)
    }

    @objc public var library: TSWColladaLibrary {
        TSWColladaLibrary(value: composer.library)
    }

    @objc public var collada: TSWXMLNode { TSWXMLNode(node: composer.collada) }

    @objc public var textureLoader: TSWLoader? {
        get { composer.textureLoader.map { TSWLoader(value: $0) } }
        set { composer.textureLoader = newValue?.value as? TextureLoader }
    }

    @objc public var tgaLoader: TSWTGALoader? {
        get { composer.tgaLoader.map { TSWTGALoader(loader: $0) } }
        set { composer.tgaLoader = newValue?.specificLoader }
    }

    @objc public var tempColor: TSWColor {
        get { TSWColor(value: composer.tempColor) }
        set { composer.tempColor = newValue.value }
    }

    @objc public var animations: [TSWAnimationClip] {
        get { composer.animations.map(TSWAnimationClip.init(clip:)) }
        set { composer.animations = newValue.map(\.clip) }
    }

    @objc public var kinematics: TSWColladaKinematics {
        TSWColladaKinematics(value: composer.kinematics)
    }

    @objc public var position: TSWVector3 {
        get { TSWVector3(value: composer.position) }
        set { composer.position = newValue.value }
    }

    @objc public var scale: TSWVector3 {
        get { TSWVector3(value: composer.scale) }
        set { composer.scale = newValue.value }
    }

    @objc public var quaternion: TSWQuaternion {
        get { TSWQuaternion(value: composer.quaternion) }
        set { composer.quaternion = newValue.value }
    }

    @objc public var matrix: TSWMatrix4 {
        get { TSWMatrix4(value: composer.matrix) }
        set { composer.matrix = newValue.value }
    }

    @objc public var fallbackMaterial: TSWMaterial {
        TSWMaterial(material: composer.fallbackMaterial)
    }

    @objc public func compose() -> TSWColladaResult {
        TSWColladaResult(result: composer.compose())
    }

    @objc public func isEmpty(_ object: [String: Any]) -> Bool {
        object.isEmpty
    }

    @objc(buildAnimation:) public func buildAnimation(_ data: TSWColladaAnimation) -> [TSWKeyframeTrack] {
        guard let value = data.swiftValue else { return [] }
        return composer.buildAnimation(value).map(TSWKeyframeTrack.init(track:))
    }

    @objc(hasPivotTransforms:) public func hasPivotTransforms(_ nodeData: TSWColladaParserNode) -> Bool {
        guard let value = nodeData.swiftValue else { return false }
        return composer.hasPivotTransforms(value)
    }

    @objc(getAnimation:) public func getAnimation(_ id: String) -> [TSWKeyframeTrack] {
        composer.getAnimation(id).map(TSWKeyframeTrack.init(track:))
    }

    @objc(buildAnimationClip:) public func buildAnimationClip(_ data: TSWColladaAnimationClip) -> TSWAnimationClip? {
        guard let value = data.swiftValue else { return nil }
        return TSWAnimationClip(clip: composer.buildAnimationClip(value))
    }

    @objc(getAnimationClip:) public func getAnimationClip(_ id: String) -> TSWAnimationClip {
        TSWAnimationClip(clip: composer.getAnimationClip(id))
    }

    @objc(buildController:) public func buildController(_ data: TSWColladaController) -> TSWColladaControllerBuild? {
        guard let value = data.swiftValue else { return nil }
        return TSWColladaControllerBuild(value: composer.buildController(value))
    }

    @objc(buildSkin:) public func buildSkin(_ data: TSWColladaSkin) -> TSWColladaSkinBuild? {
        guard let value = data.swiftValue else { return nil }
        return TSWColladaSkinBuild(value: composer.buildSkin(value))
    }

    @objc(getController:) public func getController(_ id: String) -> TSWColladaControllerBuild? {
        composer.getController(id).map(TSWColladaControllerBuild.init(value:))
    }

    @objc(buildImage:) public func buildImage(_ data: TSWColladaImage) -> String? {
        guard let value = data.swiftValue else { return nil }
        return composer.buildImage(value)
    }

    @objc(getImage:) public func getImage(_ id: String) -> String? {
        composer.getImage(id)
    }

    @objc(buildEffect:) public func buildEffect(_ data: TSWColladaEffect) -> TSWColladaEffect? {
        guard let value = data.swiftValue else { return nil }
        return TSWColladaEffect(value: composer.buildEffect(value))
    }

    @objc(getEffect:) public func getEffect(_ id: String?) -> TSWColladaEffect? {
        composer.getEffect(id).map(TSWColladaEffect.init(value:))
    }

    @objc(getTextureLoader:) public func getTextureLoader(_ image: String) -> TSWLoader? {
        composer.getTextureLoader(image).map(TSWLoader.init(value:))
    }

    @objc(buildMaterial:) public func buildMaterial(_ data: TSWColladaMaterial) -> TSWMaterial? {
        guard let value = data.swiftValue else { return nil }
        return TSWMaterial(material: composer.buildMaterial(value))
    }

    @objc(getMaterial:) public func getMaterial(_ id: String?) -> TSWMaterial? {
        composer.getMaterial(id).map(TSWMaterial.init(material:))
    }

    @objc(buildCamera:) public func buildCamera(_ data: TSWColladaCamera) -> TSWObject3D? {
        guard let value = data.swiftValue else { return nil }
        return TSWObject3D(object: composer.buildCamera(value))
    }

    @objc(getCamera:) public func getCamera(_ id: String) -> TSWObject3D? {
        composer.getCamera(id).map(TSWObject3D.init(object:))
    }

    @objc(buildLight:) public func buildLight(_ data: TSWColladaLight) -> TSWObject3D? {
        guard let value = data.swiftValue else { return nil }
        return TSWObject3D(object: composer.buildLight(value))
    }

    @objc(getLight:) public func getLight(_ id: String) -> TSWObject3D? {
        composer.getLight(id).map(TSWObject3D.init(object:))
    }

    @objc(isEmptyGeometry:) public func isEmptyGeometry(_ primitives: [TSWColladaGeometryPrimitive]) -> Bool {
        primitives.isEmpty
    }

    @objc(checkUVCoordinates:) public func checkUVCoordinates(_ primitives: [TSWColladaGeometryPrimitive]) -> Bool {
        composer.checkUVCoordinates(primitives.compactMap(\.swiftValue))
    }

    @objc(buildGeometry:) public func buildGeometry(_ data: TSWColladaGeometry) -> [String: TSWColladaGeometryBuild] {
        guard let value = data.swiftValue else { return [:] }
        return composer.buildGeometry(value).mapValues { TSWColladaGeometryBuild(value: $0) }
    }

    @objc(getGeometry:) public func getGeometry(_ id: String) -> [String: TSWColladaGeometryBuild] {
        composer.getGeometry(id).mapValues { TSWColladaGeometryBuild(value: $0) }
    }

    @objc(buildKinematicsModel:) public func buildKinematicsModel(
        _ data: TSWColladaKinematicsModel
    ) -> TSWColladaKinematicsModel? {
        guard let value = data.swiftValue else { return nil }
        return TSWColladaKinematicsModel(value: composer.buildKinematicsModel(value))
    }

    @objc(getKinematicsModel:) public func getKinematicsModel(_ id: String) -> TSWColladaKinematicsModel? {
        composer.getKinematicsModel(id).map(TSWColladaKinematicsModel.init(value:))
    }

    @objc(buildKinematicsScene:) public func buildKinematicsScene(
        _ data: TSWColladaKinematicsScene
    ) -> TSWColladaKinematicsScene? {
        guard let value = data.swiftValue else { return nil }
        return TSWColladaKinematicsScene(value: composer.buildKinematicsScene(value))
    }

    @objc(getKinematicsScene:) public func getKinematicsScene(_ id: String) -> TSWColladaKinematicsScene? {
        composer.getKinematicsScene(id).map(TSWColladaKinematicsScene.init(value:))
    }

    @objc public func setupKinematics() { composer.setupKinematics() }

    @objc public func setupAnimations() { composer.setupAnimations() }

    @objc(buildNode:) public func buildNode(_ data: TSWColladaParserNode) -> TSWObject3D? {
        guard let value = data.swiftValue else { return nil }
        return TSWObject3D(object: composer.buildNode(value))
    }

    @objc(getNode:) public func getNode(_ id: String) -> TSWObject3D? {
        composer.getNode(id).map(TSWObject3D.init(object:))
    }

    @objc(hasNodeWithId:) public func hasNode(_ id: String) -> Bool {
        composer.hasNode(id)
    }

    @objc(buildVisualScene:) public func buildVisualScene(_ data: TSWColladaVisualScene) -> TSWGroup? {
        guard let value = data.swiftValue else { return nil }
        return TSWGroup(group: composer.buildVisualScene(value))
    }

    @objc(hasVisualSceneWithId:) public func hasVisualScene(_ id: String) -> Bool {
        composer.hasVisualScene(id)
    }

    @objc(getVisualScene:) public func getVisualScene(_ id: String) -> TSWGroup? {
        TSWGroup(group: composer.getVisualScene(id))
    }

    @objc(parseScene:) public func parseScene(_ xml: TSWXMLNode?) -> TSWGroup? {
        TSWGroup(group: composer.parseScene(xml?.node))
    }

    @objc(parseId:) public func parseId(_ text: String) -> String {
        composer.parseId(text)
    }

    @objc public func makeKinematicsDictionary() -> [String: Any] {
        composer.makeKinematicsDictionary()
    }
}
