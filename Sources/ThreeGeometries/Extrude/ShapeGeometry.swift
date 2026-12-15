import CoreGraphics
import Foundation
import ThreeCore
import ThreeCurves
import ThreeMacros
import ThreeMath

/// Creates a one-sided polygonal geometry from one or more path shapes.
///
/// ```js
/// const arcShape = new THREE.Shape()
/// 	.moveTo( 5, 1 )
/// 	.absarc( 1, 1, 4, 0, Math.PI * 2, false );
///
/// const geometry = new THREE.ShapeGeometry( arcShape );
/// const material = new THREE.MeshBasicMaterial( { color: 0x00ff00, side: THREE.DoubleSide } );
/// const mesh = new THREE.Mesh( geometry, material );
/// scene.add( mesh );
/// ```
///
/// ```swift
/// let arcShape = Shape()
/// arcShape.moveTo(5, 1)
/// arcShape.absarc(1, 1, 4, 0, .pi * 2, false)
///
/// let geometry = ShapeGeometry(arcShape)
/// geometry.computeBoundingBox()
/// ```
@MainActor
@ThreeFlag("isShapeGeometry")
public final class ShapeGeometry: BufferGeometry {
    /// The constructor parameters used to generate the geometry.
    @ThreeMemberwiseInit
    public struct Parameters {
        /// The shapes used to generate the geometry.
        @ThreeInit(default: [])
        public var shapes: [Shape]

        /// The number of curve segments per shape.
        @ThreeInit(default: 12)
        public var curveSegments: CGFloat
    }

    /// The constructor parameters used to generate the geometry.
    public var parameters: Parameters

    /// Creates a shape geometry from an array of shapes.
    public convenience init(_ shapes: [Shape]? = nil, _ curveSegments: CGFloat = 12) {
        if let shapes {
            self.init(shapes, curveSegments, arrayInput: true)
        } else {
            self.init(
                [Shape([Vector2(0, 0.5), Vector2(-0.5, -0.5), Vector2(0.5, -0.5)])],
                curveSegments,
                arrayInput: false,
            )
        }
    }

    /// Creates a shape geometry from a single shape.
    public convenience init(_ shape: Shape, _ curveSegments: CGFloat = 12) {
        self.init([shape], curveSegments, arrayInput: false)
    }

    private init(_ resolvedShapes: [Shape], _ curveSegments: CGFloat, arrayInput: Bool) {
        parameters = Parameters(shapes: resolvedShapes, curveSegments: curveSegments)
        super.init()
        type = "ShapeGeometry"

        var indices: [Int] = []
        var vertices: [CGFloat] = []
        var normals: [CGFloat] = []
        var uvs: [CGFloat] = []

        var groupStart = 0
        var groupCount = 0
        let curveSegmentCount = max(0, Int(floor(curveSegments)))

        func addShape(_ shape: Shape) {
            let indexOffset = vertices.count / 3
            let points = shape.extractPoints(curveSegmentCount)

            var shapeVertices = points.shape
            var shapeHoles = points.holes

            if ShapeUtils.isClockWise(shapeVertices) == false {
                shapeVertices.reverse()
            }

            for i in 0..<shapeHoles.count where ShapeUtils.isClockWise(shapeHoles[i]) == true {
                shapeHoles[i].reverse()
            }

            let faces = ShapeUtils.triangulateShape(shapeVertices, shapeHoles)

            for hole in shapeHoles {
                shapeVertices.append(contentsOf: hole)
            }

            for vertex in shapeVertices {
                vertices.append(vertex.x)
                vertices.append(vertex.y)
                vertices.append(0)

                normals.append(0)
                normals.append(0)
                normals.append(1)

                uvs.append(vertex.x)
                uvs.append(vertex.y)
            }

            for face in faces {
                let a = face[0] + indexOffset
                let b = face[1] + indexOffset
                let c = face[2] + indexOffset

                indices.append(a)
                indices.append(b)
                indices.append(c)
                groupCount += 3
            }
        }

        if arrayInput {
            for i in 0..<resolvedShapes.count {
                addShape(resolvedShapes[i])
                addGroup(groupStart, groupCount, i)
                groupStart += groupCount
                groupCount = 0
            }
        } else {
            for shape in resolvedShapes {
                addShape(shape)
            }
        }

        setIndex(indices)
        setAttribute("position", Float32BufferAttribute(vertices, 3))
        setAttribute("normal", Float32BufferAttribute(normals, 3))
        setAttribute("uv", Float32BufferAttribute(uvs, 2))
    }

    @discardableResult
    public override func copy(_ source: BufferGeometry) -> Self {
        super.copy(source)
        if let source = source as? ShapeGeometry {
            parameters = source.parameters
        }
        return self
    }

    public override func clone() -> ShapeGeometry {
        let cloned = ShapeGeometry()
        return cloned.copy(self)
    }

    override var parameterValues: [String: Any]? {
        [
            "shapes": parameters.shapes.map { $0.uuid },
            "curveSegments": parameters.curveSegments,
        ]
    }
}
