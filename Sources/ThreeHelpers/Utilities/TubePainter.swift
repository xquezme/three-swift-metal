import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// Paints tube-like meshes along a sequence of points.
///
/// ```js
/// const painter = new TubePainter();
/// scene.add( painter.mesh );
/// painter.moveTo( new THREE.Vector3() );
/// painter.lineTo( new THREE.Vector3( 0, 1, 0 ) );
/// painter.update();
/// ```
///
/// ```swift
/// let painter = TubePainter()
/// scene.add(painter.mesh)
/// painter.moveTo(Vector3())
/// painter.lineTo(Vector3(0, 1, 0))
/// painter.update()
/// ```
@MainActor
public final class TubePainter {
    private let bufferSize = 1_000_000 * 3
    private let positions: BufferAttribute
    private let normals: BufferAttribute
    private let colors: BufferAttribute
    private let geometry: BufferGeometry
    private let material: MeshStandardMaterial

    /// The tube mesh to add to the scene.
    public let mesh: Mesh

    private var normalMatrix = Matrix3()
    private var normalMatrix1 = Matrix3()
    private var normalMatrix2 = Matrix3()
    private var vector = Vector3()
    private var vector1 = Vector3()
    private var vector2 = Vector3()
    private var vector3 = Vector3()
    private var vector4 = Vector3()
    private var color1 = Color(0xffffff)
    private var color2 = Color(0xffffff)
    private var size1: CGFloat = 1
    private var size2: CGFloat = 1
    private var updateCount = 0
    private var direction = Vector3()
    private var normal = Vector3()
    private var side = Vector3()
    private var point1 = Vector3()
    private var point2 = Vector3()
    private var matrix1 = Matrix4()
    private var matrix2 = Matrix4()
    private var lastNormal = Vector3()
    private var prevDirection = Vector3()
    private var rotationAxis = Vector3()
    private var isFirstSegment = true
    private var endCapStartIndex: Int?
    private var endCapVertexCount = 0

    public init() {
        positions = BufferAttribute(TypedArray([CGFloat](repeating: 0, count: bufferSize), kind: .float32), 3)
        positions.usage = DynamicDrawUsage
        normals = BufferAttribute(TypedArray([CGFloat](repeating: 0, count: bufferSize), kind: .float32), 3)
        normals.usage = DynamicDrawUsage
        colors = BufferAttribute(TypedArray([CGFloat](repeating: 0, count: bufferSize), kind: .float32), 3)
        colors.usage = DynamicDrawUsage
        geometry = BufferGeometry()
        geometry.setAttribute("position", positions)
        geometry.setAttribute("normal", normals)
        geometry.setAttribute("color", colors)
        geometry.drawRange.count = 0
        material = MeshStandardMaterial(parameters: .init(vertexColors: true))
        mesh = Mesh(geometry, material)
        mesh.frustumCulled = false
    }

    private func points(_ size: CGFloat) -> [Vector3] {
        let sides = 15
        let radius = 0.01 * size
        var result: [Vector3] = []
        result.reserveCapacity(sides)
        for i in 0..<sides {
            let angle = CGFloat(i) / CGFloat(sides) * CGFloat.pi * 2
            result.append(Vector3(sin(angle) * radius, cos(angle) * radius, 0))
        }
        return result
    }

    private func write(_ attribute: BufferAttribute, _ index: Int, _ value: Vector3) {
        attribute.setXYZ(index, value.x, value.y, value.z)
    }

    private func writeColor(_ index: Int) {
        colors.setXYZ(index, color1.r, color1.g, color1.b)
    }

    private func drawCap(position: Vector3, matrix: Matrix4, isEndCap: Bool, capSize: CGFloat, startCount: Int) -> Int {
        var count = startCount
        let sides = 15
        let radius = 0.01 * capSize
        let latSegments = 4
        let directionSign: CGFloat = isEndCap ? -1 : 1
        normalMatrix.getNormalMatrix(matrix)
        for lat in 0..<latSegments {
            let phi1 = CGFloat(lat) / CGFloat(latSegments) * CGFloat.pi * 0.5
            let phi2 = CGFloat(lat + 1) / CGFloat(latSegments) * CGFloat.pi * 0.5
            let z1 = sin(phi1) * radius * directionSign
            let r1 = cos(phi1) * radius
            let z2 = sin(phi2) * radius * directionSign
            let r2 = cos(phi2) * radius
            for i in 0..<sides {
                let theta1 = CGFloat(i) / CGFloat(sides) * CGFloat.pi * 2
                let theta2 = CGFloat(i + 1) / CGFloat(sides) * CGFloat.pi * 2
                let x1 = sin(theta1) * r1
                let y1 = cos(theta1) * r1
                let x2 = sin(theta2) * r1
                let y2 = cos(theta2) * r1
                let x3 = sin(theta1) * r2
                let y3 = cos(theta1) * r2
                let x4 = sin(theta2) * r2
                let y4 = cos(theta2) * r2
                vector1.set(x1, y1, z1)
                vector1.applyMatrix4(matrix)
                vector1.add(position)
                vector2.set(x2, y2, z1)
                vector2.applyMatrix4(matrix)
                vector2.add(position)
                vector3.set(x3, y3, z2)
                vector3.applyMatrix4(matrix)
                vector3.add(position)
                vector4.set(x4, y4, z2)
                vector4.applyMatrix4(matrix)
                vector4.add(position)
                normal.set(x1, y1, z1)
                normal.applyNormalMatrix(normalMatrix)
                vector.set(x2, y2, z1)
                vector.applyNormalMatrix(normalMatrix)
                side.set(x3, y3, z2)
                side.applyNormalMatrix(normalMatrix)
                if isEndCap {
                    write(positions, count, vector1)
                    write(positions, count + 1, vector2)
                    write(positions, count + 2, vector3)
                    write(normals, count, normal)
                    write(normals, count + 1, vector)
                    write(normals, count + 2, side)
                } else {
                    write(positions, count, vector1)
                    write(positions, count + 1, vector3)
                    write(positions, count + 2, vector2)
                    write(normals, count, normal)
                    write(normals, count + 1, side)
                    write(normals, count + 2, vector)
                }
                writeColor(count)
                writeColor(count + 1)
                writeColor(count + 2)
                count += 3
                if r2 > 0.001 {
                    normal.set(x2, y2, z1)
                    normal.applyNormalMatrix(normalMatrix)
                    vector.set(x4, y4, z2)
                    vector.applyNormalMatrix(normalMatrix)
                    side.set(x3, y3, z2)
                    side.applyNormalMatrix(normalMatrix)
                    if isEndCap {
                        write(positions, count, vector2)
                        write(positions, count + 1, vector4)
                        write(positions, count + 2, vector3)
                        write(normals, count, normal)
                        write(normals, count + 1, vector)
                        write(normals, count + 2, side)
                    } else {
                        write(positions, count, vector3)
                        write(positions, count + 1, vector4)
                        write(positions, count + 2, vector2)
                        write(normals, count, side)
                        write(normals, count + 1, vector)
                        write(normals, count + 2, normal)
                    }
                    writeColor(count)
                    writeColor(count + 1)
                    writeColor(count + 2)
                    count += 3
                }
            }
        }
        return count
    }

    private func addCap(_ position: Vector3, _ matrix: Matrix4, _ isEndCap: Bool, _ capSize: CGFloat) {
        let count = Int(geometry.drawRange.count)
        let newCount = drawCap(
            position: position,
            matrix: matrix,
            isEndCap: isEndCap,
            capSize: capSize,
            startCount: count,
        )
        geometry.drawRange.count = CGFloat(newCount)
    }

    private func updateEndCap(_ position: Vector3, _ matrix: Matrix4, _ capSize: CGFloat) {
        guard let endCapStartIndex else { return }
        _ = drawCap(position: position, matrix: matrix, isEndCap: true, capSize: capSize, startCount: endCapStartIndex)
        let start = endCapStartIndex * 3
        let count = endCapVertexCount * 3
        positions.addUpdateRange(start, count)
        normals.addUpdateRange(start, count)
        colors.addUpdateRange(start, count)
    }

    private func stroke(
        _ position1: Vector3,
        _ position2: Vector3,
        _ matrix1: Matrix4,
        _ matrix2: Matrix4,
        _ size1: CGFloat,
        _ size2: CGFloat,
    ) {
        if position1.distanceToSquared(position2) == 0 { return }
        var count = Int(geometry.drawRange.count)
        let points1 = points(size1)
        let points2 = points(size2)
        normalMatrix1.getNormalMatrix(matrix1)
        normalMatrix2.getNormalMatrix(matrix2)
        for i in 0..<points2.count {
            let vertex1_2 = points2[i]
            let vertex2_2 = points2[(i + 1) % points2.count]
            let vertex1_1 = points1[i]
            let vertex2_1 = points1[(i + 1) % points1.count]
            vector1.copy(vertex1_2)
            vector1.applyMatrix4(matrix2)
            vector1.add(position2)
            vector2.copy(vertex2_2)
            vector2.applyMatrix4(matrix2)
            vector2.add(position2)
            vector3.copy(vertex2_1)
            vector3.applyMatrix4(matrix1)
            vector3.add(position1)
            vector4.copy(vertex1_1)
            vector4.applyMatrix4(matrix1)
            vector4.add(position1)
            write(positions, count, vector1)
            write(positions, count + 1, vector2)
            write(positions, count + 2, vector4)
            write(positions, count + 3, vector2)
            write(positions, count + 4, vector3)
            write(positions, count + 5, vector4)
            vector1.copy(vertex1_2)
            vector1.applyNormalMatrix(normalMatrix2)
            vector2.copy(vertex2_2)
            vector2.applyNormalMatrix(normalMatrix2)
            vector3.copy(vertex2_1)
            vector3.applyNormalMatrix(normalMatrix1)
            vector4.copy(vertex1_1)
            vector4.applyNormalMatrix(normalMatrix1)
            write(normals, count, vector1)
            write(normals, count + 1, vector2)
            write(normals, count + 2, vector4)
            write(normals, count + 3, vector2)
            write(normals, count + 4, vector3)
            write(normals, count + 5, vector4)
            colors.setXYZ(count, color2.r, color2.g, color2.b)
            colors.setXYZ(count + 1, color2.r, color2.g, color2.b)
            colors.setXYZ(count + 2, color1.r, color1.g, color1.b)
            colors.setXYZ(count + 3, color2.r, color2.g, color2.b)
            colors.setXYZ(count + 4, color1.r, color1.g, color1.b)
            colors.setXYZ(count + 5, color1.r, color1.g, color1.b)
            count += 6
        }
        geometry.drawRange.count = CGFloat(count)
    }

    private func calculateRMF() {
        if isFirstSegment {
            if abs(direction.y) < 0.99 {
                vector.copy(direction)
                vector.multiplyScalar(direction.y)
                normal.set(0, 1, 0)
                normal.sub(vector)
                normal.normalize()
            } else {
                vector.copy(direction)
                vector.multiplyScalar(direction.x)
                normal.set(1, 0, 0)
                normal.sub(vector)
                normal.normalize()
            }
        } else {
            rotationAxis.crossVectors(prevDirection, direction)
            let rotAxisLength = rotationAxis.length()
            if rotAxisLength > 0.0001 {
                rotationAxis.divideScalar(rotAxisLength)
                vector.addVectors(prevDirection, direction)
                let c1 = -2.0 / (1.0 + prevDirection.dot(direction))
                let dotValue = lastNormal.dot(vector)
                normal.copy(lastNormal)
                normal.addScaledVector(vector, c1 * dotValue)
            } else {
                normal.copy(lastNormal)
            }
        }
        side.crossVectors(direction, normal)
        side.normalize()
        normal.crossVectors(side, direction)
        normal.normalize()
        if !isFirstSegment {
            normal.lerp(lastNormal, 0.3)
            normal.normalize()
            side.crossVectors(direction, normal)
            side.normalize()
            normal.crossVectors(side, direction)
            normal.normalize()
        }
        lastNormal.copy(normal)
        prevDirection.copy(direction)
        vector.copy(direction)
        vector.negate()
        matrix1.makeBasis(side, normal, vector)
    }

    /// Moves the current painting position.
    public func moveTo(_ position: Vector3) {
        point2.copy(position)
        lastNormal.set(0, 1, 0)
        isFirstSegment = true
        endCapStartIndex = nil
        endCapVertexCount = 0
    }

    /// Draws a stroke from the current position to the given position.
    public func lineTo(_ position: Vector3) {
        point1.copy(position)
        direction.subVectors(point1, point2)
        let length = direction.length()
        if length == 0 { return }
        direction.normalize()
        calculateRMF()
        if isFirstSegment {
            color2.copy(color1)
            size2 = size1
            matrix2.copy(matrix1)
            addCap(point2, matrix2, false, size2)
            endCapStartIndex = Int(geometry.drawRange.count)
            addCap(point1, matrix1, true, size1)
            endCapVertexCount = Int(geometry.drawRange.count) - (endCapStartIndex ?? 0)
        }
        stroke(point1, point2, matrix1, matrix2, size1, size2)
        updateEndCap(point1, matrix1, size1)
        point2.copy(point1)
        matrix2.copy(matrix1)
        color2.copy(color1)
        size2 = size1
        isFirstSegment = false
    }

    /// Sets the size of newly rendered tube segments.
    public func setSize(_ value: CGFloat) {
        size1 = value
    }

    /// Sets the color of newly rendered tube segments.
    public func setColor(_ color: Color) {
        color1.copy(color)
    }

    /// Updates the internal geometry buffers for newly painted segments.
    public func update() {
        let start = updateCount
        let end = Int(geometry.drawRange.count)
        if start == end { return }
        positions.addUpdateRange(start * 3, (end - start) * 3)
        positions.needsUpdate = true
        normals.addUpdateRange(start * 3, (end - start) * 3)
        normals.needsUpdate = true
        colors.addUpdateRange(start * 3, (end - start) * 3)
        colors.needsUpdate = true
        updateCount = end
    }
}
