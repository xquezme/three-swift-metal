import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeMath
import ThreeNodes
import ThreeTextures

@MainActor
@Suite("TSLTAAUtilsDepth")
struct TSLTAAUtilsDepthTests {
    @Test("Depth sampling and reprojection nodes build")
    func depthNodes() throws {
        let depth = DataTexture(TypedArray.uint8([UInt8](repeating: 255, count: 4)), 1, 1)
        let depthNode = TextureNode(depth, uvNode: uv())
        let current = sampleCurrentDepth(depthNode, vec2(float(0.5), float(0.5)), near: 0.1, far: 100)
        let material = NodeMaterial()
        material.colorNode = vec3(
            current.values["closestDepth"]!,
            current.values["farthestDepth"]!,
            current.values["closestPositionTexel"]!.x,
        )
        #expect(try material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)

        let mat4 = uniform(Matrix4())
        let prev = samplePreviousDepth(
            depthNode,
            uv(),
            previousCameraProjectionMatrixInverse: mat4,
            previousCameraWorldMatrix: mat4,
            cameraWorldMatrixInverse: mat4,
            cameraNearFar: vec2(0.1, 100),
        )
        let material2 = NodeMaterial()
        material2.colorNode = vec3(prev)
        #expect(try material2.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)
        #expect(
            taaCurrentDepthStructType.membersLayout.map(\.name) == [
                "closestDepth", "closestPositionTexel", "farthestDepth",
            ]
        )
    }
}
