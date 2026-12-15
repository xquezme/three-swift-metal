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
    private func meshesTransform(
        _ position: Vector3 = Vector3(0, 0, 0),
        _ rotation: Vector3 = Vector3(0, 0, 0),
        _ scale: Vector3 = Vector3(1, 1, 1),
    ) -> Matrix4 {
        var quaternion = Quaternion()
        quaternion.setFromEuler(Euler(rotation.x, rotation.y, rotation.z))
        var matrix = Matrix4()
        matrix.compose(position, quaternion, scale)
        return matrix
    }

    @MainActor
    @Suite("Instanced and batched snapshots")
    struct InstancedBatchedSnapshotTests {
        private func save(_ readback: MetalReadback, named name: String) throws {
            let bitmap = SnapshotBitmap(width: readback.width, height: readback.height, pixels: readback.pixels)
            let store = SnapshotStore.standard(file: #filePath)
            try store.verify(
                bitmap,
                named: name,
                module: "ThreeRenderMetalTests",
                file: #filePath,
            )
        }

        private func lookAtCamera(position: Vector3, target: Vector3) -> PerspectiveCamera {
            let camera = PerspectiveCamera(45, 1, 0.1, 100)
            camera.position.copy(position)
            camera.lookAt(target)
            return camera
        }

        @Test("Instanced scene snapshot")
        func instancedScene() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(
                offscreenWidth: 1024,
                offscreenHeight: 1024,
                parameters: .init(antialias: true),
            )
            renderer.shadowMap.enabled = true
            renderer.shadowMap.type = .pcf
            let scene = Scene()
            scene.background = Color(0.02, 0.03, 0.06)

            let floor = Mesh(
                PlaneGeometry(6, 6),
                MeshStandardMaterial(parameters: .init(color: 0x8090a8, roughness: 0.95, metalness: 0)),
            )
            floor.rotation.x = -CGFloat.pi / 2
            floor.position.y = -0.9
            floor.receiveShadow = true
            scene.add(floor)

            let material = MeshStandardMaterial(parameters: .init(color: 0xffffff, roughness: 0.45, metalness: 0.15))
            let geometry = BoxGeometry(0.65, 0.65, 0.65)
            let instances = InstancedMesh(geometry, material, 5)
            let transforms = [
                meshesTransform(Vector3(-1.2, -0.45, 0.2), Vector3(0.3, 0.5, 0)),
                meshesTransform(Vector3(0, -0.45, 0), Vector3(0, 0.7, 0.15)),
                meshesTransform(Vector3(1.2, -0.45, 0.15), Vector3(0.2, 0.4, 0)),
                meshesTransform(Vector3(-0.65, 0.25, -0.55), Vector3(0.25, 0.6, 0), Vector3(0.85, 0.85, 0.85)),
                meshesTransform(Vector3(0.65, 0.25, -0.45), Vector3(0.1, 0.5, 0.2), Vector3(0.85, 0.85, 0.85)),
            ]
            let colors: [Color] = [
                Color(0xd94f2b),
                Color(0x2fa7a0),
                Color(0xe0c060),
                Color(0x3f6fd8),
                Color(0x9a4fd0),
            ]
            for index in transforms.indices {
                instances.setMatrixAt(index, transforms[index])
                instances.setColorAt(index, colors[index])
            }
            instances.instanceMatrix.needsUpdate = true
            instances.instanceColor?.needsUpdate = true
            instances.castShadow = true
            instances.computeBoundingSphere()
            scene.add(instances)

            scene.add(AmbientLight(0xffffff, 0.18))
            scene.add(HemisphereLight(0x88bbff, 0x442200, 0.3))
            let key = DirectionalLight(0xfff2dc, 1.6)
            key.position.set(3, 4.5, 2.5)
            key.castShadow = true
            key.shadow.mapSize.set(512, 512)
            scene.add(key)

            renderer.render(scene, lookAtCamera(position: Vector3(0, 1.15, 5.2), target: Vector3(0, -0.15, 0)))
            try save(try await renderer.readPixels(), named: "instanced-scene")
        }

        @Test("Batched scene snapshot")
        func batchedScene() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(
                offscreenWidth: 1024,
                offscreenHeight: 1024,
                parameters: .init(antialias: true),
            )
            renderer.shadowMap.enabled = true
            renderer.shadowMap.type = .pcf
            let scene = Scene()
            scene.background = Color(0.02, 0.03, 0.06)

            let floor = Mesh(
                PlaneGeometry(6, 6),
                MeshStandardMaterial(parameters: .init(color: 0x8090a8, roughness: 0.95, metalness: 0)),
            )
            floor.rotation.x = -CGFloat.pi / 2
            floor.position.y = -0.9
            floor.receiveShadow = true
            scene.add(floor)

            let material = MeshStandardMaterial(parameters: .init(color: 0xffffff, roughness: 0.5, metalness: 0.1))
            let batched = BatchedMesh(12, 4000, 8000, material)
            let boxId = try batched.addGeometry(BoxGeometry(0.7, 0.7, 0.7))
            let sphereId = try batched.addGeometry(SphereGeometry(0.42, 24, 12))
            let torusId = try batched.addGeometry(TorusGeometry(0.36, 0.14, 12, 24))
            let entries: [(Int, Matrix4, Color)] = [
                (boxId, meshesTransform(Vector3(-1.15, -0.42, 0.15), Vector3(0.3, 0.55, 0)), Color(0xd94f2b)),
                (sphereId, meshesTransform(Vector3(0, -0.45, 0)), Color(0x2fa7a0)),
                (torusId, meshesTransform(Vector3(1.1, -0.35, 0.1), Vector3(0.5, 0.3, 0.2)), Color(0xe0c060)),
                (
                    boxId,
                    meshesTransform(Vector3(-0.55, 0.32, -0.55), Vector3(0.2, 0.7, 0), Vector3(0.8, 0.8, 0.8)),
                    Color(0x3f6fd8),
                ),
                (
                    sphereId, meshesTransform(Vector3(0.55, 0.3, -0.45), Vector3(), Vector3(0.8, 0.8, 0.8)),
                    Color(0x9a4fd0),
                ),
            ]
            for entry in entries {
                let instanceId = try batched.addInstance(entry.0)
                try batched.setMatrixAt(instanceId, entry.1)
                try batched.setColorAt(instanceId, entry.2)
            }
            batched.castShadow = true
            batched.computeBoundingSphere()
            scene.add(batched)

            scene.add(AmbientLight(0xffffff, 0.18))
            scene.add(HemisphereLight(0x88bbff, 0x442200, 0.3))
            let key = DirectionalLight(0xfff2dc, 1.6)
            key.position.set(3, 4.5, 2.5)
            key.castShadow = true
            key.shadow.mapSize.set(512, 512)
            scene.add(key)

            renderer.render(scene, lookAtCamera(position: Vector3(0, 1.15, 5.2), target: Vector3(0, -0.15, 0)))
            try save(try await renderer.readPixels(), named: "batched-scene")
        }
    }
#endif
