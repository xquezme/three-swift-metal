import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

/// A camera-space lens flare composed of additive flare elements.
///
/// Each ``LensflareElement`` is drawn as a screen-aligned additive sprite along
/// the line from the flare position through the viewport center.
///
/// ```js
/// const lensflare = new Lensflare();
/// lensflare.addElement( new LensflareElement( textureFlare0, 512, 0 ) );
/// ```
///
/// ```swift
/// let lensflare = Lensflare()
/// lensflare.addElement(LensflareElement(texture: textureFlare0, size: 512, distance: 0))
/// ```
@MainActor
open class Lensflare: Mesh {
    /// Whether this object is a lens flare.
    public let isLensflare: Bool = true
    /// The flare elements added to this lens flare.
    public private(set) var elements: [LensflareElement] = []
    private var flareSprites: [Sprite] = []
    private var flareViewportSize: CGFloat = 512

    public required init() {
        super.init()
        geometry = PlaneGeometry(1, 1)
        let hiddenMaterial = MeshBasicMaterial()
        hiddenMaterial.opacity = 0
        hiddenMaterial.transparent = true
        material = hiddenMaterial
        type = "Lensflare"
        frustumCulled = false
        renderOrder = Int.max
        onBeforeRender = { [weak self] _, _, cameraValue, _, _, _ in
            guard let self, let camera = cameraValue as? Camera else { return }
            self.updateSprites(for: camera)
        }
    }

    /// Adds a flare element to this lens flare.
    public func addElement(_ element: LensflareElement) {
        elements.append(element)
        let spriteMaterial = SpriteMaterial()
        spriteMaterial.map = element.texture
        spriteMaterial.color.copy(element.color)
        spriteMaterial.blending = AdditiveBlending
        spriteMaterial.transparent = true
        spriteMaterial.depthTest = false
        spriteMaterial.depthWrite = false
        spriteMaterial.sizeAttenuation = false
        let sprite = Sprite(spriteMaterial)
        sprite.frustumCulled = false
        sprite.renderOrder = Int.max
        sprite.visible = false
        flareSprites.append(sprite)
        add(sprite)
    }

    /// Sets the reference viewport height used to convert element pixel sizes.
    public func setViewportHeight(_ height: CGFloat) {
        flareViewportSize = max(1, height)
    }

    /// Updates the additive flare sprites for a camera.
    public func updateSprites(for camera: Camera) {
        guard camera.parent == nil || camera.matrixWorldAutoUpdate else { return }
        if camera.parent == nil && camera.matrixWorldAutoUpdate { camera.updateMatrixWorld() }
        updateMatrixWorld(true)
        let worldPosition = Vector4(matrixWorld.elements[12], matrixWorld.elements[13], matrixWorld.elements[14], 1)
        var viewPosition = Vector4(worldPosition.x, worldPosition.y, worldPosition.z, 1)
        viewPosition.applyMatrix4(camera.matrixWorldInverse)
        if viewPosition.z > 0 {
            for sprite in flareSprites { sprite.visible = false }
            return
        }
        var clip = Vector4(viewPosition.x, viewPosition.y, viewPosition.z, viewPosition.w)
        clip.applyMatrix4(camera.projectionMatrix)
        let w = clip.w == 0 ? 1 : clip.w
        let sourceX = clip.x / w
        let sourceY = clip.y / w
        let sourceZ = clip.z / w
        for (index, element) in elements.enumerated() where index < flareSprites.count {
            let sprite = flareSprites[index]
            let screenX = sourceX - sourceX * 2 * element.distance
            let screenY = sourceY - sourceY * 2 * element.distance
            var ndc = Vector3(screenX, screenY, sourceZ)
            ndc.applyMatrix4(camera.projectionMatrixInverse)
            ndc.applyMatrix4(camera.matrixWorld)
            sprite.position.copy(ndc)
            let size = element.size / flareViewportSize
            sprite.scale.set(size, size, 1)
            sprite.visible = true
            sprite.updateMatrixWorld(true)
        }
    }

    /// Releases flare resources.
    public override func dispose() {
        super.dispose()
        material.dispose()
        geometry.dispose()
        for sprite in flareSprites {
            sprite.material.dispose()
        }
        for element in elements {
            element.texture.dispose()
        }
    }
}
