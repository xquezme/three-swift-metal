import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath

/// A mesh that projects a planar shadow from a reference shadow-casting mesh.
///
/// ```js
/// const cubeShadow = new ShadowMesh( cube );
/// scene.add( cubeShadow );
/// ```
///
/// ```swift
/// let mesh = ShadowMesh(mesh: cube)
/// scene.add(mesh)
/// ```
@MainActor
@ThreeFlag("isShadowMesh")
public final class ShadowMesh: Mesh {
    /// The world matrix of the reference mesh.
    public var meshMatrix: Matrix4

    public required init() {
        meshMatrix = Matrix4()
        super.init()
        let shadowMaterial = MeshBasicMaterial()
        shadowMaterial.color.setHex(0x000000)
        shadowMaterial.transparent = true
        shadowMaterial.opacity = 0.6
        shadowMaterial.depthWrite = false
        shadowMaterial.stencilWrite = true
        shadowMaterial.stencilFunc = EqualStencilFunc
        shadowMaterial.stencilRef = 0
        shadowMaterial.stencilZPass = IncrementStencilOp
        material = shadowMaterial
        frustumCulled = false
        matrixAutoUpdate = false
    }

    /// Creates a shadow mesh for a reference mesh.
    public convenience init(mesh: Mesh) {
        self.init()
        geometry = mesh.geometry
        meshMatrix = mesh.matrixWorld
    }

    /// Projects the reference mesh onto a plane from a light position.
    public func update(plane: Plane, lightPosition4D: Vector4) {
        let dot =
            plane.normal.x * lightPosition4D.x
            + plane.normal.y * lightPosition4D.y
            + plane.normal.z * lightPosition4D.z
            + (-plane.constant * lightPosition4D.w)
        var shadowMatrix = Matrix4()
        var elements = [CGFloat](repeating: 0, count: 16)
        elements[0] = dot - lightPosition4D.x * plane.normal.x
        elements[4] = -lightPosition4D.x * plane.normal.y
        elements[8] = -lightPosition4D.x * plane.normal.z
        elements[12] = lightPosition4D.x * plane.constant
        elements[1] = -lightPosition4D.y * plane.normal.x
        elements[5] = dot - lightPosition4D.y * plane.normal.y
        elements[9] = -lightPosition4D.y * plane.normal.z
        elements[13] = lightPosition4D.y * plane.constant
        elements[2] = -lightPosition4D.z * plane.normal.x
        elements[6] = -lightPosition4D.z * plane.normal.y
        elements[10] = dot - lightPosition4D.z * plane.normal.z
        elements[14] = lightPosition4D.z * plane.constant
        elements[3] = -lightPosition4D.w * plane.normal.x
        elements[7] = -lightPosition4D.w * plane.normal.y
        elements[11] = -lightPosition4D.w * plane.normal.z
        elements[15] = dot + lightPosition4D.w * plane.constant
        shadowMatrix.elements = elements
        matrix.multiplyMatrices(shadowMatrix, meshMatrix)
    }
}
