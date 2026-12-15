import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWUnwrapUVsOptions)
@MainActor
public final class TSWUnwrapUVsOptions: NSObject {
    var value = UnwrapUVsOptions()
    public override init() { super.init() }
    @objc public var attribute: String {
        get { value.attribute }
        set { value.attribute = newValue }
    }
    @objc public var mode: String {
        get { value.mode }
        set { value.mode = newValue }
    }
    @objc public var resolution: Int {
        get { value.resolution }
        set { value.resolution = newValue }
    }
    @objc public var padding: Int {
        get { value.padding }
        set { value.padding = newValue }
    }
    @objc public var texelsPerUnit: CGFloat {
        get { value.texelsPerUnit }
        set { value.texelsPerUnit = newValue }
    }
    @objc public var useInputUVs: Bool {
        get { value.useInputUVs }
        set { value.useInputUVs = newValue }
    }
}

@objc(TSWUnwrapUVsResult)
@MainActor
public final class TSWUnwrapUVsResult: NSObject {
    let value: UnwrapUVsResult
    init(value: UnwrapUVsResult) {
        self.value = value
        super.init()
    }
    @objc public var attribute: String { value.attribute }
    @objc public var resolution: Int { value.resolution }
    @objc public var padding: Int { value.padding }
    @objc public var chartCount: Int { value.charts.count }
    @objc public var meshCount: Int { value.meshes.count }
    @objc public var excludedFaces: Int { value.warnings.excludedFaces }
    @objc public var tinyFaces: Int { value.warnings.tinyFaces }
    @objc public var singleTriangleCharts: Int { value.warnings.singleTriangleCharts }
}

@objc(TSWUnwrapUVs)
@MainActor
public final class TSWUnwrapUVs: NSObject {
    @objc(unwrapRoot:options:) public static func unwrap(
        _ root: TSWObject3D,
        options: TSWUnwrapUVsOptions,
    ) -> TSWUnwrapUVsResult? {
        unwrapUVs(root.object, options: options.value).map(TSWUnwrapUVsResult.init(value:))
    }
}
