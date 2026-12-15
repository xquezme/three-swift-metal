#if canImport(Metal)
    import Metal
    import Testing
    import ThreeGeometries
    import ThreeMaterials
    import ThreeMath
    import ThreeObjects
    import ThreeRenderMetal

    @MainActor
    @Suite("Metal ray tracing", .enabled(if: MTLCreateSystemDefaultDevice()?.supportsRaytracing == true))
    struct MetalRayTracingTests {
        private func makeTraceScene() throws -> (MetalRayTracingScene, Scene, Mesh) {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let tracing = try MetalRayTracingScene(device: device)
            let mesh = Mesh(BoxGeometry(2, 2, 2), MeshBasicMaterial())
            let scene = Scene()
            scene.add(mesh)
            return (tracing, scene, mesh)
        }

        @Test("Builds acceleration structures and traces a ray to a box")
        func tracesBox() async throws {
            let (tracing, scene, mesh) = try makeTraceScene()
            try tracing.build(from: scene)
            #expect(tracing.isBuilt)
            #expect(tracing.instanceCount == 1)
            #expect(tracing.geometryCount == 1)
            #expect(tracing.triangleCount == 12)

            let hit = try #require(
                try await tracing.trace(
                    MetalRayTracingRay(
                        origin: Vector3(-5, 0, 0),
                        direction: Vector3(1, 0, 0),
                    )
                )
            )
            #expect(abs(hit.distance - 4) < 0.01)
            #expect(hit.instanceIndex == 0)
            #expect(hit.primitiveIndex >= 0 && hit.primitiveIndex < 12)
            #expect(hit.barycentricCoordinates.x >= 0 && hit.barycentricCoordinates.x <= 1)
            #expect(hit.barycentricCoordinates.y >= 0 && hit.barycentricCoordinates.y <= 1)
            #expect(tracing.mesh(atInstance: hit.instanceIndex) === mesh)

            let miss = try await tracing.trace(
                MetalRayTracingRay(
                    origin: Vector3(-5, 5, 0),
                    direction: Vector3(1, 0, 0),
                )
            )
            #expect(miss == nil)
        }

        @Test("Applies mesh world transforms to top-level instances")
        func transformedMesh() async throws {
            let (tracing, scene, mesh) = try makeTraceScene()
            mesh.position.set(2, 0, 0)
            try tracing.build(from: scene)
            let hit = try #require(
                try await tracing.trace(
                    MetalRayTracingRay(
                        origin: Vector3(-5, 0, 0),
                        direction: Vector3(1, 0, 0),
                    )
                )
            )
            #expect(abs(hit.distance - 6) < 0.01)
        }

        @Test("Traces instanced meshes and maps instance indices to source meshes")
        func instancedMesh() async throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let tracing = try MetalRayTracingScene(device: device)
            let instanced = InstancedMesh(BoxGeometry(1, 1, 1), MeshBasicMaterial(), 2)
            var first = Matrix4()
            first.makeTranslation(-2, 0, 0)
            var second = Matrix4()
            second.makeTranslation(2, 0, 0)
            instanced.setMatrixAt(0, first)
            instanced.setMatrixAt(1, second)
            let scene = Scene()
            scene.add(instanced)
            try tracing.build(from: scene)
            #expect(tracing.instanceCount == 2)
            #expect(tracing.geometryCount == 1)

            let hits = try await tracing.trace([
                MetalRayTracingRay(origin: Vector3(-5, 0, 0), direction: Vector3(1, 0, 0)),
                MetalRayTracingRay(origin: Vector3(0, 0, 0), direction: Vector3(1, 0, 0)),
                MetalRayTracingRay(origin: Vector3(0, 5, 0), direction: Vector3(1, 0, 0)),
            ])
            #expect(hits.count == 3)
            let firstHit = try #require(hits[0])
            let secondHit = try #require(hits[1])
            #expect(hits[2] == nil)
            #expect(firstHit.instanceIndex == 0)
            #expect(secondHit.instanceIndex == 1)
            #expect(abs(firstHit.distance - 2.5) < 0.01)
            #expect(abs(secondHit.distance - 1.5) < 0.01)
            #expect(tracing.mesh(atInstance: firstHit.instanceIndex) === instanced)
            #expect(tracing.mesh(atInstance: secondHit.instanceIndex) === instanced)
        }

        @Test("Builds from explicit geometries and instances")
        func explicitBuild() async throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let tracing = try MetalRayTracingScene(device: device)
            var transform = Matrix4()
            transform.makeTranslation(4, 0, 0)
            try tracing.build(
                geometries: [BoxGeometry(1, 1, 1)],
                instances: [MetalRayTracingInstance(geometryIndex: 0, transform: transform)],
            )
            #expect(tracing.triangleCount == 12)
            let hit = try #require(
                try await tracing.trace(
                    MetalRayTracingRay(
                        origin: Vector3(-2, 0, 0),
                        direction: Vector3(1, 0, 0),
                    )
                )
            )
            #expect(abs(hit.distance - 5.5) < 0.01)
            #expect(tracing.mesh(atInstance: hit.instanceIndex) == nil)
            #expect(tracing.geometry(atInstance: hit.instanceIndex) == nil)
        }

        @Test("Rejects invalid rays, empty scenes, and traces after dispose")
        func errorsAndLifecycle() async throws {
            let (tracing, scene, _) = try makeTraceScene()
            #expect(throws: MetalRayTracingError.emptyScene) {
                try tracing.build(from: Scene())
            }
            try tracing.build(from: scene)
            do {
                _ = try await tracing.trace(
                    MetalRayTracingRay(
                        origin: Vector3(0, 0, 0),
                        direction: Vector3(0, 0, 0),
                    )
                )
                Issue.record("Expected invalid ray error")
            } catch let error as MetalRayTracingError {
                #expect(error == .invalidRay)
            }
            tracing.dispose()
            #expect(!tracing.isBuilt)
            do {
                _ = try await tracing.trace(
                    MetalRayTracingRay(
                        origin: Vector3(-5, 0, 0),
                        direction: Vector3(1, 0, 0),
                    )
                )
                Issue.record("Expected not built error")
            } catch let error as MetalRayTracingError {
                #expect(error == .notBuilt)
            }
        }
    }
#endif
