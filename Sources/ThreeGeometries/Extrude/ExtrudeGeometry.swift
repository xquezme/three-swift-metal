import CoreGraphics
import Foundation
import ThreeCore
import ThreeCurves
import ThreeMacros
import ThreeMath

/// Creates extruded geometry from a path shape.
///
/// ```js
/// const length = 12, width = 8;
///
/// const shape = new THREE.Shape();
/// shape.moveTo( 0, 0 );
/// shape.lineTo( 0, width );
/// shape.lineTo( length, width );
/// shape.lineTo( length, 0 );
/// shape.lineTo( 0, 0 );
///
/// const geometry = new THREE.ExtrudeGeometry( shape );
/// const material = new THREE.MeshBasicMaterial( { color: 0x00ff00 } );
/// const mesh = new THREE.Mesh( geometry, material );
/// scene.add( mesh );
/// ```
///
/// ```swift
/// let length: CGFloat = 12
/// let width: CGFloat = 8
///
/// let shape = Shape()
/// shape.moveTo(0, 0)
/// shape.lineTo(0, width)
/// shape.lineTo(length, width)
/// shape.lineTo(length, 0)
/// shape.lineTo(0, 0)
///
/// let geometry = ExtrudeGeometry(shape)
/// geometry.computeBoundingBox()
/// ```
@MainActor
@ThreeFlag("isExtrudeGeometry")
open class ExtrudeGeometry: BufferGeometry {
    /// Generates UV coordinates for extruded cap and side faces.
    public protocol UVGenerator {
        /// Returns the UV coordinates for the three vertices of a cap face.
        func generateTopUV(
            _ geometry: BufferGeometry,
            _ vertices: [CGFloat],
            _ indexA: Int,
            _ indexB: Int,
            _ indexC: Int,
        ) -> [Vector2]

        /// Returns the UV coordinates for the four corners of a side-wall face.
        func generateSideWallUV(
            _ geometry: BufferGeometry,
            _ vertices: [CGFloat],
            _ indexA: Int,
            _ indexB: Int,
            _ indexC: Int,
            _ indexD: Int,
        ) -> [Vector2]
    }

    /// The settings used to extrude a shape.
    public struct Options {
        /// The number of curve segments used to sample each shape.
        public var curveSegments: CGFloat

        /// The number of steps along the extrusion depth or path.
        public var steps: CGFloat

        /// The depth to extrude the shape when no extrude path is set.
        public var depth: CGFloat

        /// Whether beveling is enabled.
        public var bevelEnabled: Bool

        /// How deep the bevel extends into the shape.
        public var bevelThickness: CGFloat

        /// How far the bevel extends from the shape outline.
        public var bevelSize: CGFloat

        /// How far from the shape outline the bevel starts.
        public var bevelOffset: CGFloat

        /// The number of bevel layers.
        public var bevelSegments: CGFloat

        /// An optional 3D path along which the shape is extruded.
        public var extrudePath: Curve<Vector3>?

        /// A custom UV generator. When `nil`, `WorldUVGenerator` is used.
        public var UVGenerator: (any UVGenerator)?

        public init(
            curveSegments: CGFloat = 12,
            steps: CGFloat = 1,
            depth: CGFloat = 1,
            bevelEnabled: Bool = true,
            bevelThickness: CGFloat = 0.2,
            bevelSize: CGFloat? = nil,
            bevelOffset: CGFloat = 0,
            bevelSegments: CGFloat = 3,
            extrudePath: Curve<Vector3>? = nil,
            UVGenerator: (any UVGenerator)? = nil,
        ) {
            self.curveSegments = curveSegments
            self.steps = steps
            self.depth = depth
            self.bevelEnabled = bevelEnabled
            self.bevelThickness = bevelThickness
            self.bevelSize = bevelSize ?? (bevelThickness - 0.1)
            self.bevelOffset = bevelOffset
            self.bevelSegments = bevelSegments
            self.extrudePath = extrudePath
            self.UVGenerator = UVGenerator
        }
    }

    /// The constructor parameters used to generate the geometry.
    @ThreeMemberwiseInit
    public struct Parameters {
        /// The shapes used to generate the geometry.
        public var shapes: [Shape]

        /// The extrusion settings used to generate the geometry.
        public var options: Options = Options()
    }

    /// The constructor parameters used to generate the geometry.
    public var parameters: Parameters

    /// Creates an extrude geometry from an array of shapes.
    public init(_ shapes: [Shape]? = nil, _ options: Options = Options()) {
        let resolvedShapes =
            shapes ?? [
                Shape([
                    Vector2(0.5, 0.5),
                    Vector2(-0.5, 0.5),
                    Vector2(-0.5, -0.5),
                    Vector2(0.5, -0.5),
                ])
            ]
        parameters = Parameters(shapes: resolvedShapes, options: options)
        super.init()
        type = "ExtrudeGeometry"

        var verticesArray: [CGFloat] = []
        var uvArray: [CGFloat] = []

        for shape in resolvedShapes {
            addShape(shape, options: options, geometry: self, verticesArray: &verticesArray, uvArray: &uvArray)
        }

        setAttribute("position", Float32BufferAttribute(verticesArray, 3))
        setAttribute("uv", Float32BufferAttribute(uvArray, 2))

        computeVertexNormals()
    }

    /// Creates an extrude geometry from a single shape.
    public convenience init(_ shape: Shape, _ options: Options = Options()) {
        self.init([shape], options)
    }

    @discardableResult
    public override func copy(_ source: BufferGeometry) -> Self {
        super.copy(source)
        if let source = source as? ExtrudeGeometry {
            parameters = source.parameters
        }
        return self
    }

    public override func clone() -> ExtrudeGeometry {
        let cloned = ExtrudeGeometry()
        return cloned.copy(self)
    }

    override var parameterValues: [String: Any]? {
        [
            "shapes": parameters.shapes.map { $0.uuid },
            "options": optionsJSON(parameters.options),
        ]
    }

    private func optionsJSON(_ options: Options) -> [String: Any] {
        var data: [String: Any] = [
            "curveSegments": options.curveSegments,
            "steps": options.steps,
            "depth": options.depth,
            "bevelEnabled": options.bevelEnabled,
            "bevelThickness": options.bevelThickness,
            "bevelSize": options.bevelSize,
            "bevelOffset": options.bevelOffset,
            "bevelSegments": options.bevelSegments,
        ]
        if let extrudePath = options.extrudePath {
            data["extrudePath"] = extrudePath.toJSON()
        }
        return data
    }
}

/// The default UV generator for `ExtrudeGeometry`.
///
/// Top faces use the shape plane coordinates directly. Side walls use the
/// horizontal coordinate along the outline and the extrusion depth.
public struct WorldUVGenerator: ExtrudeGeometry.UVGenerator, Sendable {
    public init() {}

    public func generateTopUV(
        _ geometry: BufferGeometry,
        _ vertices: [CGFloat],
        _ indexA: Int,
        _ indexB: Int,
        _ indexC: Int,
    ) -> [Vector2] {
        let aX = vertices[indexA * 3]
        let aY = vertices[indexA * 3 + 1]
        let bX = vertices[indexB * 3]
        let bY = vertices[indexB * 3 + 1]
        let cX = vertices[indexC * 3]
        let cY = vertices[indexC * 3 + 1]

        return [
            Vector2(aX, aY),
            Vector2(bX, bY),
            Vector2(cX, cY),
        ]
    }

    public func generateSideWallUV(
        _ geometry: BufferGeometry,
        _ vertices: [CGFloat],
        _ indexA: Int,
        _ indexB: Int,
        _ indexC: Int,
        _ indexD: Int,
    ) -> [Vector2] {
        let aX = vertices[indexA * 3]
        let aY = vertices[indexA * 3 + 1]
        let aZ = vertices[indexA * 3 + 2]
        let bX = vertices[indexB * 3]
        let bY = vertices[indexB * 3 + 1]
        let bZ = vertices[indexB * 3 + 2]
        let cX = vertices[indexC * 3]
        let cY = vertices[indexC * 3 + 1]
        let cZ = vertices[indexC * 3 + 2]
        let dX = vertices[indexD * 3]
        let dY = vertices[indexD * 3 + 1]
        let dZ = vertices[indexD * 3 + 2]

        if abs(aY - bY) < abs(aX - bX) {
            return [
                Vector2(aX, 1 - aZ),
                Vector2(bX, 1 - bZ),
                Vector2(cX, 1 - cZ),
                Vector2(dX, 1 - dZ),
            ]
        } else {
            return [
                Vector2(aY, 1 - aZ),
                Vector2(bY, 1 - bZ),
                Vector2(cY, 1 - cZ),
                Vector2(dY, 1 - dZ),
            ]
        }
    }
}

@MainActor
private func addShape(
    _ shape: Shape,
    options: ExtrudeGeometry.Options,
    geometry: BufferGeometry,
    verticesArray: inout [CGFloat],
    uvArray: inout [CGFloat],
) {
    var placeholder: [CGFloat] = []

    let curveSegmentCount = max(0, Int(floor(options.curveSegments)))
    let stepCount = max(0, Int(floor(options.steps)))
    let depth = options.depth

    var bevelEnabled = options.bevelEnabled
    var bevelThickness = options.bevelThickness
    var bevelSize = options.bevelSize
    var bevelOffset = options.bevelOffset
    var bevelSegments = max(0, Int(floor(options.bevelSegments)))

    let uvgen: any ExtrudeGeometry.UVGenerator = options.UVGenerator ?? WorldUVGenerator()

    var extrudePts: [Vector3] = []
    var extrudeByPath = false
    var splineTube: FrenetFrames?

    if let extrudePath = options.extrudePath {
        extrudePts = extrudePath.getSpacedPoints(stepCount)
        extrudeByPath = true
        bevelEnabled = false

        let isClosed = (extrudePath as? CatmullRomCurve3)?.closed ?? false
        splineTube = extrudePath.computeFrenetFrames(stepCount, isClosed)
    }

    if !bevelEnabled {
        bevelSegments = 0
        bevelThickness = 0
        bevelSize = 0
        bevelOffset = 0
    }

    let shapePoints = shape.extractPoints(curveSegmentCount)

    var vertices = shapePoints.shape
    var holes = shapePoints.holes

    let reverse = !ShapeUtils.isClockWise(vertices)

    if reverse {
        vertices.reverse()

        for h in holes.indices where ShapeUtils.isClockWise(holes[h]) {
            holes[h].reverse()
        }
    }

    func mergeOverlappingPoints(_ points: inout [Vector2]) {
        let threshold: CGFloat = 1e-10
        let thresholdSq = threshold * threshold
        guard !points.isEmpty else { return }
        var prevPos = points[0]
        var i = 1
        while i <= points.count {
            let currentIndex = i % points.count
            let currentPos = points[currentIndex]
            let dx = currentPos.x - prevPos.x
            let dy = currentPos.y - prevPos.y
            let distSq = dx * dx + dy * dy

            let scalingFactorSqrt = Swift.max(
                abs(currentPos.x),
                abs(currentPos.y),
                abs(prevPos.x),
                abs(prevPos.y),
            )
            let thresholdSqScaled = thresholdSq * scalingFactorSqrt * scalingFactorSqrt
            if distSq <= thresholdSqScaled {
                points.remove(at: currentIndex)
                i -= 1
            } else {
                prevPos = currentPos
            }
            i += 1
        }
    }

    mergeOverlappingPoints(&vertices)
    for h in holes.indices {
        mergeOverlappingPoints(&holes[h])
    }

    let numHoles = holes.count
    let contour = vertices
    for h in 0..<numHoles {
        vertices.append(contentsOf: holes[h])
    }

    func scalePt2(_ pt: Vector2, _ vec: Vector2, _ size: CGFloat) -> Vector2 {
        var point = pt.clone()
        _ = point.addScaledVector(vec, size)
        return point
    }

    func getBevelVec(_ inPt: Vector2, _ inPrev: Vector2, _ inNext: Vector2) -> Vector2 {
        let vPrevX = inPt.x - inPrev.x
        let vPrevY = inPt.y - inPrev.y
        let vNextX = inNext.x - inPt.x
        let vNextY = inNext.y - inPt.y

        let vPrevLenSq = vPrevX * vPrevX + vPrevY * vPrevY
        let collinear0 = vPrevX * vNextY - vPrevY * vNextX

        var vTransX: CGFloat = 0
        var vTransY: CGFloat = 0
        var shrinkBy: CGFloat = 0

        if abs(collinear0) > CGFloat.ulpOfOne {
            let vPrevLen = sqrt(vPrevLenSq)
            let vNextLen = sqrt(vNextX * vNextX + vNextY * vNextY)

            let ptPrevShiftX = inPrev.x - vPrevY / vPrevLen
            let ptPrevShiftY = inPrev.y + vPrevX / vPrevLen
            let ptNextShiftX = inNext.x - vNextY / vNextLen
            let ptNextShiftY = inNext.y + vNextX / vNextLen

            let sf =
                ((ptNextShiftX - ptPrevShiftX) * vNextY
                    - (ptNextShiftY - ptPrevShiftY) * vNextX)
                / (vPrevX * vNextY - vPrevY * vNextX)

            vTransX = ptPrevShiftX + vPrevX * sf - inPt.x
            vTransY = ptPrevShiftY + vPrevY * sf - inPt.y

            let vTransLenSq = vTransX * vTransX + vTransY * vTransY
            if vTransLenSq <= 2 {
                return Vector2(vTransX, vTransY)
            } else {
                shrinkBy = sqrt(vTransLenSq / 2)
            }
        } else {
            var directionEq = false
            if vPrevX > CGFloat.ulpOfOne {
                if vNextX > CGFloat.ulpOfOne {
                    directionEq = true
                }
            } else if vPrevX < -CGFloat.ulpOfOne {
                if vNextX < -CGFloat.ulpOfOne {
                    directionEq = true
                }
            } else if jsSign(vPrevY) == jsSign(vNextY) {
                directionEq = true
            }

            if directionEq {
                vTransX = -vPrevY
                vTransY = vPrevX
                shrinkBy = sqrt(vPrevLenSq)
            } else {
                vTransX = vPrevX
                vTransY = vPrevY
                shrinkBy = sqrt(vPrevLenSq / 2)
            }
        }

        return Vector2(vTransX / shrinkBy, vTransY / shrinkBy)
    }

    var contourMovements: [Vector2] = []
    if !contour.isEmpty {
        let il = contour.count
        contourMovements = Array(repeating: Vector2(), count: il)
        for i in 0..<il {
            let j = (i + il - 1) % il
            let k = (i + 1) % il
            contourMovements[i] = getBevelVec(contour[i], contour[j], contour[k])
        }
    }

    var holesMovements: [[Vector2]] = []
    var verticesMovements = contourMovements

    for h in 0..<numHoles {
        let ahole = holes[h]
        var oneHoleMovements: [Vector2] = []
        if !ahole.isEmpty {
            let il = ahole.count
            oneHoleMovements = Array(repeating: Vector2(), count: il)
            for i in 0..<il {
                let j = (i + il - 1) % il
                let k = (i + 1) % il
                oneHoleMovements[i] = getBevelVec(ahole[i], ahole[j], ahole[k])
            }
        }
        holesMovements.append(oneHoleMovements)
        verticesMovements.append(contentsOf: oneHoleMovements)
    }

    let vlen = vertices.count

    func v(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) {
        placeholder.append(x)
        placeholder.append(y)
        placeholder.append(z)
    }

    var faces: [[Int]]
    if bevelSegments == 0 {
        faces = ShapeUtils.triangulateShape(contour, holes)
    } else {
        var contractedContourVertices: [Vector2] = []
        var expandedHoleVertices: [[Vector2]] = []

        for b in 0..<bevelSegments {
            let t = CGFloat(b) / CGFloat(bevelSegments)
            let z = bevelThickness * cos(t * .pi / 2)
            let bs = bevelSize * sin(t * .pi / 2) + bevelOffset

            for i in 0..<contour.count {
                let vert = scalePt2(contour[i], contourMovements[i], bs)
                v(vert.x, vert.y, -z)
                if t == 0 { contractedContourVertices.append(vert) }
            }

            for h in 0..<numHoles {
                let ahole = holes[h]
                let oneHoleMovements = holesMovements[h]
                var oneHoleVertices: [Vector2] = []
                for i in 0..<ahole.count {
                    let vert = scalePt2(ahole[i], oneHoleMovements[i], bs)
                    v(vert.x, vert.y, -z)
                    if t == 0 { oneHoleVertices.append(vert) }
                }
                if t == 0 { expandedHoleVertices.append(oneHoleVertices) }
            }
        }

        faces = ShapeUtils.triangulateShape(contractedContourVertices, expandedHoleVertices)
    }

    let bs = bevelSize + bevelOffset

    for i in 0..<vlen {
        let vert = bevelEnabled ? scalePt2(vertices[i], verticesMovements[i], bs) : vertices[i]
        if !extrudeByPath {
            v(vert.x, vert.y, 0)
        } else {
            var normal = splineTube!.normals[0].clone()
            _ = normal.multiplyScalar(vert.x)
            var binormal = splineTube!.binormals[0].clone()
            _ = binormal.multiplyScalar(vert.y)

            var position2 = extrudePts[0].clone()
            _ = position2.add(normal)
            _ = position2.add(binormal)
            v(position2.x, position2.y, position2.z)
        }
    }

    if stepCount > 0 {
        for s in 1...stepCount {
            for i in 0..<vlen {
                let vert = bevelEnabled ? scalePt2(vertices[i], verticesMovements[i], bs) : vertices[i]
                if !extrudeByPath {
                    v(vert.x, vert.y, depth / options.steps * CGFloat(s))
                } else {
                    var normal = splineTube!.normals[s].clone()
                    _ = normal.multiplyScalar(vert.x)
                    var binormal = splineTube!.binormals[s].clone()
                    _ = binormal.multiplyScalar(vert.y)

                    var position2 = extrudePts[s].clone()
                    _ = position2.add(normal)
                    _ = position2.add(binormal)
                    v(position2.x, position2.y, position2.z)
                }
            }
        }
    }

    if bevelSegments > 0 {
        for b in stride(from: bevelSegments - 1, through: 0, by: -1) {
            let t = CGFloat(b) / CGFloat(bevelSegments)
            let z = bevelThickness * cos(t * .pi / 2)
            let bevelShift = bevelSize * sin(t * .pi / 2) + bevelOffset

            for i in 0..<contour.count {
                let vert = scalePt2(contour[i], contourMovements[i], bevelShift)
                v(vert.x, vert.y, depth + z)
            }

            for h in 0..<numHoles {
                let ahole = holes[h]
                let oneHoleMovements = holesMovements[h]
                for i in 0..<ahole.count {
                    let vert = scalePt2(ahole[i], oneHoleMovements[i], bevelShift)
                    if !extrudeByPath {
                        v(vert.x, vert.y, depth + z)
                    } else {
                        v(
                            vert.x,
                            vert.y + extrudePts[stepCount - 1].y,
                            extrudePts[stepCount - 1].x + z,
                        )
                    }
                }
            }
        }
    }

    func addVertex(_ index: Int) {
        verticesArray.append(placeholder[index * 3])
        verticesArray.append(placeholder[index * 3 + 1])
        verticesArray.append(placeholder[index * 3 + 2])
    }

    func addUV(_ vector: Vector2) {
        uvArray.append(vector.x)
        uvArray.append(vector.y)
    }

    func f3(_ a: Int, _ b: Int, _ c: Int) {
        addVertex(a)
        addVertex(b)
        addVertex(c)

        let nextIndex = verticesArray.count / 3
        let uvs = uvgen.generateTopUV(
            geometry,
            verticesArray,
            nextIndex - 3,
            nextIndex - 2,
            nextIndex - 1,
        )
        addUV(uvs[0])
        addUV(uvs[1])
        addUV(uvs[2])
    }

    func f4(_ a: Int, _ b: Int, _ c: Int, _ d: Int) {
        addVertex(a)
        addVertex(b)
        addVertex(d)

        addVertex(b)
        addVertex(c)
        addVertex(d)

        let nextIndex = verticesArray.count / 3
        let uvs = uvgen.generateSideWallUV(
            geometry,
            verticesArray,
            nextIndex - 6,
            nextIndex - 3,
            nextIndex - 2,
            nextIndex - 1,
        )
        addUV(uvs[0])
        addUV(uvs[1])
        addUV(uvs[3])

        addUV(uvs[1])
        addUV(uvs[2])
        addUV(uvs[3])
    }

    func sidewalls(_ contour: [Vector2], _ layeroffset: Int) {
        var i = contour.count
        while i > 0 {
            i -= 1
            let j = i
            var k = i - 1
            if k < 0 { k = contour.count - 1 }

            let sl = stepCount + bevelSegments * 2
            if sl > 0 {
                for s in 0..<sl {
                    let slen1 = vlen * s
                    let slen2 = vlen * (s + 1)

                    let a = layeroffset + j + slen1
                    let b = layeroffset + k + slen1
                    let c = layeroffset + k + slen2
                    let d = layeroffset + j + slen2

                    f4(a, b, c, d)
                }
            }
        }
    }

    func buildLidFaces() {
        let start = verticesArray.count / 3

        if bevelEnabled {
            let bottomOffset = vlen * 0
            for face in faces {
                f3(face[2] + bottomOffset, face[1] + bottomOffset, face[0] + bottomOffset)
            }

            let layer = stepCount + bevelSegments * 2
            let topOffset = vlen * layer
            for face in faces {
                f3(face[0] + topOffset, face[1] + topOffset, face[2] + topOffset)
            }
        } else {
            for face in faces {
                f3(face[2], face[1], face[0])
            }

            let topOffset = vlen * stepCount
            for face in faces {
                f3(face[0] + topOffset, face[1] + topOffset, face[2] + topOffset)
            }
        }

        geometry.addGroup(start, verticesArray.count / 3 - start, 0)
    }

    func buildSideFaces() {
        let start = verticesArray.count / 3
        var layeroffset = 0
        sidewalls(contour, layeroffset)
        layeroffset += contour.count

        for h in 0..<numHoles {
            let ahole = holes[h]
            sidewalls(ahole, layeroffset)
            layeroffset += ahole.count
        }

        geometry.addGroup(start, verticesArray.count / 3 - start, 1)
    }

    buildLidFaces()
    buildSideFaces()
}

private func jsSign(_ value: CGFloat) -> Int {
    value > 0 ? 1 : value < 0 ? -1 : 0
}
