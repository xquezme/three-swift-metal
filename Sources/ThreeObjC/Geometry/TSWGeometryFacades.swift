import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWGeometryAttribute)
@MainActor
public final class TSWGeometryAttribute: NSObject {
    let attribute: any GeometryAttribute

    init(attribute: any GeometryAttribute) {
        self.attribute = attribute
        super.init()
    }

    @objc(initWithBufferAttribute:)
    public convenience init(bufferAttribute: TSWBufferAttribute) {
        self.init(attribute: bufferAttribute.attribute)
    }

    @objc(initWithInterleavedBufferAttribute:)
    public convenience init(interleavedBufferAttribute: TSWInterleavedBufferAttribute) {
        self.init(attribute: interleavedBufferAttribute.value)
    }

    @objc public var name: String {
        get { attribute.name }
        set { attribute.name = newValue }
    }

    @objc public var itemSize: Int { attribute.itemSize }
    @objc public var count: Int { attribute.count }
    @objc public var normalized: Bool { attribute.normalized }

    @objc public var needsUpdate: Bool {
        get { attribute.needsUpdate }
        set { attribute.needsUpdate = newValue }
    }

    @objc public var arrayLength: Int { attribute.array.length }
    @objc public var arrayKind: String {
        switch attribute.array.kind {
        case .float32: return "Float32Array"
        case .float64: return "Float64Array"
        case .uint32: return "Uint32Array"
        case .uint16: return "Uint16Array"
        case .uint8: return "Uint8Array"
        case .uint8Clamped: return "Uint8ClampedArray"
        case .int32: return "Int32Array"
        case .int16: return "Int16Array"
        case .int8: return "Int8Array"
        }
    }

    @objc(getX:) public func getX(_ index: Int) -> CGFloat { attribute.getX(index) }
    @objc(getY:) public func getY(_ index: Int) -> CGFloat { attribute.getY(index) }
    @objc(getZ:) public func getZ(_ index: Int) -> CGFloat { attribute.getZ(index) }
    @objc(getW:) public func getW(_ index: Int) -> CGFloat { attribute.getW(index) }
    @objc public func clone() -> TSWBufferAttribute {
        TSWBufferAttribute(attribute: attribute.clone())
    }
    @objc public func toJSON() -> [String: Any] { attribute.toJSON() }
}

@objc(TSWParametricFunctions)
@MainActor
public final class TSWParametricFunctions: NSObject {
    @objc(kleinU:v:)
    public static func klein(_ u: CGFloat, _ v: CGFloat) -> TSWVector3 {
        TSWVector3(value: ParametricFunctions.klein(u, v))
    }

    @objc(planeU:v:)
    public static func plane(_ u: CGFloat, _ v: CGFloat) -> TSWVector3 {
        TSWVector3(value: ParametricFunctions.plane(u, v))
    }

    @objc(mobiusU:t:)
    public static func mobius(_ u: CGFloat, _ t: CGFloat) -> TSWVector3 {
        TSWVector3(value: ParametricFunctions.mobius(u, t))
    }

    @objc(mobius3dU:t:)
    public static func mobius3d(_ u: CGFloat, _ t: CGFloat) -> TSWVector3 {
        TSWVector3(value: ParametricFunctions.mobius3d(u, t))
    }
}

@objc(TSWParametricGeometry)
@MainActor
public final class TSWParametricGeometry: TSWGeometry {
    private var parametric: ParametricGeometry { geometry as! ParametricGeometry }

    @objc public override init() {
        super.init(geometry: ParametricGeometry())
    }

    @objc(initWithFunction:slices:stacks:)
    public init(
        function: @escaping (CGFloat, CGFloat) -> TSWVector3,
        slices: Int,
        stacks: Int,
    ) {
        super.init(geometry: ParametricGeometry({ u, v in function(u, v).value }, slices, stacks))
    }

    @objc(initWithFunction:)
    public convenience init(function: @escaping (CGFloat, CGFloat) -> TSWVector3) {
        self.init(function: function, slices: 8, stacks: 8)
    }

    @objc public var function: (CGFloat, CGFloat) -> TSWVector3 {
        get {
            { u, v in TSWVector3(value: self.parametric.function(u, v)) }
        }
        set {
            parametric.function = { u, v in newValue(u, v).value }
        }
    }

    @objc public var slices: Int {
        get { parametric.slices }
        set { parametric.slices = newValue }
    }

    @objc public var stacks: Int {
        get { parametric.stacks }
        set { parametric.stacks = newValue }
    }
}

@objc(TSWRoundedBoxGeometry)
@MainActor
public final class TSWRoundedBoxGeometry: TSWGeometry {
    private var rounded: RoundedBoxGeometry { geometry as! RoundedBoxGeometry }

    @objc public override init() {
        super.init(geometry: RoundedBoxGeometry())
    }

    @objc(initWithWidth:height:depth:segments:radius:)
    public init(width: CGFloat, height: CGFloat, depth: CGFloat, segments: Int, radius: CGFloat) {
        super.init(geometry: RoundedBoxGeometry(width, height, depth, segments: segments, radius: radius))
    }

    @objc(initWithWidth:height:depth:)
    public convenience init(width: CGFloat, height: CGFloat, depth: CGFloat) {
        self.init(width: width, height: height, depth: depth, segments: 2, radius: 0.1)
    }

    init(roundedBox: RoundedBoxGeometry) {
        super.init(geometry: roundedBox)
    }

    @objc public var width: CGFloat {
        get { rounded.parameters.width }
        set { rounded.parameters.width = newValue }
    }

    @objc public var height: CGFloat {
        get { rounded.parameters.height }
        set { rounded.parameters.height = newValue }
    }

    @objc public var depth: CGFloat {
        get { rounded.parameters.depth }
        set { rounded.parameters.depth = newValue }
    }

    @objc public var segments: Int {
        get { rounded.parameters.segments }
        set { rounded.parameters.segments = newValue }
    }

    @objc public var radius: CGFloat {
        get { rounded.parameters.radius }
        set { rounded.parameters.radius = newValue }
    }

    @objc(fromJSON:)
    public static func fromJSON(_ data: [String: Any]) -> TSWRoundedBoxGeometry {
        TSWRoundedBoxGeometry(roundedBox: RoundedBoxGeometry.fromJSON(data))
    }
}

@objc(TSWWorldUVGenerator)
@MainActor
public final class TSWWorldUVGenerator: NSObject {
    let value = WorldUVGenerator()

    @objc public override init() {
        super.init()
    }

    @objc(generateTopUVWithGeometry:vertices:indexA:indexB:indexC:)
    public func generateTopUV(
        _ geometry: TSWGeometry,
        _ vertices: [CGFloat],
        _ indexA: Int,
        _ indexB: Int,
        _ indexC: Int,
    ) -> [TSWVector2] {
        value.generateTopUV(geometry.geometry, vertices, indexA, indexB, indexC)
            .map(TSWVector2.init(value:))
    }

    @objc(generateSideWallUVWithGeometry:vertices:indexA:indexB:indexC:indexD:)
    public func generateSideWallUV(
        _ geometry: TSWGeometry,
        _ vertices: [CGFloat],
        _ indexA: Int,
        _ indexB: Int,
        _ indexC: Int,
        _ indexD: Int,
    ) -> [TSWVector2] {
        value.generateSideWallUV(geometry.geometry, vertices, indexA, indexB, indexC, indexD)
            .map(TSWVector2.init(value:))
    }
}

@objc(TSWExtrudeGeometryOptions)
@MainActor
public final class TSWExtrudeGeometryOptions: NSObject {
    private var _bevelSize: CGFloat?

    @objc public var curveSegments: CGFloat = 12
    @objc public var steps: CGFloat = 1
    @objc public var depth: CGFloat = 1
    @objc public var bevelEnabled: Bool = true
    @objc public var bevelThickness: CGFloat = 0.2
    @objc public var bevelOffset: CGFloat = 0
    @objc public var bevelSegments: CGFloat = 3
    @objc public var extrudePath: TSWCurve3?
    @objc public var uvGenerator: TSWWorldUVGenerator?

    public override init() {
        super.init()
    }

    @objc public var bevelSize: CGFloat {
        get { _bevelSize ?? (bevelThickness - 0.1) }
        set { _bevelSize = newValue }
    }

    var options: ExtrudeGeometry.Options {
        ExtrudeGeometry.Options(
            curveSegments: curveSegments,
            steps: steps,
            depth: depth,
            bevelEnabled: bevelEnabled,
            bevelThickness: bevelThickness,
            bevelSize: _bevelSize,
            bevelOffset: bevelOffset,
            bevelSegments: bevelSegments,
            extrudePath: extrudePath?.curve,
            UVGenerator: uvGenerator?.value,
        )
    }
}

@objc(TSWExtrudeGeometry)
@MainActor
public final class TSWExtrudeGeometry: TSWGeometry {
    private var extrude: ExtrudeGeometry { geometry as! ExtrudeGeometry }

    @objc public override init() {
        super.init(geometry: ExtrudeGeometry())
    }

    @objc(initWithShape:)
    public init(shape: TSWShape) {
        super.init(geometry: ExtrudeGeometry(shape.path as! Shape))
    }

    @objc(initWithShape:options:)
    public init(shape: TSWShape, options: TSWExtrudeGeometryOptions) {
        super.init(geometry: ExtrudeGeometry(shape.path as! Shape, options.options))
    }

    @objc(initWithShapes:)
    public init(shapes: [TSWShape]) {
        super.init(geometry: ExtrudeGeometry(shapes.map { $0.path as! Shape }))
    }

    @objc(initWithShapes:options:)
    public init(shapes: [TSWShape], options: TSWExtrudeGeometryOptions) {
        super.init(geometry: ExtrudeGeometry(shapes.map { $0.path as! Shape }, options.options))
    }

    @objc public var shapeCount: Int { extrude.parameters.shapes.count }

    @objc public var curveSegments: CGFloat {
        get { extrude.parameters.options.curveSegments }
        set { extrude.parameters.options.curveSegments = newValue }
    }

    @objc public var steps: CGFloat {
        get { extrude.parameters.options.steps }
        set { extrude.parameters.options.steps = newValue }
    }

    @objc public var depth: CGFloat {
        get { extrude.parameters.options.depth }
        set { extrude.parameters.options.depth = newValue }
    }

    @objc public var bevelEnabled: Bool {
        get { extrude.parameters.options.bevelEnabled }
        set { extrude.parameters.options.bevelEnabled = newValue }
    }

    @objc public var bevelThickness: CGFloat {
        get { extrude.parameters.options.bevelThickness }
        set { extrude.parameters.options.bevelThickness = newValue }
    }

    @objc public var bevelSize: CGFloat {
        get { extrude.parameters.options.bevelSize }
        set { extrude.parameters.options.bevelSize = newValue }
    }

    @objc public var bevelOffset: CGFloat {
        get { extrude.parameters.options.bevelOffset }
        set { extrude.parameters.options.bevelOffset = newValue }
    }

    @objc public var bevelSegments: CGFloat {
        get { extrude.parameters.options.bevelSegments }
        set { extrude.parameters.options.bevelSegments = newValue }
    }

    @objc public var extrudePath: TSWCurve3? {
        get { extrude.parameters.options.extrudePath.map { TSWCurve3(curve: $0) } }
        set { extrude.parameters.options.extrudePath = newValue?.curve }
    }
}
