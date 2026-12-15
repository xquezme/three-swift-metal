import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWSculptorMesh)
@MainActor
public final class TSWSculptorMesh: NSObject {
    let value = SculptorMesh()
    public override init() { super.init() }
    @objc public var nbVertices: Int { value.getNbVertices() }
    @objc public var nbFaces: Int { value.getNbFaces() }
    @objc public var nbTriangles: Int { value.getNbTriangles() }
    @objc public var topologyVersion: Int { value.getTopologyVersion() }
    @objc(initFromGeometry:) public func initFromGeometry(_ geometry: TSWGeometry) {
        value.initFromGeometry(geometry.geometry)
    }
    @objc public func vertices() -> [CGFloat] { value.getVertices() }
    @objc public func normals() -> [CGFloat] { value.getNormals() }
    @objc public func markTopologyChanged() { value.markTopologyChanged() }
}

@objc(TSWSculptorTools)
@MainActor
public final class TSWSculptorTools: NSObject {
    @objc(areaCenterWithMesh:vertices:) public static func areaCenter(
        _ mesh: TSWSculptorMesh,
        _ vertices: [Int],
    ) -> TSWVector3 {
        TSWVector3(value: SculptorTools.areaCenter(mesh.value, vertices))
    }
    @objc(areaNormalWithMesh:vertices:) public static func areaNormal(
        _ mesh: TSWSculptorMesh,
        _ vertices: [Int],
    ) -> TSWVector3? {
        SculptorTools.areaNormal(mesh.value, vertices).map(TSWVector3.init(value:))
    }
    @objc(toolBrushWithMesh:vertices:normal:center:radiusSq:strength:negative:)
    public static func toolBrush(
        _ mesh: TSWSculptorMesh,
        _ vertices: [Int],
        normal: TSWVector3,
        center: TSWVector3,
        radiusSq: CGFloat,
        strength: CGFloat,
        negative: Bool,
    ) {
        SculptorTools.toolBrush(
            mesh.value,
            vertices,
            aNormal: normal.value,
            center: center.value,
            radiusSq: radiusSq,
            strength: strength,
            negative: negative,
        )
    }
    @objc(toolSmoothWithMesh:vertices:strength:) public static func toolSmooth(
        _ mesh: TSWSculptorMesh,
        _ vertices: [Int],
        strength: CGFloat,
    ) {
        SculptorTools.toolSmooth(mesh.value, vertices, strength: strength)
    }
    @objc(toolInflateWithMesh:vertices:center:radiusSq:strength:negative:) public static func toolInflate(
        _ mesh: TSWSculptorMesh,
        _ vertices: [Int],
        center: TSWVector3,
        radiusSq: CGFloat,
        strength: CGFloat,
        negative: Bool,
    ) {
        SculptorTools.toolInflate(
            mesh.value,
            vertices,
            center: center.value,
            radiusSq: radiusSq,
            strength: strength,
            negative: negative,
        )
    }
    @objc(toolPinchWithMesh:vertices:center:radiusSq:strength:negative:) public static func toolPinch(
        _ mesh: TSWSculptorMesh,
        _ vertices: [Int],
        center: TSWVector3,
        radiusSq: CGFloat,
        strength: CGFloat,
        negative: Bool,
    ) {
        SculptorTools.toolPinch(
            mesh.value,
            vertices,
            center: center.value,
            radiusSq: radiusSq,
            strength: strength,
            negative: negative,
        )
    }
    @objc(toolDragWithMesh:vertices:center:radiusSq:dragDir:) public static func toolDrag(
        _ mesh: TSWSculptorMesh,
        _ vertices: [Int],
        center: TSWVector3,
        radiusSq: CGFloat,
        dragDir: TSWVector3,
    ) {
        SculptorTools.toolDrag(mesh.value, vertices, center: center.value, radiusSq: radiusSq, dragDir: dragDir.value)
    }
    @objc(toolScaleWithMesh:vertices:center:radiusSq:deltaScale:) public static func toolScale(
        _ mesh: TSWSculptorMesh,
        _ vertices: [Int],
        center: TSWVector3,
        radiusSq: CGFloat,
        deltaScale: CGFloat,
    ) {
        SculptorTools.toolScale(mesh.value, vertices, center: center.value, radiusSq: radiusSq, deltaScale: deltaScale)
    }
}
