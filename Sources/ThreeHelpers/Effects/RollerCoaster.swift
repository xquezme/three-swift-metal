import CoreGraphics
import Foundation
import ThreeCore
import ThreeCurves
import ThreeGeometries
import ThreeMacros
import ThreeMath
import ThreeObjects

/// Procedural roller coaster track geometry.
///
/// ```js
/// const geometry = new RollerCoasterGeometry( curve, divisions );
/// ```
///
/// ```swift
/// let geometry = RollerCoasterGeometry(curve, divisions)
/// ```
@MainActor
@ThreeFlag("isRollerCoasterGeometry")
public final class RollerCoasterGeometry: BufferGeometry {
    public init(_ curve: Curve<Vector3>, _ divisions: Int) {
        super.init()
        type = "RollerCoasterGeometry"
        var vertices: [CGFloat] = []
        var normals: [CGFloat] = []
        var colors: [CGFloat] = []
        let color1: [CGFloat] = [1, 1, 1]
        let color2: [CGFloat] = [1, 1, 0]
        var up = Vector3(0, 1, 0)
        var forward = Vector3()
        var right = Vector3()
        var quaternion = Quaternion()
        var prevQuaternion = Quaternion()
        prevQuaternion.setFromAxisAngle(up, CGFloat.pi / 2)
        var point = Vector3()
        var prevPoint = Vector3()
        prevPoint.copy(curve.getPointAt(0))
        let step = [
            Vector3(-0.225, 0, 0),
            Vector3(0, -0.050, 0),
            Vector3(0, -0.175, 0),
            Vector3(0, -0.050, 0),
            Vector3(0.225, 0, 0),
            Vector3(0, -0.175, 0),
        ]
        var tube1: [Vector3] = []
        for i in 0..<5 {
            let angle = CGFloat(i) / 5 * 2 * CGFloat.pi
            tube1.append(Vector3(sin(angle) * 0.06, cos(angle) * 0.06, 0))
        }
        var tube2: [Vector3] = []
        for i in 0..<6 {
            let angle = CGFloat(i) / 6 * 2 * CGFloat.pi
            tube2.append(Vector3(sin(angle) * 0.025, cos(angle) * 0.025, 0))
        }
        var vector = Vector3()
        var normal = Vector3()

        func drawShape(_ shape: [Vector3], _ color: [CGFloat]) {
            normal.set(0, 0, -1)
            normal.applyQuaternion(quaternion)
            for shapePoint in shape {
                vector.copy(shapePoint)
                vector.applyQuaternion(quaternion)
                vector.add(point)
                vertices.append(contentsOf: [vector.x, vector.y, vector.z])
                normals.append(contentsOf: [normal.x, normal.y, normal.z])
                colors.append(contentsOf: color)
            }
            normal.set(0, 0, 1)
            normal.applyQuaternion(quaternion)
            for shapePoint in shape.reversed() {
                vector.copy(shapePoint)
                vector.applyQuaternion(quaternion)
                vector.add(point)
                vertices.append(contentsOf: [vector.x, vector.y, vector.z])
                normals.append(contentsOf: [normal.x, normal.y, normal.z])
                colors.append(contentsOf: color)
            }
        }

        func extrudeShape(_ shape: [Vector3], _ offset: Vector3, _ color: [CGFloat]) {
            let count = shape.count
            for j in 0..<count {
                let point1 = shape[j]
                let point2 = shape[(j + 1) % count]
                var vector1 = point1.clone()
                vector1.add(offset)
                vector1.applyQuaternion(quaternion)
                vector1.add(point)
                var vector2 = point2.clone()
                vector2.add(offset)
                vector2.applyQuaternion(quaternion)
                vector2.add(point)
                var vector3 = point2.clone()
                vector3.add(offset)
                vector3.applyQuaternion(prevQuaternion)
                vector3.add(prevPoint)
                var vector4 = point1.clone()
                vector4.add(offset)
                vector4.applyQuaternion(prevQuaternion)
                vector4.add(prevPoint)
                vertices.append(contentsOf: [vector1.x, vector1.y, vector1.z])
                vertices.append(contentsOf: [vector2.x, vector2.y, vector2.z])
                vertices.append(contentsOf: [vector4.x, vector4.y, vector4.z])
                vertices.append(contentsOf: [vector2.x, vector2.y, vector2.z])
                vertices.append(contentsOf: [vector3.x, vector3.y, vector3.z])
                vertices.append(contentsOf: [vector4.x, vector4.y, vector4.z])
                var normal1 = point1.clone()
                normal1.applyQuaternion(quaternion)
                normal1.normalize()
                var normal2 = point2.clone()
                normal2.applyQuaternion(quaternion)
                normal2.normalize()
                var normal3 = point2.clone()
                normal3.applyQuaternion(prevQuaternion)
                normal3.normalize()
                var normal4 = point1.clone()
                normal4.applyQuaternion(prevQuaternion)
                normal4.normalize()
                normals.append(contentsOf: [
                    normal1.x, normal1.y, normal1.z,
                    normal2.x, normal2.y, normal2.z,
                    normal4.x, normal4.y, normal4.z,
                    normal2.x, normal2.y, normal2.z,
                    normal3.x, normal3.y, normal3.z,
                    normal4.x, normal4.y, normal4.z,
                ])
                for _ in 0..<6 { colors.append(contentsOf: color) }
            }
        }

        var sample1 = Vector3()
        var sample2 = Vector3()
        var rollQuaternion = Quaternion()
        if divisions >= 1 {
            for i in 1...divisions {
                point.copy(curve.getPointAt(CGFloat(i) / CGFloat(divisions)))
                up.set(0, 1, 0)
                forward.subVectors(point, prevPoint)
                forward.normalize()
                right.crossVectors(up, forward)
                right.normalize()
                up.crossVectors(forward, right)
                let angle = atan2(forward.x, forward.z)
                quaternion.setFromAxisAngle(up, angle)
                let bankDelta: CGFloat = 0.01
                let t = CGFloat(i) / CGFloat(divisions)
                sample1.copy(
                    curve.getTangentAt(
                        ((t - bankDelta).truncatingRemainder(dividingBy: 1) + 1).truncatingRemainder(dividingBy: 1)
                    )
                )
                sample2.copy(curve.getTangentAt((t + bankDelta).truncatingRemainder(dividingBy: 1)))
                var headingChange = atan2(sample2.x, sample2.z) - atan2(sample1.x, sample1.z)
                if headingChange > CGFloat.pi { headingChange -= CGFloat.pi * 2 }
                if headingChange < -CGFloat.pi { headingChange += CGFloat.pi * 2 }
                rollQuaternion.setFromAxisAngle(forward, -atan(headingChange * 8) * 0.5)
                quaternion.premultiply(rollQuaternion)
                if i % 2 == 0 {
                    drawShape(step, color2)
                }
                extrudeShape(tube1, Vector3(0, -0.125, 0), color2)
                extrudeShape(tube2, Vector3(0.2, 0, 0), color1)
                extrudeShape(tube2, Vector3(-0.2, 0, 0), color1)
                prevPoint.copy(point)
                prevQuaternion.copy(quaternion)
            }
        }
        setAttribute("position", Float32BufferAttribute(vertices, 3))
        setAttribute("normal", Float32BufferAttribute(normals, 3))
        setAttribute("color", Float32BufferAttribute(colors, 3))
    }
}

/// Procedural roller coaster support lifter geometry.
///
/// ```js
/// const geometry = new RollerCoasterLiftersGeometry( curve, divisions );
/// ```
///
/// ```swift
/// let geometry = RollerCoasterLiftersGeometry(curve, divisions)
/// ```
@MainActor
@ThreeFlag("isRollerCoasterLiftersGeometry")
public final class RollerCoasterLiftersGeometry: BufferGeometry {
    public init(_ curve: Curve<Vector3>, _ divisions: Int) {
        super.init()
        type = "RollerCoasterLiftersGeometry"
        var vertices: [CGFloat] = []
        var normals: [CGFloat] = []
        var quaternion = Quaternion()
        let up = Vector3(0, 1, 0)
        var point = Vector3()
        var tangent = Vector3()
        let tube1 = [Vector3(0, 0.05, -0.05), Vector3(0, 0.05, 0.05), Vector3(0, -0.05, 0)]
        let tube2 = [Vector3(-0.05, 0, 0.05), Vector3(-0.05, 0, -0.05), Vector3(0.05, 0, 0)]
        let tube3 = [Vector3(0.05, 0, -0.05), Vector3(0.05, 0, 0.05), Vector3(-0.05, 0, 0)]

        func extrudeShape(_ shape: [Vector3], _ fromPoint: Vector3, _ toPoint: Vector3) {
            let count = shape.count
            for j in 0..<count {
                let point1 = shape[j]
                let point2 = shape[(j + 1) % count]
                var vector1 = point1.clone()
                vector1.applyQuaternion(quaternion)
                vector1.add(fromPoint)
                var vector2 = point2.clone()
                vector2.applyQuaternion(quaternion)
                vector2.add(fromPoint)
                var vector3 = point2.clone()
                vector3.applyQuaternion(quaternion)
                vector3.add(toPoint)
                var vector4 = point1.clone()
                vector4.applyQuaternion(quaternion)
                vector4.add(toPoint)
                vertices.append(contentsOf: [vector1.x, vector1.y, vector1.z])
                vertices.append(contentsOf: [vector2.x, vector2.y, vector2.z])
                vertices.append(contentsOf: [vector4.x, vector4.y, vector4.z])
                vertices.append(contentsOf: [vector2.x, vector2.y, vector2.z])
                vertices.append(contentsOf: [vector3.x, vector3.y, vector3.z])
                vertices.append(contentsOf: [vector4.x, vector4.y, vector4.z])
                var normal1 = point1.clone()
                normal1.applyQuaternion(quaternion)
                normal1.normalize()
                var normal2 = point2.clone()
                normal2.applyQuaternion(quaternion)
                normal2.normalize()
                var normal3 = point2.clone()
                normal3.applyQuaternion(quaternion)
                normal3.normalize()
                var normal4 = point1.clone()
                normal4.applyQuaternion(quaternion)
                normal4.normalize()
                normals.append(contentsOf: [
                    normal1.x, normal1.y, normal1.z,
                    normal2.x, normal2.y, normal2.z,
                    normal4.x, normal4.y, normal4.z,
                    normal2.x, normal2.y, normal2.z,
                    normal3.x, normal3.y, normal3.z,
                    normal4.x, normal4.y, normal4.z,
                ])
            }
        }

        var sample1 = Vector3()
        var sample2 = Vector3()
        var bankedQuaternion = Quaternion()
        var rollQuaternion = Quaternion()
        var fromPoint = Vector3()
        var toPoint = Vector3()
        if divisions >= 1 {
            for i in 1...divisions {
                point.copy(curve.getPointAt(CGFloat(i) / CGFloat(divisions)))
                tangent.copy(curve.getTangentAt(CGFloat(i) / CGFloat(divisions)))
                let angle = atan2(tangent.x, tangent.z)
                quaternion.setFromAxisAngle(up, angle)
                let bankDelta: CGFloat = 0.01
                let t = CGFloat(i) / CGFloat(divisions)
                sample1.copy(
                    curve.getTangentAt(
                        ((t - bankDelta).truncatingRemainder(dividingBy: 1) + 1).truncatingRemainder(dividingBy: 1)
                    )
                )
                sample2.copy(curve.getTangentAt((t + bankDelta).truncatingRemainder(dividingBy: 1)))
                var headingChange = atan2(sample2.x, sample2.z) - atan2(sample1.x, sample1.z)
                if headingChange > CGFloat.pi { headingChange -= CGFloat.pi * 2 }
                if headingChange < -CGFloat.pi { headingChange += CGFloat.pi * 2 }
                bankedQuaternion.copy(quaternion)
                rollQuaternion.setFromAxisAngle(tangent, -atan(headingChange * 8) * 0.5)
                bankedQuaternion.premultiply(rollQuaternion)
                if point.y > 10 {
                    fromPoint.set(-0.75, -0.35, 0)
                    fromPoint.applyQuaternion(quaternion)
                    fromPoint.add(point)
                    toPoint.set(0.75, -0.35, 0)
                    toPoint.applyQuaternion(quaternion)
                    toPoint.add(point)
                    extrudeShape(tube1, fromPoint, toPoint)
                    fromPoint.set(-0.7, -0.3, 0)
                    fromPoint.applyQuaternion(quaternion)
                    fromPoint.add(point)
                    toPoint.set(-0.7, -point.y, 0)
                    toPoint.applyQuaternion(quaternion)
                    toPoint.add(point)
                    extrudeShape(tube2, fromPoint, toPoint)
                    fromPoint.set(0.7, -0.3, 0)
                    fromPoint.applyQuaternion(quaternion)
                    fromPoint.add(point)
                    toPoint.set(0.7, -point.y, 0)
                    toPoint.applyQuaternion(quaternion)
                    toPoint.add(point)
                    extrudeShape(tube3, fromPoint, toPoint)
                } else {
                    fromPoint.set(0, -0.2, 0)
                    fromPoint.applyQuaternion(bankedQuaternion)
                    fromPoint.add(point)
                    toPoint.copy(fromPoint)
                    toPoint.y = 0
                    extrudeShape(tube3, fromPoint, toPoint)
                }
            }
        }
        setAttribute("position", Float32BufferAttribute(vertices, 3))
        setAttribute("normal", Float32BufferAttribute(normals, 3))
    }
}

/// Procedural roller coaster shadow geometry.
///
/// ```js
/// const geometry = new RollerCoasterShadowGeometry( curve, divisions );
/// ```
///
/// ```swift
/// let geometry = RollerCoasterShadowGeometry(curve, divisions)
/// ```
@MainActor
@ThreeFlag("isRollerCoasterShadowGeometry")
public final class RollerCoasterShadowGeometry: BufferGeometry {
    public init(_ curve: Curve<Vector3>, _ divisions: Int) {
        super.init()
        type = "RollerCoasterShadowGeometry"
        var vertices: [CGFloat] = []
        let up = Vector3(0, 1, 0)
        var forward = Vector3()
        var quaternion = Quaternion()
        var prevQuaternion = Quaternion()
        prevQuaternion.setFromAxisAngle(up, CGFloat.pi / 2)
        var point = Vector3()
        var prevPoint = Vector3()
        prevPoint.copy(curve.getPointAt(0))
        prevPoint.y = 0
        if divisions >= 1 {
            for i in 1...divisions {
                point.copy(curve.getPointAt(CGFloat(i) / CGFloat(divisions)))
                point.y = 0
                forward.subVectors(point, prevPoint)
                let angle = atan2(forward.x, forward.z)
                quaternion.setFromAxisAngle(up, angle)
                var vector1 = Vector3(-0.3, 0, 0)
                vector1.applyQuaternion(quaternion)
                vector1.add(point)
                var vector2 = Vector3(0.3, 0, 0)
                vector2.applyQuaternion(quaternion)
                vector2.add(point)
                var vector3 = Vector3(0.3, 0, 0)
                vector3.applyQuaternion(prevQuaternion)
                vector3.add(prevPoint)
                var vector4 = Vector3(-0.3, 0, 0)
                vector4.applyQuaternion(prevQuaternion)
                vector4.add(prevPoint)
                vertices.append(contentsOf: [vector1.x, vector1.y, vector1.z])
                vertices.append(contentsOf: [vector2.x, vector2.y, vector2.z])
                vertices.append(contentsOf: [vector4.x, vector4.y, vector4.z])
                vertices.append(contentsOf: [vector2.x, vector2.y, vector2.z])
                vertices.append(contentsOf: [vector3.x, vector3.y, vector3.z])
                vertices.append(contentsOf: [vector4.x, vector4.y, vector4.z])
                prevPoint.copy(point)
                prevQuaternion.copy(quaternion)
            }
        }
        setAttribute("position", Float32BufferAttribute(vertices, 3))
    }
}

/// Procedural sky quad geometry.
///
/// ```js
/// const geometry = new SkyGeometry();
/// ```
///
/// ```swift
/// let geometry = SkyGeometry()
/// ```
@MainActor
@ThreeFlag("isSkyGeometry")
public final class SkyGeometry: BufferGeometry {
    public override init() {
        super.init()
        type = "SkyGeometry"
        var vertices: [CGFloat] = []
        for _ in 0..<100 {
            let x = CGFloat.random(in: 0..<1) * 800 - 400
            let y = CGFloat.random(in: 0..<1) * 50 + 50
            let z = CGFloat.random(in: 0..<1) * 800 - 400
            let size = CGFloat.random(in: 0..<1) * 40 + 20
            vertices.append(contentsOf: [
                x - size, y, z - size,
                x + size, y, z - size,
                x - size, y, z + size,
                x + size, y, z - size,
                x + size, y, z + size,
                x - size, y, z + size,
            ])
        }
        setAttribute("position", Float32BufferAttribute(vertices, 3))
    }
}

/// Procedural tree billboard geometry positioned by raycasting a landscape.
///
/// ```js
/// const geometry = new TreesGeometry( landscape );
/// ```
///
/// ```swift
/// let geometry = TreesGeometry(landscape)
/// ```
@MainActor
@ThreeFlag("isTreesGeometry")
public final class TreesGeometry: BufferGeometry {
    public init(_ landscape: Mesh) {
        super.init()
        type = "TreesGeometry"
        var vertices: [CGFloat] = []
        var colors: [CGFloat] = []
        let raycaster = Raycaster()
        raycaster.ray.direction.set(0, -1, 0)
        var color = Color()
        for _ in 0..<2000 {
            let x = CGFloat.random(in: 0..<1) * 500 - 250
            let z = CGFloat.random(in: 0..<1) * 500 - 250
            raycaster.ray.origin.set(x, 50, z)
            let intersections = raycaster.intersectObject(landscape)
            if intersections.isEmpty { continue }
            let y = intersections[0].point.y
            let height = CGFloat.random(in: 0..<1) * 5 + 0.5
            var angle = CGFloat.random(in: 0..<1) * CGFloat.pi * 2
            vertices.append(contentsOf: [x + sin(angle), y, z + cos(angle)])
            vertices.append(contentsOf: [x, y + height, z])
            vertices.append(contentsOf: [x + sin(angle + CGFloat.pi), y, z + cos(angle + CGFloat.pi)])
            angle += CGFloat.pi / 2
            vertices.append(contentsOf: [x + sin(angle), y, z + cos(angle)])
            vertices.append(contentsOf: [x, y + height, z])
            vertices.append(contentsOf: [x + sin(angle + CGFloat.pi), y, z + cos(angle + CGFloat.pi)])
            let random = CGFloat.random(in: 0..<1) * 0.1
            color.setRGB(0.2 + random, 0.4 + random, 0, SRGBColorSpace)
            for _ in 0..<6 {
                colors.append(contentsOf: [color.r, color.g, color.b])
            }
        }
        setAttribute("position", Float32BufferAttribute(vertices, 3))
        setAttribute("color", Float32BufferAttribute(colors, 3))
    }
}
