import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWFlow)
@MainActor
public class TSWFlow: NSObject {
    let value: Flow
    init(value: Flow) {
        self.value = value
        super.init()
    }
    @objc(initWithMesh:numberOfCurves:) public init(mesh: TSWObject3D, numberOfCurves: Int) {
        value = Flow(mesh: mesh.object, numberOfCurves: numberOfCurves)
        super.init()
    }
    @objc public var object3D: TSWObject3D { TSWObject3D(object: value.object3D) }
    @objc public var numberOfCurves: Int { value.numberOfCurves }
    @objc public var curveLengths: [CGFloat] { value.curveLengthArray }
    @objc(moveAlongCurve:) public func moveAlongCurve(_ amount: CGFloat) { value.moveAlongCurve(amount) }
}

@objc(TSWInstancedFlow)
@MainActor
public final class TSWInstancedFlow: TSWFlow {
    private var instanced: InstancedFlow { value as! InstancedFlow }
    @objc(initWithCount:curveCount:geometry:material:) public init(
        count: Int,
        curveCount: Int,
        geometry: TSWGeometry,
        material: TSWMaterial,
    ) {
        super.init(
            value: InstancedFlow(
                count: count,
                curveCount: curveCount,
                geometry: geometry.geometry,
                material: material.material,
            )
        )
    }
    @objc public var count: Int { instanced.count }
    @objc public func offsets() -> [CGFloat] { instanced.offsets }
    @objc public func whichCurve() -> [Int] { instanced.whichCurve }
    @objc(writeChanges:) public func writeChanges(_ index: Int) { instanced.writeChanges(index) }
    @objc(moveIndividualAlongCurve:offset:) public func moveIndividualAlongCurve(_ index: Int, offset: CGFloat) {
        instanced.moveIndividualAlongCurve(index, offset: offset)
    }
    @objc(setCurve:curveNo:) public func setCurve(_ index: Int, curveNo: Int) {
        instanced.setCurve(index, curveNo: curveNo)
    }
}
