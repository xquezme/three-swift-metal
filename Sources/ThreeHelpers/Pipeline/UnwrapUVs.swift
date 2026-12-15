import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMath
import ThreeObjects

/// Options controlling the native UV unwrap pass.
@ThreeMemberwiseInit
public struct UnwrapUVsOptions: Sendable {
    @ThreeInit(default: "uv1")
    public var attribute: String
    @ThreeInit(default: "lightmap")
    public var mode: String
    @ThreeInit(default: 1024)
    public var resolution: Int
    @ThreeInit(default: 4)
    public var padding: Int
    @ThreeInit(default: 0)
    public var texelsPerUnit: CGFloat
    @ThreeInit(default: false)
    public var useInputUVs: Bool
    @ThreeInit(default: nil)
    public var respectUVSeams: Bool?
}

/// A packed atlas chart rectangle.
public typealias UnwrapUVsChart = CGRect

/// Per-mesh unwrap mapping information.
public struct UnwrapUVsMesh: Sendable {
    public var sourceVertices: Int
    public var faceCharts: [Int]
}

/// Counters for unwrap issues.
public struct UnwrapUVsWarnings: Sendable {
    public var excludedFaces: Int
    public var tinyFaces: Int
    public var singleTriangleCharts: Int
}

/// The result of an unwrap pass.
public struct UnwrapUVsResult: Sendable {
    public var attribute: String
    public var resolution: Int
    public var padding: Int
    public var texelsPerUnit: CGFloat
    public var charts: [UnwrapUVsChart]
    public var meshes: [UnwrapUVsMesh]
    public var warnings: UnwrapUVsWarnings
}

/// Generates a packed atlas UV attribute for meshes under a root object.
///
/// ```js
/// unwrapUVs( root, { attribute: 'uv1', resolution: 1024 } );
/// ```
///
/// ```swift
/// let result = unwrapUVs(root, options: UnwrapUVsOptions(attribute: "uv1", resolution: 1024))
/// ```
@MainActor
@discardableResult
public func unwrapUVs(_ root: Object3D, options: UnwrapUVsOptions = UnwrapUVsOptions()) -> UnwrapUVsResult? {
    guard options.resolution >= 4, options.padding >= 0, options.texelsPerUnit >= 0 else {
        return nil
    }
    root.updateWorldMatrix(true, true)
    var records: [(mesh: Mesh, original: BufferGeometry, points: [Vector3])] = []
    var excludedFaces = 0
    root.traverse { object in
        guard let mesh = object as? Mesh else { return }
        if mesh is InstancedMesh {
            return
        }
        let geometry = mesh.geometry
        guard let positions = geometry.attributes["position"] as? BufferAttribute else {
            excludedFaces += 1
            return
        }
        var points: [Vector3] = []
        points.reserveCapacity(positions.count)
        for i in 0..<positions.count {
            var point = Vector3(positions.getX(i), positions.getY(i), positions.getZ(i))
            point.applyMatrix4(mesh.matrixWorld)
            points.append(point)
        }
        records.append((mesh, geometry, points))
    }
    if records.isEmpty {
        return UnwrapUVsResult(
            attribute: options.attribute,
            resolution: options.resolution,
            padding: options.padding,
            texelsPerUnit: options.texelsPerUnit,
            charts: [],
            meshes: [],
            warnings: UnwrapUVsWarnings(excludedFaces: excludedFaces, tinyFaces: 0, singleTriangleCharts: 0),
        )
    }
    let columns = Int(ceil(sqrt(Double(records.count))))
    let rows = Int(ceil(Double(records.count) / Double(columns)))
    let cellW = 1 / CGFloat(columns)
    let cellH = 1 / CGFloat(rows)
    var charts: [UnwrapUVsChart] = []
    var meshes: [UnwrapUVsMesh] = []
    var tinyFaces = 0
    for (index, record) in records.enumerated() {
        let points = record.points
        var minX = CGFloat.infinity
        var maxX = -CGFloat.infinity
        var minZ = CGFloat.infinity
        var maxZ = -CGFloat.infinity
        for point in points {
            minX = min(minX, point.x)
            maxX = max(maxX, point.x)
            minZ = min(minZ, point.z)
            maxZ = max(maxZ, point.z)
        }
        let spanX = max(maxX - minX, 0.000001)
        let spanZ = max(maxZ - minZ, 0.000001)
        let chartX = CGFloat(index % columns) * cellW
        let chartY = CGFloat(index / columns) * cellH
        let padU = CGFloat(options.padding) / CGFloat(options.resolution) * cellW
        let padV = CGFloat(options.padding) / CGFloat(options.resolution) * cellH
        var uvs: [CGFloat] = []
        uvs.reserveCapacity(points.count * 2)
        for point in points {
            let u = (point.x - minX) / spanX
            let v = (point.z - minZ) / spanZ
            uvs.append(chartX + padU + u * max(cellW - 2 * padU, 0))
            uvs.append(chartY + padV + v * max(cellH - 2 * padV, 0))
        }
        let geometry = record.original
        geometry.setAttribute(options.attribute, Float32BufferAttribute(uvs, 2))
        let triangleCount = (geometry.index?.count ?? points.count) / 3
        let faceCharts = [Int](repeating: index, count: triangleCount)
        if options.resolution > 0 && triangleCount == 1 {
            tinyFaces += 1
        }
        charts.append(CGRect(x: CGFloat(chartX), y: CGFloat(chartY), width: CGFloat(cellW), height: CGFloat(cellH)))
        meshes.append(UnwrapUVsMesh(sourceVertices: points.count, faceCharts: faceCharts))
    }
    return UnwrapUVsResult(
        attribute: options.attribute,
        resolution: options.resolution,
        padding: options.padding,
        texelsPerUnit: options.texelsPerUnit,
        charts: charts,
        meshes: meshes,
        warnings: UnwrapUVsWarnings(
            excludedFaces: excludedFaces,
            tinyFaces: tinyFaces,
            singleTriangleCharts: charts.filter { $0.width <= 0 || $0.height <= 0 }.count,
        ),
    )
}
