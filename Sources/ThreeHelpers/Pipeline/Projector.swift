import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// A legacy scene projector that flattens visible scene objects into renderable faces, lines, and sprites.
///
/// ```js
/// const projector = new Projector();
/// const data = projector.projectScene( scene, camera, true, true );
/// ```
///
/// ```swift
/// let projector = Projector()
/// let data = projector.projectScene(scene, camera, true, true)
/// ```
@MainActor
public final class Projector {
    /// The flattened scene projection result.
    public struct RenderData {
        public var objects: [RenderableObject] = []
        public var lights: [Light] = []
        public var elements: [Any] = []
    }

    public init() {}

    /// Projects visible scene objects for the given camera.
    public func projectScene(
        _ scene: Scene,
        _ camera: Camera,
        _ sortObjects: Bool = true,
        _ sortElements: Bool = true,
    ) -> RenderData {
        if scene.matrixWorldAutoUpdate { scene.updateMatrixWorld() }
        if camera.parent == nil && camera.matrixWorldAutoUpdate { camera.updateMatrixWorld() }
        var viewProjection = Matrix4()
        viewProjection.multiplyMatrices(camera.projectionMatrix, camera.matrixWorldInverse)
        let isPerspective = camera is PerspectiveCamera
        var data = RenderData()
        scene.traverseVisible { object in
            if let light = object as? Light {
                data.lights.append(light)
                return
            }
            if let mesh = object as? Mesh {
                let renderable = RenderableObject()
                renderable.object = mesh
                renderable.projection = isPerspective ? "perspective" : "orthographic"
                renderable.renderOrder = mesh.renderOrder
                data.objects.append(renderable)
                appendFaces(mesh: mesh, viewProjection: viewProjection, elements: &data.elements)
            } else if let line = object as? Line {
                let renderable = RenderableLine()
                renderable.renderOrder = line.renderOrder
                let geometry = line.geometry
                if let positions = geometry.attributes["position"] as? BufferAttribute {
                    let stride = renderableStride(geometry, index: geometry.index)
                    var i = 0
                    while i + 1 < positions.count {
                        let lineElement = RenderableLine()
                        lineElement.material = line.material
                        projectVertex(
                            &lineElement.v1,
                            positions,
                            i,
                            matrixWorld: line.matrixWorld,
                            viewProjection: viewProjection,
                        )
                        projectVertex(
                            &lineElement.v2,
                            positions,
                            i + 1,
                            matrixWorld: line.matrixWorld,
                            viewProjection: viewProjection,
                        )
                        lineElement.z = (lineElement.v1.positionScreen.z + lineElement.v2.positionScreen.z) / 2
                        lineElement.renderOrder = line.renderOrder
                        data.elements.append(lineElement)
                        i += stride
                    }
                }
                data.elements.append(renderable)
            } else if let sprite = object as? Sprite {
                let renderable = RenderableSprite()
                renderable.object = sprite
                renderable.material = sprite.material
                renderable.renderOrder = sprite.renderOrder
                var projected = Vector4(
                    sprite.matrixWorld.elements[12],
                    sprite.matrixWorld.elements[13],
                    sprite.matrixWorld.elements[14],
                    1,
                )
                projected.applyMatrix4(viewProjection)
                let invW = projected.w == 0 ? 1 : 1 / projected.w
                renderable.x = projected.x * invW
                renderable.y = projected.y * invW
                renderable.z = projected.z * invW
                renderable.rotation = sprite.material.rotation
                renderable.scale.set(sprite.scale.x, sprite.scale.y)
                data.elements.append(renderable)
            }
        }
        if sortObjects {
            data.objects.sort { $0.renderOrder == $1.renderOrder ? $0.z < $1.z : $0.renderOrder < $1.renderOrder }
        }
        if sortElements {
            data.elements.sort { elementA, elementB in
                let za = elementZ(elementA)
                let zb = elementZ(elementB)
                return za < zb
            }
        }
        return data
    }

    private func materialColor(_ material: Material) -> Color {
        if let basic = material as? MeshBasicMaterial { return basic.color }
        if let standard = material as? MeshStandardMaterial { return standard.color }
        if let line = material as? LineBasicMaterial { return line.color }
        if let points = material as? PointsMaterial { return points.color }
        return Color(0xffffff)
    }

    private func renderableStride(_ geometry: BufferGeometry, index: BufferAttribute?) -> Int {
        index == nil ? 2 : 1
    }

    private func elementZ(_ element: Any) -> CGFloat {
        if let face = element as? RenderableFace { return face.z }
        if let line = element as? RenderableLine { return line.z }
        if let sprite = element as? RenderableSprite { return sprite.z }
        return 0
    }

    private func appendFaces(mesh: Mesh, viewProjection: Matrix4, elements: inout [Any]) {
        let geometry = mesh.geometry
        guard let positions = geometry.attributes["position"] as? BufferAttribute else { return }
        let index = geometry.index
        let triangleCount = (index?.count ?? positions.count) / 3
        let material = mesh.material
        for triangle in 0..<triangleCount {
            let i0 = index.map { Int($0.getX(triangle * 3)) } ?? triangle * 3
            let i1 = index.map { Int($0.getX(triangle * 3 + 1)) } ?? triangle * 3 + 1
            let i2 = index.map { Int($0.getX(triangle * 3 + 2)) } ?? triangle * 3 + 2
            if i0 >= positions.count || i1 >= positions.count || i2 >= positions.count { continue }
            let face = RenderableFace()
            projectVertex(&face.v1, positions, i0, matrixWorld: mesh.matrixWorld, viewProjection: viewProjection)
            projectVertex(&face.v2, positions, i1, matrixWorld: mesh.matrixWorld, viewProjection: viewProjection)
            projectVertex(&face.v3, positions, i2, matrixWorld: mesh.matrixWorld, viewProjection: viewProjection)
            let vertexColors = geometry.attributes["color"] as? BufferAttribute
            let white = Color(0xffffff)
            let c1 = vertexColors.map { Color($0.getX(i0), $0.getY(i0), $0.getZ(i0)) } ?? white
            let c2 = vertexColors.map { Color($0.getX(i1), $0.getY(i1), $0.getZ(i1)) } ?? white
            let c3 = vertexColors.map { Color($0.getX(i2), $0.getY(i2), $0.getZ(i2)) } ?? white
            face.color.copy(c1)
            face.color2.copy(c2)
            face.color3.copy(c3)
            var edge1 = Vector3()
            var edge2 = Vector3()
            edge1.subVectors(face.v2.positionWorld, face.v1.positionWorld)
            edge2.subVectors(face.v3.positionWorld, face.v1.positionWorld)
            var normal = Vector3()
            normal.crossVectors(edge1, edge2)
            normal.normalize()
            face.normalModel = normal
            face.material = material
            face.z = (face.v1.positionScreen.z + face.v2.positionScreen.z + face.v3.positionScreen.z) / 3
            face.renderOrder = mesh.renderOrder
            elements.append(face)
        }
    }

    private func projectVertex(
        _ vertex: inout RenderableVertex,
        _ positions: BufferAttribute,
        _ index: Int,
        matrixWorld: Matrix4,
        viewProjection: Matrix4,
    ) {
        let position = Vector3(positions.getX(index), positions.getY(index), positions.getZ(index))
        vertex.position.copy(position)
        vertex.positionWorld.copy(position)
        vertex.positionWorld.applyMatrix4(matrixWorld)
        var screen = Vector4(vertex.positionWorld.x, vertex.positionWorld.y, vertex.positionWorld.z, 1)
        screen.applyMatrix4(viewProjection)
        let invW = screen.w == 0 ? 1 : 1 / screen.w
        vertex.positionScreen.set(screen.x * invW, screen.y * invW, screen.z * invW, screen.w)
        vertex.visible =
            screen.x * invW >= -1 && screen.x * invW <= 1
            && screen.y * invW >= -1 && screen.y * invW <= 1
            && screen.z * invW >= -1 && screen.z * invW <= 1
    }
}
