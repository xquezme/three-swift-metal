import CoreGraphics
import Foundation
import ThreePostprocessing
import ThreeSwift

@objc(TSWSSRPassOutput)
@MainActor
public final class TSWSSRPassOutput: NSObject {
    @objc public static let defaultValue: Int = SSRPassOutput.default.rawValue
    @objc public static let ssr: Int = SSRPassOutput.ssr.rawValue
    @objc public static let beauty: Int = SSRPassOutput.beauty.rawValue
    @objc public static let depth: Int = SSRPassOutput.depth.rawValue
    @objc public static let normal: Int = SSRPassOutput.normal.rawValue
    @objc public static let metalness: Int = SSRPassOutput.metalness.rawValue
}

@objc(TSWSSRPass)
@MainActor
public final class TSWSSRPass: NSObject {
    let value: SSRPass
    @objc(initWithRenderer:scene:camera:width:height:) public init(
        renderer: TSWRenderer,
        scene: TSWScene,
        camera: TSWPerspectiveCamera,
        width: Int,
        height: Int,
    ) {
        value = SSRPass(
            renderer: renderer.renderer,
            scene: scene.scene,
            camera: camera.camera,
            width: width,
            height: height,
        )
        super.init()
    }
    @objc public var opacity: CGFloat {
        get { value.opacity }
        set { value.opacity = newValue }
    }
    @objc public var outputRawValue: Int {
        get { value.output.rawValue }
        set { if let mode = SSRPassOutput(rawValue: newValue) { value.output = mode } }
    }
    @objc public var maxDistance: CGFloat {
        get { value.maxDistance }
        set { value.maxDistance = newValue }
    }
    @objc public var thickness: CGFloat {
        get { value.thickness }
        set { value.thickness = newValue }
    }
    @objc public var blur: Bool {
        get { value.blur }
        set { value.blur = newValue }
    }
    @objc public var bouncing: Bool {
        get { value.bouncing }
        set { value.bouncing = newValue }
    }
    @objc public var selective: Bool { value.selective }
    @objc public var resolutionScale: CGFloat {
        get { value.resolutionScale }
        set { value.resolutionScale = newValue }
    }
    @objc public var selectedObjects: [TSWObject3D] {
        get { (value.selects ?? []).map(TSWObject3D.init(object:)) }
        set { value.selects = newValue.isEmpty ? nil : newValue.map(\.object) }
    }
    @objc(setSizeWidth:height:) public func setSize(width: Int, height: Int) {
        value.setSize(width: width, height: height)
    }
    @objc public func dispose() { value.dispose() }
}
