import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWLineMaterial)
@MainActor
public final class TSWLineMaterial: NSObject {
    let value = LineMaterial()
    public override init() { super.init() }
    @objc public var linewidth: CGFloat {
        get { value.linewidth }
        set { value.linewidth = newValue }
    }
    @objc public var worldUnits: Bool {
        get { value.worldUnits }
        set { value.worldUnits = newValue }
    }
    @objc public var dashed: Bool {
        get { value.dashed }
        set { value.dashed = newValue }
    }
    @objc public var dashScale: CGFloat {
        get { value.dashScale }
        set { value.dashScale = newValue }
    }
    @objc public var dashSize: CGFloat {
        get { value.dashSize }
        set { value.dashSize = newValue }
    }
    @objc public var gapSize: CGFloat {
        get { value.gapSize }
        set { value.gapSize = newValue }
    }
    @objc public var dashOffset: CGFloat {
        get { value.dashOffset }
        set { value.dashOffset = newValue }
    }
    @objc public var alphaToCoverage: Bool {
        get { value.alphaToCoverage }
        set { value.alphaToCoverage = newValue }
    }
    @objc public var opacity: CGFloat {
        get { value.opacity }
        set { value.opacity = newValue }
    }
    @objc public var color: TSWColor {
        get { TSWColor(value: value.color) }
        set { value.color = newValue.value }
    }
    @objc public var resolution: TSWVector2 { TSWVector2(value: value.resolution) }
}

@objc(TSWLineSegments2)
@MainActor
public final class TSWLineSegments2: TSWObject3D {
    private var fat: LineSegments2 { object as! LineSegments2 }
    public override init() { super.init(object: LineSegments2()) }
    @objc(initWithMaterial:) public init(material: TSWLineMaterial) {
        super.init(object: LineSegments2(geometry: LineSegmentsGeometry(), material: material.value))
    }
    @objc public var isLineSegments2: Bool { fat.isLineSegments2 }
    @objc(setPositions:) public func setPositions(_ positions: [CGFloat]) { fat.setPositions(positions) }
    @objc(setColors:) public func setColors(_ colors: [CGFloat]) { fat.setColors(colors) }
    @objc public func computeLineDistances() { fat.computeLineDistances() }
    @objc public var lineDistances: [CGFloat] { fat.lineDistances }
}

@objc(TSWLine2)
@MainActor
public final class TSWLine2: TSWObject3D {
    private var line: Line2 { object as! Line2 }
    public override init() { super.init(object: Line2()) }
    @objc(initWithMaterial:) public init(material: TSWLineMaterial) {
        super.init(object: Line2(geometry: LineGeometry(), material: material.value))
    }
    @objc public var isLine2: Bool { line.isLine2 }
    @objc(setPositions:) public func setPositions(_ positions: [CGFloat]) { line.setPositions(positions) }
    @objc(setColors:) public func setColors(_ colors: [CGFloat]) { line.setColors(colors) }
    @objc public var lineDistances: [CGFloat] { line.lineDistances }
}

@objc(TSWWireframe)
@MainActor
public final class TSWWireframe: TSWObject3D {
    private var wire: Wireframe { object as! Wireframe }
    public override init() { super.init(object: Wireframe()) }
    @objc(initWithGeometry:material:) public init(geometry: TSWGeometry, material: TSWLineMaterial) {
        super.init(object: Wireframe(geometry: geometry.geometry, material: material.value))
    }
    @objc public var isWireframe: Bool { wire.isWireframe }
    @objc(setPositions:) public func setPositions(_ positions: [CGFloat]) { wire.setPositions(positions) }
    @objc(setColors:) public func setColors(_ colors: [CGFloat]) { wire.setColors(colors) }
}
