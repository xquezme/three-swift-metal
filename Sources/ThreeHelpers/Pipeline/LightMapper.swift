import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal
import ThreeTextures

/// Accumulates irradiance samples into an offscreen lightmap texture.
///
/// ```js
/// const mapper = new LightMapper( renderer, 256, irradianceNode );
/// mapper.addObjects( meshes );
/// mapper.update( 1 );
/// ```
///
/// ```swift
/// let mapper = LightMapper(renderer: renderer, size: 256)
/// mapper.addObjects(meshes)
/// mapper.update()
/// ```
@MainActor
public final class LightMapper {
    public typealias IrradianceNode = @MainActor (Vector3, Vector3, CGFloat) -> Vector4

    public let renderer: MetalRenderer
    public let size: Int
    public var irradianceNode: IrradianceNode?
    public var samples = 0
    public var texture: Texture
    public var accumulation: MetalRenderTarget?
    public var renderTarget: MetalRenderTarget?
    public var scene = Scene()
    public var camera = OrthographicCamera(-1, 1, 1, -1, 0, 1)
    public var objects: [Mesh] = []
    public var proxies: [Mesh] = []
    public var frontMaterial: ShaderMaterial
    public var backMaterial: ShaderMaterial
    public var jitter = Vector2()
    public var sample: CGFloat = 0
    public var lights: [Light]

    public init(
        renderer: MetalRenderer,
        size: Int,
        irradianceNode: IrradianceNode? = nil,
        lights: [Light] = [],
    ) {
        self.renderer = renderer
        self.size = max(1, size)
        self.irradianceNode = irradianceNode
        self.lights = lights
        let accumulationTarget = try? MetalRenderTarget(
            width: self.size,
            height: self.size,
            pixelFormat: .rgba16Float,
            depthFormat: .invalid,
        )
        let outputTarget = try? MetalRenderTarget(
            width: self.size,
            height: self.size,
            pixelFormat: .rgba16Float,
            depthFormat: .invalid,
        )
        accumulation = accumulationTarget
        renderTarget = outputTarget
        texture = outputTarget?.texture ?? Texture()
        texture.channel = 1
        frontMaterial = ShaderMaterial()
        frontMaterial.name = "LightMapper.front"
        backMaterial = ShaderMaterial()
        backMaterial.name = "LightMapper.back"
        backMaterial.side = BackSide
    }

    /// Registers meshes to bake by adding proxy meshes to the bake scene.
    public func addObjects(_ objects: [Mesh]) {
        for object in objects {
            let proxy = Mesh(object.geometry, object.material.side == BackSide ? backMaterial : frontMaterial)
            proxy.matrixAutoUpdate = false
            scene.add(proxy)
            self.objects.append(object)
            proxies.append(proxy)
        }
    }

    /// Renders one or more accumulation samples and resolves the lightmap target.
    public func update(samples: Int = 1) {
        guard let accumulation else { return }
        let previous = renderer.renderTarget
        renderer.setRenderTarget(accumulation)
        renderer.render(scene, camera)
        renderer.setRenderTarget(previous)
        for (index, object) in self.objects.enumerated() {
            object.updateWorldMatrix(true, false)
            if index < proxies.count {
                proxies[index].matrix.copy(object.matrixWorld)
                proxies[index].matrixWorld.copy(object.matrixWorld)
            }
        }
        self.samples += max(1, samples)
        self.sample = CGFloat(self.samples)
        if let renderTarget {
            renderer.setRenderTarget(renderTarget)
            renderer.render(scene, camera)
            renderer.setRenderTarget(previous)
        }
    }

    /// Resets accumulated samples.
    public func reset() {
        samples = 0
        sample = 0
    }

    /// Releases targets and bake materials.
    public func dispose() {
        accumulation?.texture.dispose()
        renderTarget?.texture.dispose()
        accumulation = nil
        renderTarget = nil
        frontMaterial.dispose()
        backMaterial.dispose()
        objects.removeAll()
        proxies.removeAll()
    }
}
