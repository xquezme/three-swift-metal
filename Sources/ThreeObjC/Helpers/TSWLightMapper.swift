import Foundation
import ThreeSwift

@objc(TSWLightMapper)
@MainActor
public final class TSWLightMapper: NSObject {
    private let value: LightMapper
    @objc(initWithRenderer:size:) public init(renderer: TSWOffscreenRenderer, size: Int) {
        value = LightMapper(renderer: renderer.renderer!, size: size)
        super.init()
    }
    @objc public var size: Int { value.size }
    @objc public var samples: Int { value.samples }
    @objc public var texture: TSWTexture { TSWTexture(texture: value.texture) }
    @objc(addObjects:) public func addObjects(_ objects: [TSWMesh]) {
        value.addObjects(objects.map(\.mesh))
    }
    @objc(updateWithSamples:) public func update(_ samples: Int) { value.update(samples: samples) }
    @objc public func reset() { value.reset() }
    @objc public func dispose() { value.dispose() }
}
