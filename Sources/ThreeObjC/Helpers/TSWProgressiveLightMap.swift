import Foundation
import ThreeSwift

@objc(TSWProgressiveLightMap)
@MainActor
public final class TSWProgressiveLightMap: NSObject {
    private let value: ProgressiveLightMap
    @objc(initWithRenderer:resolution:) public init(renderer: TSWOffscreenRenderer, resolution: Int) {
        value = ProgressiveLightMap(renderer: renderer.renderer!, res: resolution)
        super.init()
    }
    @objc public var resolution: Int { value.res }
    @objc public var firstUpdate: Bool { value.firstUpdate }
    @objc public var buffer1Active: Bool { value.buffer1Active }
    @objc public var containerCount: Int { value.lightMapContainers.count }
    @objc(addObjectsToLightMap:) public func addObjectsToLightMap(_ objects: [TSWObject3D]) {
        value.addObjectsToLightMap(objects.map { $0.object })
    }
    @objc(updateCamera:) public func update(camera: TSWPerspectiveCamera) {
        value.update(camera: camera.camera)
    }
    @objc(showDebugLightmapVisible:) public func showDebugLightmap(_ visible: Bool) {
        value.showDebugLightmap(visible)
    }
    @objc public func dispose() { value.dispose() }
}
