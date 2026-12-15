import CoreGraphics
import ThreeGeometries

@MainActor
extension BufferGeometry {
    /// Creates a box geometry with the given dimensions and segment counts.
    ///
    /// Layer: `ThreeDSL`.
    ///
    /// ```js
    /// const geometry = new THREE.BoxGeometry( 1, 1, 1 );
    /// ```
    ///
    /// ```swift
    /// let geometry = BufferGeometry.box(width: 1, height: 1, depth: 1)
    /// ```
    public static func box(
        width: CGFloat = 1,
        height: CGFloat = 1,
        depth: CGFloat = 1,
        widthSegments: CGFloat = 1,
        heightSegments: CGFloat = 1,
        depthSegments: CGFloat = 1,
    ) -> BoxGeometry {
        BoxGeometry(width, height, depth, widthSegments, heightSegments, depthSegments)
    }

    /// Creates a box geometry from positional dimensions and segment counts.
    ///
    /// Layer: `ThreeDSL`.
    public static func box(
        _ width: CGFloat,
        _ height: CGFloat,
        _ depth: CGFloat,
        _ widthSegments: CGFloat = 1,
        _ heightSegments: CGFloat = 1,
        _ depthSegments: CGFloat = 1,
    ) -> BoxGeometry {
        BoxGeometry(width, height, depth, widthSegments, heightSegments, depthSegments)
    }

    /// Creates a plane geometry with the given dimensions and segment counts.
    ///
    /// Layer: `ThreeDSL`.
    public static func plane(
        width: CGFloat = 1,
        height: CGFloat = 1,
        widthSegments: CGFloat = 1,
        heightSegments: CGFloat = 1,
    ) -> PlaneGeometry {
        PlaneGeometry(width, height, widthSegments, heightSegments)
    }

    /// Creates a sphere geometry with the given radius and segments.
    ///
    /// Layer: `ThreeDSL`.
    public static func sphere(
        radius: CGFloat = 1,
        widthSegments: CGFloat = 32,
        heightSegments: CGFloat = 16,
        phiStart: CGFloat = 0,
        phiLength: CGFloat = .pi * 2,
        thetaStart: CGFloat = 0,
        thetaLength: CGFloat = .pi,
    ) -> SphereGeometry {
        SphereGeometry(radius, widthSegments, heightSegments, phiStart, phiLength, thetaStart, thetaLength)
    }

    /// Creates a circle geometry with the given radius and segments.
    ///
    /// Layer: `ThreeDSL`.
    public static func circle(
        radius: CGFloat = 1,
        segments: CGFloat = 32,
        thetaStart: CGFloat = 0,
        thetaLength: CGFloat = .pi * 2,
    ) -> CircleGeometry {
        CircleGeometry(radius, segments, thetaStart, thetaLength)
    }

    /// Creates a ring geometry with the given radii and segment counts.
    ///
    /// Layer: `ThreeDSL`.
    public static func ring(
        innerRadius: CGFloat = 0.5,
        outerRadius: CGFloat = 1,
        thetaSegments: CGFloat = 32,
        phiSegments: CGFloat = 1,
        thetaStart: CGFloat = 0,
        thetaLength: CGFloat = .pi * 2,
    ) -> RingGeometry {
        RingGeometry(innerRadius, outerRadius, thetaSegments, phiSegments, thetaStart, thetaLength)
    }

    /// Creates a cylinder geometry with the given dimensions and segments.
    ///
    /// Layer: `ThreeDSL`.
    public static func cylinder(
        radiusTop: CGFloat = 1,
        radiusBottom: CGFloat = 1,
        height: CGFloat = 1,
        radialSegments: CGFloat = 32,
        heightSegments: CGFloat = 1,
        openEnded: Bool = false,
        thetaStart: CGFloat = 0,
        thetaLength: CGFloat = .pi * 2,
    ) -> CylinderGeometry {
        CylinderGeometry(
            radiusTop,
            radiusBottom,
            height,
            radialSegments,
            heightSegments,
            openEnded,
            thetaStart,
            thetaLength,
        )
    }

    /// Creates a cone geometry with the given dimensions and segments.
    ///
    /// Layer: `ThreeDSL`.
    public static func cone(
        radius: CGFloat = 1,
        height: CGFloat = 1,
        radialSegments: CGFloat = 32,
        heightSegments: CGFloat = 1,
        openEnded: Bool = false,
        thetaStart: CGFloat = 0,
        thetaLength: CGFloat = .pi * 2,
    ) -> ConeGeometry {
        ConeGeometry(radius, height, radialSegments, heightSegments, openEnded, thetaStart, thetaLength)
    }

    /// Creates a capsule geometry with the given dimensions and segments.
    ///
    /// Layer: `ThreeDSL`.
    public static func capsule(
        radius: CGFloat = 1,
        height: CGFloat = 1,
        capSegments: CGFloat = 4,
        radialSegments: CGFloat = 8,
        heightSegments: CGFloat = 1,
    ) -> CapsuleGeometry {
        CapsuleGeometry(radius, height, capSegments, radialSegments, heightSegments)
    }

    /// Creates a torus geometry with the given radii and segments.
    ///
    /// Layer: `ThreeDSL`.
    public static func torus(
        radius: CGFloat = 1,
        tube: CGFloat = 0.4,
        radialSegments: CGFloat = 12,
        tubularSegments: CGFloat = 48,
        arc: CGFloat = .pi * 2,
        thetaStart: CGFloat = 0,
        thetaLength: CGFloat = .pi * 2,
    ) -> TorusGeometry {
        TorusGeometry(radius, tube, radialSegments, tubularSegments, arc, thetaStart, thetaLength)
    }

    /// Creates a torus knot geometry with the given radii and curve parameters.
    ///
    /// Layer: `ThreeDSL`.
    public static func torusKnot(
        radius: CGFloat = 1,
        tube: CGFloat = 0.4,
        tubularSegments: CGFloat = 64,
        radialSegments: CGFloat = 8,
        p: CGFloat = 2,
        q: CGFloat = 3,
    ) -> TorusKnotGeometry {
        TorusKnotGeometry(radius, tube, tubularSegments, radialSegments, p, q)
    }

    /// Creates an icosahedron geometry with the given radius and detail level.
    ///
    /// Layer: `ThreeDSL`.
    public static func icosahedron(radius: CGFloat = 1, detail: Int = 0) -> IcosahedronGeometry {
        IcosahedronGeometry(radius, detail)
    }

    /// Creates an octahedron geometry with the given radius and detail level.
    ///
    /// Layer: `ThreeDSL`.
    public static func octahedron(radius: CGFloat = 1, detail: Int = 0) -> OctahedronGeometry {
        OctahedronGeometry(radius, detail)
    }

    /// Creates a tetrahedron geometry with the given radius and detail level.
    ///
    /// Layer: `ThreeDSL`.
    public static func tetrahedron(radius: CGFloat = 1, detail: Int = 0) -> TetrahedronGeometry {
        TetrahedronGeometry(radius, detail)
    }

    /// Creates a dodecahedron geometry with the given radius and detail level.
    ///
    /// Layer: `ThreeDSL`.
    public static func dodecahedron(radius: CGFloat = 1, detail: Int = 0) -> DodecahedronGeometry {
        DodecahedronGeometry(radius, detail)
    }

    /// Creates an empty buffer geometry.
    ///
    /// Layer: `ThreeDSL`.
    public static func bufferGeometry() -> BufferGeometry {
        BufferGeometry()
    }
}
