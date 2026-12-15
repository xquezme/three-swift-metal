import CoreGraphics
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// A helper that visualizes the frustum of a camera using line segments.
///
/// `CameraHelper` must be a child of the scene. When the camera is transformed
/// or its projection matrix changes, call `update()`.
///
/// ```js
/// const camera = new THREE.PerspectiveCamera( 75, window.innerWidth / window.innerHeight, 0.1, 1000 );
/// const helper = new THREE.CameraHelper( camera );
/// scene.add( helper );
/// ```
///
/// ```swift
/// let camera = PerspectiveCamera(75, 16 / 9, 0.1, 1000)
/// let helper = CameraHelper(camera)
/// scene.add(helper)
/// ```
@MainActor
@ThreeFlag("isCameraHelper")
open class CameraHelper: LineSegments {
    /// The camera being visualized.
    public var camera: Camera

    /// The points used to visualize the camera, keyed by point name.
    public var pointMap: [String: [Int]]

    public required init() {
        camera = Camera()
        pointMap = [:]
        super.init()
        configure(camera: Camera())
    }

    /// Creates a camera helper for the given camera.
    public convenience init(_ camera: Camera) {
        self.init()
        configure(camera: camera)
    }

    private func configure(camera: Camera) {
        type = "CameraHelper"
        var vertices: [CGFloat] = []
        var colors: [CGFloat] = []
        var map: [String: [Int]] = [:]

        func addPoint(_ id: String) {
            vertices.append(contentsOf: [0, 0, 0])
            colors.append(contentsOf: [0, 0, 0])
            var points = map[id] ?? []
            points.append(vertices.count / 3 - 1)
            map[id] = points
        }

        func addLine(_ a: String, _ b: String) {
            addPoint(a)
            addPoint(b)
        }

        addLine("n1", "n2")
        addLine("n2", "n4")
        addLine("n4", "n3")
        addLine("n3", "n1")

        addLine("f1", "f2")
        addLine("f2", "f4")
        addLine("f4", "f3")
        addLine("f3", "f1")

        addLine("n1", "f1")
        addLine("n2", "f2")
        addLine("n3", "f3")
        addLine("n4", "f4")

        addLine("p", "n1")
        addLine("p", "n2")
        addLine("p", "n3")
        addLine("p", "n4")

        addLine("u1", "u2")
        addLine("u2", "u3")
        addLine("u3", "u1")

        addLine("c", "t")
        addLine("p", "c")

        addLine("cn1", "cn2")
        addLine("cn3", "cn4")

        addLine("cf1", "cf2")
        addLine("cf3", "cf4")

        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(vertices, 3))
        geometry.setAttribute("color", Float32BufferAttribute(colors, 3))
        self.geometry = geometry
        material = LineBasicMaterial(
            parameters: .init(vertexColors: true, toneMapped: false, color: 0xffffff)
        )

        self.camera = camera
        if let perspective = camera as? PerspectiveCamera {
            perspective.updateProjectionMatrix()
        } else if let orthographic = camera as? OrthographicCamera {
            orthographic.updateProjectionMatrix()
        }
        matrix.copy(camera.matrixWorld)
        matrixAutoUpdate = false
        pointMap = map
        update()
        setColors(
            Color(0xffaa00),
            Color(0xff0000),
            Color(0x00aaff),
            Color(0xffffff),
            Color(0x333333),
        )
    }

    /// Defines the colors of the frustum, cone, up, target, and cross lines.
    @discardableResult
    public func setColors(
        _ frustum: Color,
        _ cone: Color,
        _ up: Color,
        _ target: Color,
        _ cross: Color,
    ) -> Self {
        guard let colorAttribute = geometry.attributes["color"] as? BufferAttribute else {
            return self
        }
        func setRange(_ range: ClosedRange<Int>, _ color: Color) {
            for index in range {
                colorAttribute.setXYZ(index, color.r, color.g, color.b)
            }
        }
        setRange(0...23, frustum)
        setRange(24...31, cone)
        setRange(32...37, up)
        setRange(38...39, target)
        setRange(40...49, cross)
        colorAttribute.needsUpdate = true
        return self
    }

    /// Updates the helper based on the projection matrix of the camera.
    public func update() {
        let geometry = self.geometry
        let w: CGFloat = 1
        let h: CGFloat = 1

        let nearZ: CGFloat
        let farZ: CGFloat
        if camera.reversedDepth {
            nearZ = 1
            farZ = 0
        } else if camera.coordinateSystem == WebGLCoordinateSystem {
            nearZ = -1
            farZ = 1
        } else {
            nearZ = 0
            farZ = 1
        }

        matrix.copy(camera.matrixWorld)

        let scratch = Camera()
        scratch.projectionMatrixInverse.copy(camera.projectionMatrixInverse)

        setPoint("c", geometry, scratch, 0, 0, nearZ)
        setPoint("t", geometry, scratch, 0, 0, farZ)

        setPoint("n1", geometry, scratch, -w, -h, nearZ)
        setPoint("n2", geometry, scratch, w, -h, nearZ)
        setPoint("n3", geometry, scratch, -w, h, nearZ)
        setPoint("n4", geometry, scratch, w, h, nearZ)

        setPoint("f1", geometry, scratch, -w, -h, farZ)
        setPoint("f2", geometry, scratch, w, -h, farZ)
        setPoint("f3", geometry, scratch, -w, h, farZ)
        setPoint("f4", geometry, scratch, w, h, farZ)

        setPoint("u1", geometry, scratch, w * 0.7, h * 1.1, nearZ)
        setPoint("u2", geometry, scratch, -w * 0.7, h * 1.1, nearZ)
        setPoint("u3", geometry, scratch, 0, h * 2, nearZ)

        setPoint("cf1", geometry, scratch, -w, 0, farZ)
        setPoint("cf2", geometry, scratch, w, 0, farZ)
        setPoint("cf3", geometry, scratch, 0, -h, farZ)
        setPoint("cf4", geometry, scratch, 0, h, farZ)

        setPoint("cn1", geometry, scratch, -w, 0, nearZ)
        setPoint("cn2", geometry, scratch, w, 0, nearZ)
        setPoint("cn3", geometry, scratch, 0, -h, nearZ)
        setPoint("cn4", geometry, scratch, 0, h, nearZ)

        if let position = geometry.attributes["position"] as? BufferAttribute {
            position.needsUpdate = true
        }
    }

    private func setPoint(
        _ point: String,
        _ geometry: BufferGeometry,
        _ camera: Camera,
        _ x: CGFloat,
        _ y: CGFloat,
        _ z: CGFloat,
    ) {
        var vector = Vector3(x, y, z)
        vector.unproject(camera)
        guard let points = pointMap[point],
            let position = geometry.attributes["position"] as? BufferAttribute
        else { return }
        for index in points {
            position.setXYZ(index, vector.x, vector.y, vector.z)
        }
    }

    open override func updateMatrixWorld(_ force: Bool = false) {
        matrix.copy(camera.matrixWorld)
        super.updateMatrixWorld(force)
    }

    /// Frees the GPU-related resources allocated by this instance.
    open override func dispose() {
        super.dispose()
        geometry.dispose()
        material.dispose()
    }
}
