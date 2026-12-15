import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWPath)
@MainActor
public class TSWPath: NSObject {
    let path: Path
    init(path: Path) {
        self.path = path
        super.init()
    }
    public override init() {
        path = Path()
        super.init()
    }
    @objc(moveToX:y:) public func moveTo(_ x: CGFloat, _ y: CGFloat) { path.moveTo(x, y) }
    @objc(lineToX:y:) public func lineTo(_ x: CGFloat, _ y: CGFloat) { path.lineTo(x, y) }
    @objc(quadraticCurveToCPX:cpY:x:y:) public func quadraticCurveTo(
        _ cpx: CGFloat,
        _ cpy: CGFloat,
        _ x: CGFloat,
        _ y: CGFloat,
    ) {
        path.quadraticCurveTo(cpx, cpy, x, y)
    }
    @objc(bezierCurveToCpx1:cpy1:cpx2:cpy2:x:y:)
    public func bezierCurveTo(
        _ cpx1: CGFloat,
        _ cpy1: CGFloat,
        _ cpx2: CGFloat,
        _ cpy2: CGFloat,
        _ x: CGFloat,
        _ y: CGFloat,
    ) {
        path.bezierCurveTo(cpx1, cpy1, cpx2, cpy2, x, y)
    }
    @objc public var pointCount: Int { path.getPoints().count }
}

@objc(TSWShape)
@MainActor
public final class TSWShape: TSWPath {
    private var shapeValue: Shape { path as! Shape }
    public override init() {
        super.init(path: Shape())
    }
    init(shape: Shape) {
        super.init(path: shape)
    }
    @objc(initWithPoints:)
    public init(points: [TSWVector2]) {
        super.init(path: Shape(points.map(\.value)))
    }
    @objc(addPointX:y:) public func addPoint(_ x: CGFloat, _ y: CGFloat) {
        shapeValue.moveTo(x, y)
    }
    @objc public var holeCount: Int { shapeValue.holes.count }
    @objc(addHole:) public func addHole(_ path: TSWPath) {
        shapeValue.holes.append(path.path)
    }
}

@objc(TSWShapeGeometry)
@MainActor
public final class TSWShapeGeometry: TSWGeometry {
    @objc(initWithShape:curveSegments:)
    public init(shape: TSWShape, curveSegments: CGFloat) {
        super.init(geometry: ShapeGeometry(shape.path as! Shape, curveSegments))
    }
}

@objc(TSWTubeGeometry)
@MainActor
public final class TSWTubeGeometry: TSWGeometry {
    @objc(initWithCurve:tubularSegments:radius:radialSegments:closed:)
    public init(curve: TSWCurve3, tubularSegments: CGFloat, radius: CGFloat, radialSegments: CGFloat, closed: Bool) {
        super.init(geometry: TubeGeometry(curve.curve, tubularSegments, radius, radialSegments, closed))
    }
}

@objc(TSWPolyhedronGeometry)
@MainActor
public final class TSWPolyhedronGeometry: TSWGeometry {
    @objc(initWithVertices:indices:radius:detail:)
    public init(vertices: [CGFloat], indices: [Int], radius: CGFloat, detail: Int) {
        super.init(geometry: PolyhedronGeometry(vertices, indices, radius, detail))
    }
}

@objc(TSWBoxLineGeometry)
@MainActor
public final class TSWBoxLineGeometry: TSWGeometry {
    @objc(initWithWidth:height:depth:widthSegments:heightSegments:depthSegments:)
    public init(
        width: CGFloat,
        height: CGFloat,
        depth: CGFloat,
        widthSegments: Int,
        heightSegments: Int,
        depthSegments: Int,
    ) {
        super.init(geometry: BoxLineGeometry(width, height, depth, widthSegments, heightSegments, depthSegments))
    }
    public override init() {
        super.init(geometry: BoxLineGeometry())
    }
}

@objc(TSWInstancedBufferGeometry)
@MainActor
public final class TSWInstancedBufferGeometry: TSWBufferGeometry {
    public override init() {
        super.init(bufferGeometry: InstancedBufferGeometry())
    }
    @objc public var instanceCount: CGFloat {
        get { (geometry as! InstancedBufferGeometry).instanceCount }
        set { (geometry as! InstancedBufferGeometry).instanceCount = newValue }
    }
}

@objc(TSWDirectionalLightHelper)
@MainActor
public final class TSWDirectionalLightHelper: TSWObject3D {
    @objc(initWithLight:size:colorHex:)
    public init(light: TSWDirectionalLight, size: CGFloat, colorHex: UInt32) {
        super.init(object: DirectionalLightHelper(light.object as! DirectionalLight, size, Color(Int(colorHex))))
    }
    @objc public func update() { (object as! DirectionalLightHelper).update() }
}

@objc(TSWHemisphereLightHelper)
@MainActor
public final class TSWHemisphereLightHelper: TSWObject3D {
    @objc(initWithLight:size:colorHex:)
    public init(light: TSWHemisphereLight, size: CGFloat, colorHex: UInt32) {
        super.init(object: HemisphereLightHelper(light.object as! HemisphereLight, size, Color(Int(colorHex))))
    }
    @objc public func update() { (object as! HemisphereLightHelper).update() }
}

@objc(TSWPointLightHelper)
@MainActor
public final class TSWPointLightHelper: TSWObject3D {
    @objc(initWithLight:sphereSize:colorHex:)
    public init(light: TSWPointLight, sphereSize: CGFloat, colorHex: UInt32) {
        super.init(object: PointLightHelper(light.object as! PointLight, sphereSize, Color(Int(colorHex))))
    }
    @objc public func update() { (object as! PointLightHelper).update() }
}

@objc(TSWSpotLightHelper)
@MainActor
public final class TSWSpotLightHelper: TSWObject3D {
    @objc(initWithLight:colorHex:)
    public init(light: TSWSpotLight, colorHex: UInt32) {
        super.init(object: SpotLightHelper(light.object as! SpotLight, Color(Int(colorHex))))
    }
    @objc public func update() { (object as! SpotLightHelper).update() }
}

@objc(TSWCubeTexture)
@MainActor
public final class TSWCubeTexture: TSWTexture {
    public override init() {
        super.init(texture: CubeTexture())
    }
}

@objc(TSWDataArrayTexture)
@MainActor
public final class TSWDataArrayTexture: TSWTexture {
    @objc(initWithWidth:height:depth:)
    public init(width: Int, height: Int, depth: Int) {
        let data = TypedArray([CGFloat](repeating: 0, count: max(1, width * height * depth * 4)), kind: .uint8)
        super.init(texture: DataArrayTexture(data, width, height, depth))
    }
    public override init() {
        super.init(texture: DataArrayTexture())
    }
}

@objc(TSWCompressedTexture)
@MainActor
public final class TSWCompressedTexture: TSWTexture {
    public override init() {
        super.init(texture: CompressedTexture())
    }
}

@objc(TSWVideoTexture)
@MainActor
public final class TSWVideoTexture: TSWTexture {
    public override init() {
        super.init(texture: VideoTexture())
    }
}

@objc(TSWUSDZExporter)
@MainActor
public final class TSWUSDZExporter: NSObject {
    private let exporter = USDZExporter()
    @objc public override init() { super.init() }
    @objc(exportScene:completion:)
    public func export(scene: TSWScene, completion: @escaping (Data?) -> Void) {
        Task { @MainActor in
            completion(try? await exporter.parseAsync(scene.scene))
        }
    }
}
