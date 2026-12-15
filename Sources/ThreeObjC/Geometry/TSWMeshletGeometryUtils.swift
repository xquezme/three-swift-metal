import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWMeshletGeometryData)
@MainActor
public final class TSWMeshletGeometryData: NSObject {
    let value: MeshletGeometryData
    init(value: MeshletGeometryData) {
        self.value = value
        super.init()
    }
    @objc public var chunkCount: Int { value.chunkCount }
    @objc public var stride: Int { value.stride }
    @objc public var vertexCount: Int { value.stride > 0 ? value.vertexArray.count / (value.stride * 4) : 0 }
    @objc public var indexCount: Int { value.indexArray.count }
    @objc public var lodCount: Int { value.lodCount }
    @objc public var layoutKey: String { value.layoutKey }
    @objc public var chunkArray: [CGFloat] { value.chunkArray }
    @objc(positionAt:) public func position(_ vertex: Int) -> TSWVector3 { TSWVector3(value: value.position(vertex)) }
    @objc(normalAt:) public func normal(_ vertex: Int) -> TSWVector3 { TSWVector3(value: value.normal(vertex)) }
    @objc(uvAt:) public func uv(_ vertex: Int) -> TSWVector2 { TSWVector2(value: value.uv(vertex)) }
    @objc(hasAttribute:) public func hasAttribute(_ name: String) -> Bool { value.hasAttribute(name) }
}

@objc(TSWMeshletGeometryUtils)
@MainActor
public final class TSWMeshletGeometryUtils: NSObject {
    @objc public static var meshletSize: Int { MeshletGeometryUtils.MESHLET_SIZE }
    @objc public static var maxLods: Int { MeshletGeometryUtils.MAX_LODS }
    @objc(createMeshletsWithGeometry:group:error:) public static func createMeshlets(
        _ geometry: TSWGeometry,
        group: TSWGeometryGroup?,
    ) throws -> TSWMeshletGeometryData {
        let value: GeometryGroup?
        if let group {
            value = GeometryGroup(start: group.start, count: group.count, materialIndex: group.materialIndex)
        } else {
            value = nil
        }
        return TSWMeshletGeometryData(value: try MeshletGeometryUtils.createMeshlets(geometry.geometry, group: value))
    }
}
