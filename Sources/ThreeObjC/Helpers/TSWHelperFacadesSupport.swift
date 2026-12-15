import CoreGraphics
import Foundation
import ThreeSwift

@MainActor
func tswWrapDirectionalLight(_ value: DirectionalLight) -> TSWDirectionalLight {
    let wrapper = TSWDirectionalLight()
    wrapper.object = value
    return wrapper
}

@MainActor
func tswWrapLine(_ value: Line) -> TSWLine {
    let wrapper = TSWLine(
        geometry: TSWGeometry(geometry: value.geometry),
        material: TSWMaterial(material: value.material),
    )
    wrapper.object = value
    return wrapper
}

@MainActor
func tswWrapPoints(_ value: Points) -> TSWPoints {
    let wrapper = TSWPoints(
        geometry: TSWGeometry(geometry: value.geometry),
        material: TSWMaterial(material: value.material),
    )
    wrapper.object = value
    return wrapper
}

@MainActor
func tswWrapInstancedMesh(_ value: InstancedMesh) -> TSWInstancedMesh {
    let wrapper = TSWInstancedMesh(
        geometry: TSWGeometry(geometry: value.geometry),
        material: TSWMaterial(material: value.material),
        count: value.count,
    )
    wrapper.object = value
    return wrapper
}

@objc(TSWLUTParameters)
@MainActor
public final class TSWLUTParameters: TSWColorGradingParams {
    override init(storage: ColorGradingParams) { super.init(storage: storage) }
    public override init() { super.init() }
}

@objc(TSWColorGradingParameters)
@MainActor
public final class TSWColorGradingParameters: TSWColorGradingParams {
    override init(storage: ColorGradingParams) { super.init(storage: storage) }
    public override init() { super.init() }
}

@objc(TSWInspectorTabController)
@MainActor
public final class TSWInspectorTabController: NSObject {
    public override init() { super.init() }
}

@objc(TSWProfilerInspectorHost)
@MainActor
public final class TSWProfilerInspectorHost: NSObject {
    public override init() { super.init() }
}

@objc(TSWTSLGraphMaterialFunction)
@MainActor
public final class TSWTSLGraphMaterialFunction: NSObject {
    var storage: TSLGraphMaterialFunction?
    init(storage: @escaping TSLGraphMaterialFunction) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = nil
        super.init()
    }
    @objc(applyMaterial:) public func apply(_ material: AnyObject) {
        if let material = material as? NodeMaterial, let storage {
            storage(material)
        }
    }
}
