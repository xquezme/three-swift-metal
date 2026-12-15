#if canImport(Metal)
    import Metal
    import Testing
    import ThreeCore
    import ThreeGeometries
    import ThreeMaterials
    import ThreeMath
    import ThreeObjects
    import ThreeRenderMetal
    import ThreeSnapshotTesting
    import CoreGraphics

    @MainActor
    @Suite("ShaderMaterialSnapshots")
    struct ShaderMaterialSnapshotTests {
        @Test("ShaderMaterial scene snapshot")
        func shaderScene() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(
                offscreenWidth: 1024,
                offscreenHeight: 1024,
                parameters: .init(antialias: true),
            )
            let scene = Scene()
            scene.background = Color(0, 0.25, 0.5)

            let vertexShader = """
                varying vec2 vUv;
                varying vec3 vNormal;
                void main() {
                    vUv = uv;
                    vNormal = normalMatrix * normal;
                    gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
                }
                """
            let fragmentShader = """
                uniform vec4 tint;
                uniform float shade;
                varying vec2 vUv;
                varying vec3 vNormal;
                void main() {
                    float facing = vNormal.z * shade;
                    gl_FragColor = vec4(tint.rgb * facing, tint.a);
                }
                """
            let left = ShaderMaterial(
                parameters: .init(
                    uniforms: [
                        "tint": Uniform(Vector4(1, 0, 0, 1)),
                        "shade": Uniform(CGFloat(1)),
                    ],
                    vertexShader: vertexShader,
                    fragmentShader: fragmentShader,
                )
            )
            let leftMesh = Mesh(BoxGeometry(1, 1, 1), left)
            leftMesh.position.set(-0.9, 0, 0)
            leftMesh.rotation.y = 0.5
            leftMesh.rotation.x = 0.3

            let right = ShaderMaterial(
                parameters: .init(
                    uniforms: [
                        "tint": Uniform(Vector4(0, 0.4, 1, 1)),
                        "shade": Uniform(CGFloat(1)),
                    ],
                    vertexShader: vertexShader,
                    fragmentShader: fragmentShader,
                )
            )
            let rightMesh = Mesh(BoxGeometry(1, 1, 1), right)
            rightMesh.position.set(0.9, 0.2, -1.5)
            rightMesh.scale.set(1.2, 1.2, 1.2)

            scene.add(leftMesh, rightMesh)

            let camera = PerspectiveCamera(45, 1, 0.1, 100)
            camera.position.set(0, 0, 6)
            renderer.render(scene, camera)
            let readback = try await renderer.readPixels()
            let bitmap = SnapshotBitmap(width: readback.width, height: readback.height, pixels: readback.pixels)
            let store = SnapshotStore.standard(file: #filePath)
            try store.verify(
                bitmap,
                named: "shader-material-scene",
                module: "ThreeRenderMetalTests",
                file: #filePath,
            )
        }
    }
#endif
