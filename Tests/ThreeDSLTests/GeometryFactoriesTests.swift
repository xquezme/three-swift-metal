import Testing
import ThreeCore
import ThreeDSL
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("ThreeDSL geometry factories")
struct GeometryFactoriesTests {
    @Test("Factory defaults match geometry class defaults")
    func factoryDefaults() {
        let box = BufferGeometry.box()
        #expect(box.parameters == BoxGeometry().parameters)
        #expect(box.parameters == BoxGeometry.Parameters())
        #expect(box.parameters.width == 1)
        #expect(box.parameters.height == 1)
        #expect(box.parameters.depth == 1)

        let boxBase: BufferGeometry = BufferGeometry.box()
        #expect(boxBase is BoxGeometry)

        let plane = BufferGeometry.plane()
        #expect(plane.parameters == PlaneGeometry().parameters)
        let planeBase: BufferGeometry = BufferGeometry.plane()
        #expect(planeBase is PlaneGeometry)

        let sphere = BufferGeometry.sphere()
        #expect(sphere.parameters == SphereGeometry().parameters)
        #expect(sphere.parameters.radius == 1)
        #expect(sphere.parameters.widthSegments == 32)
        #expect(sphere.parameters.heightSegments == 16)
        let sphereBase: BufferGeometry = BufferGeometry.sphere()
        #expect(sphereBase is SphereGeometry)

        let circle = BufferGeometry.circle()
        #expect(circle.parameters == CircleGeometry().parameters)
        let circleBase: BufferGeometry = BufferGeometry.circle()
        #expect(circleBase is CircleGeometry)

        let ring = BufferGeometry.ring()
        #expect(ring.parameters == RingGeometry().parameters)
        let ringBase: BufferGeometry = BufferGeometry.ring()
        #expect(ringBase is RingGeometry)

        let cylinder = BufferGeometry.cylinder()
        #expect(cylinder.parameters == CylinderGeometry().parameters)
        let cylinderBase: BufferGeometry = BufferGeometry.cylinder()
        #expect(cylinderBase is CylinderGeometry)

        let cone = BufferGeometry.cone()
        #expect(cone.parameters == ConeGeometry().parameters)
        let coneBase: BufferGeometry = BufferGeometry.cone()
        #expect(coneBase is ConeGeometry)

        let capsule = BufferGeometry.capsule()
        #expect(capsule.parameters == CapsuleGeometry().parameters)
        let capsuleBase: BufferGeometry = BufferGeometry.capsule()
        #expect(capsuleBase is CapsuleGeometry)

        let torus = BufferGeometry.torus()
        #expect(torus.parameters == TorusGeometry().parameters)
        let torusBase: BufferGeometry = BufferGeometry.torus()
        #expect(torusBase is TorusGeometry)

        let torusKnot = BufferGeometry.torusKnot()
        #expect(torusKnot.parameters == TorusKnotGeometry().parameters)
        let torusKnotBase: BufferGeometry = BufferGeometry.torusKnot()
        #expect(torusKnotBase is TorusKnotGeometry)

        let icosahedron = BufferGeometry.icosahedron()
        #expect(icosahedron.parameters == IcosahedronGeometry().parameters)
        let icosahedronBase: BufferGeometry = BufferGeometry.icosahedron()
        #expect(icosahedronBase is IcosahedronGeometry)

        let octahedron = BufferGeometry.octahedron()
        #expect(octahedron.parameters == OctahedronGeometry().parameters)
        let octahedronBase: BufferGeometry = BufferGeometry.octahedron()
        #expect(octahedronBase is OctahedronGeometry)

        let tetrahedron = BufferGeometry.tetrahedron()
        #expect(tetrahedron.parameters == TetrahedronGeometry().parameters)
        let tetrahedronBase: BufferGeometry = BufferGeometry.tetrahedron()
        #expect(tetrahedronBase is TetrahedronGeometry)

        let dodecahedron = BufferGeometry.dodecahedron()
        #expect(dodecahedron.parameters == DodecahedronGeometry().parameters)
        let dodecahedronBase: BufferGeometry = BufferGeometry.dodecahedron()
        #expect(dodecahedronBase is DodecahedronGeometry)

        let empty = BufferGeometry.bufferGeometry()
        #expect(type(of: empty) == BufferGeometry.self)
        #expect(empty.type == "BufferGeometry")
        #expect(empty.attributes.isEmpty)
    }

    @Test("Factory arguments are forwarded to geometry initializers")
    func factoryArguments() {
        let box = BufferGeometry.box(
            width: 2,
            height: 3,
            depth: 4,
            widthSegments: 2,
            heightSegments: 3,
            depthSegments: 4,
        )
        #expect(box.type == "BoxGeometry")
        #expect(box.parameters == BoxGeometry(2, 3, 4, 2, 3, 4).parameters)

        let positionalBox = BufferGeometry.box(2, 3, 4, 2, 3, 4)
        #expect(positionalBox.parameters == BoxGeometry(2, 3, 4, 2, 3, 4).parameters)
        #expect(positionalBox.parameters == box.parameters)

        let plane = BufferGeometry.plane(width: 2.5, height: 1.5, widthSegments: 4, heightSegments: 2)
        #expect(plane.parameters == PlaneGeometry(2.5, 1.5, 4, 2).parameters)

        let sphere = BufferGeometry.sphere(
            radius: 2,
            widthSegments: 8,
            heightSegments: 4,
            phiStart: 0.5,
            phiLength: 2,
            thetaStart: 0.25,
            thetaLength: 1.5,
        )
        #expect(sphere.type == "SphereGeometry")
        #expect(sphere.parameters == SphereGeometry(2, 8, 4, 0.5, 2, 0.25, 1.5).parameters)

        let circle = BufferGeometry.circle(radius: 3, segments: 12, thetaStart: 0.5, thetaLength: 2)
        #expect(circle.parameters == CircleGeometry(3, 12, 0.5, 2).parameters)

        let ring = BufferGeometry.ring(
            innerRadius: 1,
            outerRadius: 3,
            thetaSegments: 16,
            phiSegments: 2,
            thetaStart: 0.25,
            thetaLength: 3,
        )
        #expect(ring.parameters == RingGeometry(1, 3, 16, 2, 0.25, 3).parameters)

        let cylinder = BufferGeometry.cylinder(
            radiusTop: 2,
            radiusBottom: 3,
            height: 5,
            radialSegments: 12,
            heightSegments: 2,
            openEnded: true,
            thetaStart: 0.5,
            thetaLength: 2.5,
        )
        #expect(cylinder.type == "CylinderGeometry")
        #expect(cylinder.parameters == CylinderGeometry(2, 3, 5, 12, 2, true, 0.5, 2.5).parameters)

        let cone = BufferGeometry.cone(
            radius: 2,
            height: 5,
            radialSegments: 12,
            heightSegments: 3,
            openEnded: true,
            thetaStart: 0.25,
            thetaLength: 1.5,
        )
        #expect(cone.type == "ConeGeometry")
        #expect(cone.parameters == ConeGeometry(2, 5, 12, 3, true, 0.25, 1.5).parameters)

        let capsule = BufferGeometry.capsule(
            radius: 1.5,
            height: 3,
            capSegments: 2,
            radialSegments: 12,
            heightSegments: 2,
        )
        #expect(capsule.parameters == CapsuleGeometry(1.5, 3, 2, 12, 2).parameters)

        let torus = BufferGeometry.torus(
            radius: 2,
            tube: 0.25,
            radialSegments: 8,
            tubularSegments: 24,
            arc: 3,
            thetaStart: 0.5,
            thetaLength: 2,
        )
        #expect(torus.parameters == TorusGeometry(2, 0.25, 8, 24, 3, 0.5, 2).parameters)

        let torusKnot = BufferGeometry.torusKnot(
            radius: 2,
            tube: 0.5,
            tubularSegments: 32,
            radialSegments: 4,
            p: 3,
            q: 5,
        )
        #expect(torusKnot.parameters == TorusKnotGeometry(2, 0.5, 32, 4, 3, 5).parameters)

        let icosahedron = BufferGeometry.icosahedron(radius: 2, detail: 1)
        #expect(icosahedron.parameters == IcosahedronGeometry(2, 1).parameters)

        let octahedron = BufferGeometry.octahedron(radius: 2, detail: 1)
        #expect(octahedron.parameters == OctahedronGeometry(2, 1).parameters)

        let tetrahedron = BufferGeometry.tetrahedron(radius: 2, detail: 1)
        #expect(tetrahedron.parameters == TetrahedronGeometry(2, 1).parameters)

        let dodecahedron = BufferGeometry.dodecahedron(radius: 2, detail: 1)
        #expect(dodecahedron.parameters == DodecahedronGeometry(2, 1).parameters)
    }

    @Test("Mesh geometry leading-dot factory builds concrete geometry")
    func meshGeometryFactory() {
        let mesh = Mesh(geometry: .box(width: 2, height: 3, depth: 4), material: .basic())
        #expect(type(of: mesh.geometry) == BoxGeometry.self)
        #expect((mesh.geometry as? BoxGeometry)?.parameters == BoxGeometry(2, 3, 4).parameters)
        #expect(mesh.type == "Mesh")
    }
}
