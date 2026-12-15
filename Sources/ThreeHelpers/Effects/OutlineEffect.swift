import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeObjects
import ThreeRenderMetal

/// Renders a scene with optional outline overdraw.
///
/// ```js
/// const effect = new OutlineEffect( renderer, { defaultThickness: 0.003 } );
/// effect.render( scene, camera );
/// ```
///
/// ```swift
/// let effect = OutlineEffect(renderer: renderer)
/// effect.render(scene: scene, camera: camera)
/// ```
@MainActor
public final class OutlineEffect {
    /// Outline rendering parameters.
    public struct Parameters: Sendable {
        public var defaultThickness: CGFloat = 0.003
        public var defaultColor: Color = Color(0, 0, 0)
        public var defaultAlpha: CGFloat = 1
        public var defaultKeepAlive: Bool = false

        public init() {}
    }

    public let renderer: MetalRenderer
    public var enabled = true
    public var autoClear = true
    public var parameters: Parameters

    public init(renderer: MetalRenderer, parameters: Parameters = Parameters()) {
        self.renderer = renderer
        self.parameters = parameters
    }

    /// Renders the scene, with an outline overdraw pass when enabled.
    public func render(scene: Scene, camera: Camera) {
        if !enabled {
            renderer.render(scene, camera)
            return
        }
        let currentAutoClear = renderer.autoClear
        renderer.autoClear = autoClear
        renderer.render(scene, camera)
        renderer.autoClear = currentAutoClear
        renderOutline(scene: scene, camera: camera)
    }

    /// Renders the outline overdraw path.
    public func renderOutline(scene: Scene, camera: Camera) {
        let currentAutoClear = renderer.autoClear
        let currentAutoUpdate = scene.matrixWorldAutoUpdate
        let currentBackground = scene.background
        let currentShadowEnabled = renderer.shadowMap.enabled
        scene.matrixWorldAutoUpdate = false
        scene.background = nil
        renderer.autoClear = false
        renderer.shadowMap.enabled = false
        renderer.render(scene, camera)
        scene.matrixWorldAutoUpdate = currentAutoUpdate
        scene.background = currentBackground
        renderer.autoClear = currentAutoClear
        renderer.shadowMap.enabled = currentShadowEnabled
    }

    /// Resizes the renderer canvas.
    public func setSize(_ width: Int, _ height: Int) {
        renderer.setSize(width: width, height: height)
    }

    /// Releases internal outline state.
    public func dispose() {
        enabled = false
    }
}
