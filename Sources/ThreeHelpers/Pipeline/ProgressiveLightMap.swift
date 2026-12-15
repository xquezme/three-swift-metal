import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal
import ThreeTextures

/// Accumulates a progressive lightmap over semi-static scene objects.
///
/// ```js
/// const lightMap = new ProgressiveLightMap( renderer );
/// lightMap.addObjectsToLightMap( [ mesh, light ] );
/// lightMap.update( camera );
/// ```
///
/// ```swift
/// let lightMap = ProgressiveLightMap(renderer: renderer)
/// lightMap.addObjectsToLightMap([mesh, light])
/// lightMap.update(camera: camera)
/// ```
@MainActor
public final class ProgressiveLightMap {
    /// A mesh registered for lightmap accumulation.
    public struct Container {
        public var object: Object3D
        public var originalMaterial: Material?
        public var originalParent: Object3D?
        public var originalFrustumCulled: Bool
    }

    public let renderer: MetalRenderer
    public let res: Int
    public var lightMapContainers: [Container] = []
    public let scene = Scene()
    public var buffer1Active = false
    public var firstUpdate = true
    public var labelMesh: Mesh?
    public var blurringPlane: Mesh?
    public var progressiveLightMap1: MetalRenderTarget?
    public var progressiveLightMap2: MetalRenderTarget?
    public var uvMat: ShaderMaterial?
    public var uvBoxes: [Vector4] = []
    public var blendWindow: CGFloat = 100

    public init(renderer: MetalRenderer, res: Int = 1024) {
        self.renderer = renderer
        self.res = max(1, res)
        progressiveLightMap1 = try? MetalRenderTarget(
            width: self.res,
            height: self.res,
            pixelFormat: .rgba16Float,
            depthFormat: .depth32Float,
        )
        progressiveLightMap2 = try? MetalRenderTarget(
            width: self.res,
            height: self.res,
            pixelFormat: .rgba16Float,
            depthFormat: .depth32Float,
        )
        progressiveLightMap2?.texture.channel = 1
        let material = ShaderMaterial()
        material.name = "ProgressiveLightMap.uvMat"
        material.uniforms["previousShadowMap"] = Uniform(progressiveLightMap1?.texture ?? Texture())
        material.uniforms["averagingWindow"] = Uniform(CGFloat(blendWindow))
        uvMat = material
    }

    /// Registers objects and lights for progressive lightmap accumulation.
    public func addObjectsToLightMap(_ objects: [Object3D]) {
        let padding = 3 / CGFloat(res)
        uvBoxes = []
        let columns = max(1, Int(ceil(sqrt(Double(max(objects.count, 1))))))
        for (index, object) in objects.enumerated() {
            if object is Light {
                object.parent?.remove(object)
                scene.add(object)
                continue
            }
            guard let mesh = object as? Mesh else { continue }
            if mesh.geometry.attributes["uv"] == nil {
                continue
            }
            if mesh.geometry.attributes["normal"] == nil {
                continue
            }
            let cell = 1 / CGFloat(columns)
            let column = index % columns
            let row = index / columns
            let offsetX = CGFloat(column) * cell
            let offsetY = CGFloat(row) * cell
            if let uv = mesh.geometry.attributes["uv"] as? BufferAttribute {
                var packed: [CGFloat] = []
                packed.reserveCapacity(uv.count * 2)
                for i in 0..<uv.count {
                    packed.append((offsetX + padding) + uv.getX(i) * (cell - 2 * padding))
                    packed.append((offsetY + padding) + uv.getY(i) * (cell - 2 * padding))
                }
                mesh.geometry.setAttribute("uv1", Float32BufferAttribute(packed, 2))
            }
            let material = mesh.material
            if let standard = material as? MeshStandardMaterial {
                standard.lightMap = progressiveLightMap2?.texture
                standard.dithering = true
            } else if let lambert = material as? MeshLambertMaterial {
                lambert.lightMap = progressiveLightMap2?.texture
                lambert.dithering = true
            } else if let phong = material as? MeshPhongMaterial {
                phong.lightMap = progressiveLightMap2?.texture
                phong.dithering = true
            }
            mesh.castShadow = true
            mesh.receiveShadow = true
            mesh.renderOrder = 1000 + index
            uvBoxes.append(Vector4(offsetX, offsetY, cell, cell))
            lightMapContainers.append(
                Container(
                    object: mesh,
                    originalMaterial: mesh.material,
                    originalParent: mesh.parent,
                    originalFrustumCulled: mesh.frustumCulled,
                )
            )
            if blurringPlane == nil {
                let planeMaterial = MeshBasicMaterial()
                planeMaterial.depthTest = false
                planeMaterial.transparent = true
                blurringPlane = Mesh(PlaneGeometry(2, 2), planeMaterial)
            }
        }
    }

    /// Renders one accumulation step into the active lightmap target.
    public func update(camera: Camera, blendWindow: CGFloat = 100, blurEdges: Bool = true) {
        self.blendWindow = blendWindow
        guard !lightMapContainers.isEmpty else { return }
        for container in lightMapContainers {
            container.object.parent?.remove(container.object)
            if let parent = container.originalParent {
                parent.add(container.object)
            }
            scene.add(container.object)
            container.object.frustumCulled = false
        }
        firstUpdate = false
        let target = buffer1Active ? progressiveLightMap2 : progressiveLightMap1
        buffer1Active.toggle()
        if let blurringPlane {
            blurringPlane.visible = blurEdges
        }
        if let uvMat {
            uvMat.uniforms["averagingWindow"] = Uniform(blendWindow)
            uvMat.uniforms["previousShadowMap"] = Uniform(
                (buffer1Active ? progressiveLightMap2?.texture : progressiveLightMap1?.texture) ?? Texture()
            )
        }
        if let target {
            let previous = renderer.renderTarget
            renderer.setRenderTarget(target)
            renderer.render(scene, camera)
            renderer.setRenderTarget(previous)
        }
        for container in lightMapContainers {
            container.object.parent?.remove(container.object)
            if let parent = container.originalParent {
                parent.add(container.object)
            }
            container.object.frustumCulled = container.originalFrustumCulled
        }
    }

    /// Shows or hides a debug plane displaying the accumulated lightmap.
    public func showDebugLightmap(_ visible: Bool, position: Vector3? = nil) {
        guard !lightMapContainers.isEmpty else { return }
        if let labelMesh {
            labelMesh.visible = visible
            if let position {
                labelMesh.position.copy(position)
            }
            return
        }
        let material = MeshBasicMaterial()
        material.map = progressiveLightMap2?.texture
        material.depthTest = false
        let mesh = Mesh(PlaneGeometry(1, 1), material)
        mesh.visible = visible
        if let position {
            mesh.position.copy(position)
        }
        let parent = lightMapContainers[0].originalParent ?? scene
        parent.add(mesh)
        labelMesh = mesh
    }

    /// Disposes render targets, debug objects, and material references.
    public func dispose() {
        for container in lightMapContainers {
            container.object.parent?.remove(container.object)
            if let parent = container.originalParent {
                parent.add(container.object)
            }
            container.object.frustumCulled = container.originalFrustumCulled
            if let material = container.originalMaterial {
                (container.object as? Mesh)?.material = material
            }
        }
        lightMapContainers.removeAll()
        if let label = labelMesh {
            label.parent?.remove(label)
            label.geometry.dispose()
            label.material.dispose()
        }
        labelMesh = nil
        blurringPlane?.geometry.dispose()
        blurringPlane?.material.dispose()
        blurringPlane = nil
        progressiveLightMap1?.texture.dispose()
        progressiveLightMap2?.texture.dispose()
        progressiveLightMap1 = nil
        progressiveLightMap2 = nil
        uvMat?.dispose()
        uvMat = nil
    }
}
