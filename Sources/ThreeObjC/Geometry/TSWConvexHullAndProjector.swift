import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWVertexNode)
@MainActor
public final class TSWVertexNode: NSObject {
    let value: VertexNode
    public override init() {
        value = VertexNode()
        super.init()
    }
    init(value: VertexNode) {
        self.value = value
        super.init()
    }
    @objc public var point: TSWVector3 { TSWVector3(value: value.point) }
    @objc public var prev: TSWVertexNode? { value.prev.map(TSWVertexNode.init(value:)) }
    @objc public var next: TSWVertexNode? { value.next.map(TSWVertexNode.init(value:)) }
    @objc public var face: TSWFace? { value.face.map(TSWFace.init(value:)) }
    @objc(setPointX:y:z:) public func setPoint(x: CGFloat, y: CGFloat, z: CGFloat) {
        value.point.set(x, y, z)
    }
}

@objc(TSWVertexList)
@MainActor
public final class TSWVertexList: NSObject {
    let value: VertexList
    public override init() {
        value = VertexList()
        super.init()
    }
    @objc public var head: TSWVertexNode? { value.head.map(TSWVertexNode.init(value:)) }
    @objc public var tail: TSWVertexNode? { value.tail.map(TSWVertexNode.init(value:)) }
    @objc public var isEmpty: Bool { value.isEmpty() }
    @objc public func clear() { value.clear() }
    @objc(insertBefore:vertex:) public func insertBefore(_ target: TSWVertexNode, _ vertex: TSWVertexNode) {
        value.insertBefore(target.value, vertex.value)
    }
    @objc(insertAfter:vertex:) public func insertAfter(_ target: TSWVertexNode, _ vertex: TSWVertexNode) {
        value.insertAfter(target.value, vertex.value)
    }
    @objc(append:) public func append(_ vertex: TSWVertexNode) { value.append(vertex.value) }
    @objc(remove:) public func remove(_ vertex: TSWVertexNode) { value.remove(vertex.value) }
}

@objc(TSWHalfEdge)
@MainActor
public final class TSWHalfEdge: NSObject {
    let value: HalfEdge
    @objc(initWithVertex:face:) public init(vertex: TSWVertexNode, face: TSWFace) {
        value = HalfEdge(vertex: vertex.value, face: face.value)
        super.init()
    }
    init(value: HalfEdge) {
        self.value = value
        super.init()
    }
    @objc public var vertex: TSWVertexNode { TSWVertexNode(value: value.vertex) }
    @objc public var face: TSWFace { TSWFace(value: value.face) }
    @objc public var prev: TSWHalfEdge? { value.prev.map(TSWHalfEdge.init(value:)) }
    @objc public var next: TSWHalfEdge? { value.next.map(TSWHalfEdge.init(value:)) }
    @objc public var twin: TSWHalfEdge? { value.twin.map(TSWHalfEdge.init(value:)) }
    @objc public func head() -> TSWVertexNode { TSWVertexNode(value: value.head()) }
    @objc public func tail() -> TSWVertexNode? { value.tail().map(TSWVertexNode.init(value:)) }
    @objc public func length() -> CGFloat { value.length() }
    @objc public func lengthSquared() -> CGFloat { value.lengthSquared() }
    @objc(setTwin:) public func setTwin(_ edge: TSWHalfEdge) { value.setTwin(edge.value) }
}

@objc(TSWFace)
@MainActor
public final class TSWFace: NSObject {
    let value: Face
    public override init() {
        value = Face()
        super.init()
    }
    init(value: Face) {
        self.value = value
        super.init()
    }
    @objc(createWithA:b:c:) public static func create(
        _ a: TSWVertexNode,
        _ b: TSWVertexNode,
        _ c: TSWVertexNode,
    ) -> TSWFace {
        TSWFace(value: Face.create(a.value, b.value, c.value))
    }
    @objc public var normal: TSWVector3 { TSWVector3(value: value.normal) }
    @objc public var midpoint: TSWVector3 { TSWVector3(value: value.midpoint) }
    @objc public var area: CGFloat { value.area }
    @objc public var constant: CGFloat { value.constant }
    @objc public var mark: Int {
        get { value.mark }
        set { value.mark = newValue }
    }
    @objc public var edge: TSWHalfEdge? { value.edge.map(TSWHalfEdge.init(value:)) }
    @objc(getEdge:) public func getEdge(_ i: Int) -> TSWHalfEdge? { value.getEdge(i).map(TSWHalfEdge.init(value:)) }
    @objc public func compute() -> TSWFace {
        value.compute()
        return self
    }
    @objc(distanceToPoint:) public func distanceToPoint(_ point: TSWVector3) -> CGFloat {
        value.distanceToPoint(point.value)
    }
}

@objc(TSWProjectorRenderData)
@MainActor
public final class TSWProjectorRenderData: NSObject {
    let value: Projector.RenderData
    init(value: Projector.RenderData) {
        self.value = value
        super.init()
    }
    @objc public var objectCount: Int { value.objects.count }
    @objc public var lightCount: Int { value.lights.count }
    @objc public var elementCount: Int { value.elements.count }
    @objc(objectAt:) public func object(at index: Int) -> TSWRenderableObject? {
        guard index >= 0 && index < value.objects.count else { return nil }
        return TSWRenderableObject(value: value.objects[index])
    }
    @objc(elementAt:) public func element(at index: Int) -> Any? {
        guard index >= 0 && index < value.elements.count else { return nil }
        return value.elements[index]
    }
}

@objc(TSWProjector)
@MainActor
public final class TSWProjector: NSObject {
    let value = Projector()
    public override init() { super.init() }
    @objc(projectScene:camera:sortObjects:sortElements:) public func projectScene(
        _ scene: TSWScene,
        camera: TSWPerspectiveCamera,
        sortObjects: Bool,
        sortElements: Bool,
    ) -> TSWProjectorRenderData {
        TSWProjectorRenderData(value: value.projectScene(scene.scene, camera.camera, sortObjects, sortElements))
    }
}
