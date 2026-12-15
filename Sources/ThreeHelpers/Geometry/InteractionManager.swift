import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeObjects
import ThreeRenderMetal

/// Projects registered object transforms into viewport matrices for HTML overlay alignment.
///
/// ```js
/// const interactions = new InteractionManager();
/// interactions.connect( renderer, camera );
/// interactions.add( mesh );
/// interactions.update();
/// ```
///
/// ```swift
/// let interactions = InteractionManager()
/// interactions.connect(renderer: renderer, camera: camera)
/// interactions.add(mesh)
/// interactions.update()
/// ```
@MainActor
public final class InteractionManager {
    public var objects: [Object3D] = []
    public var camera: Camera?
    public var renderer: MetalRenderer?
    public var viewportSize = Vector2(1, 1)
    public private(set) var transforms: [ObjectIdentifier: Matrix4] = [:]

    public init() {}

    @discardableResult
    public func add(_ objects: Object3D...) -> InteractionManager {
        for object in objects where !self.objects.contains(where: { $0 === object }) {
            self.objects.append(object)
        }
        return self
    }

    @discardableResult
    public func remove(_ objects: Object3D...) -> InteractionManager {
        for object in objects {
            self.objects.removeAll { $0 === object }
            transforms.removeValue(forKey: ObjectIdentifier(object))
        }
        return self
    }

    public func connect(renderer: MetalRenderer, camera: Camera) {
        self.renderer = renderer
        self.camera = camera
    }

    /// Computes viewport-projected matrices for registered objects.
    public func update() {
        guard let camera else { return }
        let width = viewportSize.x
        let height = viewportSize.y
        var viewport = Matrix4()
        viewport.set(
            width / 2,
            0,
            0,
            width / 2,
            0,
            -height / 2,
            0,
            height / 2,
            0,
            0,
            1,
            0,
            0,
            0,
            0,
            1,
        )
        for object in objects {
            guard let mesh = object as? Mesh else { continue }
            if mesh.geometry.boundingBox == nil {
                mesh.geometry.computeBoundingBox()
            }
            guard let box = mesh.geometry.boundingBox else { continue }
            var size = Vector3()
            box.getSize(&size)
            var pixelToLocal = Matrix4()
            let elemW: CGFloat = max(1, width)
            let elemH: CGFloat = max(1, height)
            pixelToLocal.set(
                size.x / elemW,
                0,
                0,
                -size.x / 2,
                0,
                -size.y / elemH,
                0,
                size.y / 2,
                0,
                0,
                1,
                box.max.z,
                0,
                0,
                0,
                1,
            )
            object.updateMatrixWorld()
            var mvp = Matrix4()
            mvp.multiplyMatrices(camera.projectionMatrix, camera.matrixWorldInverse)
            mvp.multiply(object.matrixWorld)
            mvp.multiply(pixelToLocal)
            mvp.premultiply(viewport)
            transforms[ObjectIdentifier(object)] = mvp
        }
    }

    /// Clears registered renderer/camera references and cached transforms.
    public func disconnect() {
        camera = nil
        renderer = nil
        transforms.removeAll()
    }
}
