#if canImport(Metal)
    import Metal
    import Testing
    import ThreeCore
    import ThreeGeometries
    import ThreeMaterials
    import ThreeMath
    import ThreeObjects
    import ThreeRenderMetal
    import CoreGraphics

    @MainActor
    private func batchedRenderer() throws -> MetalRenderer {
        _ = try #require(MTLCreateSystemDefaultDevice())
        return try MetalRenderer(offscreenWidth: 128, offscreenHeight: 128)
    }

    @MainActor
    private func batchedOrthoCamera(
        left: CGFloat = -2,
        right: CGFloat = 2,
        top: CGFloat = 2,
        bottom: CGFloat = -2,
    ) -> OrthographicCamera {
        let camera = OrthographicCamera(left, right, top, bottom, 0.1, 100)
        camera.position.set(0, 0, 5)
        return camera
    }

    @MainActor
    private func batchedTransform(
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

    private func batchedPixel(_ readback: MetalReadback, _ x: Int, _ y: Int) -> [UInt8] {
        let offset = (y * readback.width + x) * 4
        return Array(readback.pixels[offset..<(offset + 4)])
    }

    private func batchedPixel(
        _ readback: MetalReadback,
        worldX: CGFloat,
        worldY: CGFloat,
        left: CGFloat = -2,
        right: CGFloat = 2,
        top: CGFloat = 2,
        bottom: CGFloat = -2,
    ) -> [UInt8] {
        let x = Int((((worldX - left) / (right - left)) * CGFloat(readback.width)).rounded())
        let y = Int((((top - worldY) / (top - bottom)) * CGFloat(readback.height)).rounded())
        let clampedX = min(max(0, x), readback.width - 1)
        let clampedY = min(max(0, y), readback.height - 1)
        return batchedPixel(readback, clampedX, clampedY)
    }

    private func batchedPixelMatches(
        _ readback: MetalReadback,
        worldX: CGFloat,
        worldY: CGFloat,
        color: [UInt8],
        tolerance: Int = 1,
        left: CGFloat = -2,
        right: CGFloat = 2,
        top: CGFloat = 2,
        bottom: CGFloat = -2,
    ) -> Bool {
        let pixel = batchedPixel(
            readback,
            worldX: worldX,
            worldY: worldY,
            left: left,
            right: right,
            top: top,
            bottom: bottom,
        )
        for channel in 0..<4 where abs(Int(pixel[channel]) - Int(color[channel])) > tolerance {
            return false
        }
        return true
    }

    private func batchedMismatches(
        _ lhs: MetalReadback,
        _ rhs: MetalReadback,
        tolerance: Int,
    ) -> Int {
        var mismatches = 0
        let pixelCount = min(lhs.pixels.count, rhs.pixels.count) / 4
        for index in 0..<pixelCount {
            let offset = index * 4
            for channel in 0..<4
            where abs(Int(lhs.pixels[offset + channel]) - Int(rhs.pixels[offset + channel])) > tolerance {
                mismatches += 1
                break
            }
        }
        return mismatches
    }

    private func batchedLuminance(_ pixel: [UInt8]) -> Int {
        Int(pixel[0]) + Int(pixel[1]) + Int(pixel[2])
    }

    @MainActor
    @Suite("BatchedMesh rendering")
    struct BatchedMeshRenderTests {
        @Test("BatchedMesh is drawn as an ordinary Mesh without crashing")
        func rendersAsOrdinaryMesh() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(offscreenWidth: 32, offscreenHeight: 32)
            renderer.setClearColor(Color(0, 0, 1), alpha: 1)
            let scene = Scene()
            let material = MeshBasicMaterial()
            material.color = Color(1, 0, 0)
            let batched = BatchedMesh(2, 100, 200, material)
            let geometryId = try batched.addGeometry(BoxGeometry(1, 1, 1))
            let instanceId = try batched.addInstance(geometryId)
            var matrix = Matrix4()
            matrix.makeTranslation(0, 0, -2)
            try batched.setMatrixAt(instanceId, matrix)
            scene.add(batched)
            let camera = PerspectiveCamera()
            camera.position.set(0, 0, 2)
            camera.updateMatrixWorld()

            renderer.render(scene, camera)
            let readback = try await renderer.readPixels()
            #expect(readback.width == 32)
            #expect(readback.height == 32)
        }

        @Test("Two geometries and four instances render with transforms and colors")
        func twoGeometriesMultipleInstances() async throws {
            let renderer = try batchedRenderer()
            let scene = Scene()
            scene.background = Color(0, 0, 0)
            let material = MeshBasicMaterial(parameters: .init(color: 0xffffff))
            let batched = BatchedMesh(8, 400, 800, material)
            let squareId = try batched.addGeometry(PlaneGeometry(1, 1))
            let circleId = try batched.addGeometry(CircleGeometry(0.5, 32))
            let squareTop = try batched.addInstance(squareId)
            let squareBottom = try batched.addInstance(squareId)
            let circleTop = try batched.addInstance(circleId)
            let circleBottom = try batched.addInstance(circleId)
            try batched.setMatrixAt(squareTop, batchedTransform(Vector3(-1, 0.6, 0)))
            try batched.setMatrixAt(squareBottom, batchedTransform(Vector3(-1, -0.7, 0)))
            try batched.setMatrixAt(circleTop, batchedTransform(Vector3(1, 0.6, 0)))
            try batched.setMatrixAt(circleBottom, batchedTransform(Vector3(1, -0.7, 0)))
            try batched.setColorAt(squareTop, Color(1, 0, 0))
            try batched.setColorAt(squareBottom, Color(0, 1, 0))
            try batched.setColorAt(circleTop, Color(0, 0, 1))
            try batched.setColorAt(circleBottom, Color(1, 1, 0))
            batched.computeBoundingSphere()
            scene.add(batched)
            renderer.render(scene, batchedOrthoCamera())
            let readback = try await renderer.readPixels()

            #expect(batchedPixelMatches(readback, worldX: -1, worldY: 0.6, color: [255, 0, 0, 255]))
            #expect(batchedPixelMatches(readback, worldX: -1, worldY: -0.7, color: [0, 255, 0, 255]))
            #expect(batchedPixelMatches(readback, worldX: 1, worldY: 0.6, color: [0, 0, 255, 255]))
            #expect(batchedPixelMatches(readback, worldX: 1, worldY: -0.7, color: [255, 255, 0, 255]))
            #expect(batchedPixelMatches(readback, worldX: -0.6, worldY: 1.0, color: [255, 0, 0, 255]))
            #expect(batchedPixelMatches(readback, worldX: 1.4, worldY: 1.0, color: [0, 0, 0, 255]))
        }

        @Test("Batched matrix and color updates reupload and re-render")
        func updates() async throws {
            let renderer = try batchedRenderer()
            let scene = Scene()
            scene.background = Color(0, 0, 0)
            let material = MeshBasicMaterial(parameters: .init(color: 0xffffff))
            let batched = BatchedMesh(4, 100, 200, material)
            let geometryId = try batched.addGeometry(PlaneGeometry(0.5, 0.5))
            let instanceId = try batched.addInstance(geometryId)
            try batched.setMatrixAt(instanceId, batchedTransform(Vector3(-1, 0, 0)))
            try batched.setColorAt(instanceId, Color(1, 0, 0))
            batched.computeBoundingSphere()
            scene.add(batched)
            let camera = batchedOrthoCamera()
            renderer.render(scene, camera)
            let initial = try await renderer.readPixels()
            #expect(batchedPixelMatches(initial, worldX: -1, worldY: 0, color: [255, 0, 0, 255]))
            #expect(batchedPixelMatches(initial, worldX: -0.5, worldY: 0, color: [0, 0, 0, 255]))

            try batched.setMatrixAt(instanceId, batchedTransform(Vector3(-0.5, 0, 0)))
            try batched.setColorAt(instanceId, Color(1, 1, 0))
            batched.computeBoundingSphere()
            renderer.render(scene, camera)
            let updated = try await renderer.readPixels()
            #expect(batchedPixelMatches(updated, worldX: -1, worldY: 0, color: [0, 0, 0, 255]))
            #expect(batchedPixelMatches(updated, worldX: -0.5, worldY: 0, color: [255, 255, 0, 255]))
        }

        @Test("Hidden instances and deleted instances or geometries are not drawn")
        func visibilityAndDeletion() async throws {
            let renderer = try batchedRenderer()
            let scene = Scene()
            scene.background = Color(0, 0, 0)
            let material = MeshBasicMaterial(parameters: .init(color: 0xffffff))
            let batched = BatchedMesh(8, 300, 600, material)
            let squareId = try batched.addGeometry(PlaneGeometry(0.5, 0.5))
            let circleId = try batched.addGeometry(CircleGeometry(0.25, 24))
            let left = try batched.addInstance(squareId)
            let center = try batched.addInstance(squareId)
            let right = try batched.addInstance(circleId)
            try batched.setMatrixAt(left, batchedTransform(Vector3(-1, 0, 0)))
            try batched.setMatrixAt(center, batchedTransform(Vector3(0, 0, 0)))
            try batched.setMatrixAt(right, batchedTransform(Vector3(1, 0, 0)))
            try batched.setColorAt(left, Color(1, 0, 0))
            try batched.setColorAt(center, Color(0, 1, 0))
            try batched.setColorAt(right, Color(0, 0, 1))
            batched.computeBoundingSphere()
            scene.add(batched)
            let camera = batchedOrthoCamera()

            renderer.render(scene, camera)
            let visible = try await renderer.readPixels()
            #expect(batchedPixelMatches(visible, worldX: -1, worldY: 0, color: [255, 0, 0, 255]))
            #expect(batchedPixelMatches(visible, worldX: 0, worldY: 0, color: [0, 255, 0, 255]))
            #expect(batchedPixelMatches(visible, worldX: 1, worldY: 0, color: [0, 0, 255, 255]))

            try batched.setVisibleAt(right, false)
            renderer.render(scene, camera)
            let hidden = try await renderer.readPixels()
            #expect(batchedPixelMatches(hidden, worldX: 1, worldY: 0, color: [0, 0, 0, 255]))
            #expect(batchedPixelMatches(hidden, worldX: -1, worldY: 0, color: [255, 0, 0, 255]))
            #expect(batchedPixelMatches(hidden, worldX: 0, worldY: 0, color: [0, 255, 0, 255]))

            try batched.setVisibleAt(right, true)
            try batched.deleteInstance(center)
            renderer.render(scene, camera)
            let deletedInstance = try await renderer.readPixels()
            #expect(batchedPixelMatches(deletedInstance, worldX: 0, worldY: 0, color: [0, 0, 0, 255]))
            #expect(batchedPixelMatches(deletedInstance, worldX: 1, worldY: 0, color: [0, 0, 255, 255]))

            batched.deleteGeometry(circleId)
            renderer.render(scene, camera)
            let deletedGeometry = try await renderer.readPixels()
            #expect(batchedPixelMatches(deletedGeometry, worldX: 1, worldY: 0, color: [0, 0, 0, 255]))
            #expect(batchedPixelMatches(deletedGeometry, worldX: -1, worldY: 0, color: [255, 0, 0, 255]))
        }

        @Test("Standard lit batched instances match equivalent meshes")
        func standardLitBatch() async throws {
            let renderer = try batchedRenderer()
            let boxGeometry = BoxGeometry(1, 0.8, 0.9)
            let sphereGeometry = SphereGeometry(0.5, 24, 12)
            let material = MeshStandardMaterial(parameters: .init(color: 0xffffff, roughness: 0.6, metalness: 0))

            func buildScene(batched: Bool) throws -> Scene {
                let scene = Scene()
                scene.background = Color(0, 0, 0)
                scene.add(AmbientLight(0xffffff, 0.25))
                let light = DirectionalLight(0xffffff, 2)
                light.position.set(2, 3, 4)
                scene.add(light)
                let boxTransform = batchedTransform(Vector3(-0.95, 0.1, 0.2), Vector3(0.3, 0.6, 0))
                let sphereTransform = batchedTransform(Vector3(0.9, -0.15, -0.2), Vector3(-0.2, 0.4, 0.25))
                if batched {
                    let mesh = BatchedMesh(4, 800, 3000, material)
                    let boxId = try mesh.addGeometry(boxGeometry)
                    let sphereId = try mesh.addGeometry(sphereGeometry)
                    let boxInstance = try mesh.addInstance(boxId)
                    let sphereInstance = try mesh.addInstance(sphereId)
                    try mesh.setMatrixAt(boxInstance, boxTransform)
                    try mesh.setMatrixAt(sphereInstance, sphereTransform)
                    mesh.computeBoundingSphere()
                    scene.add(mesh)
                } else {
                    let box = Mesh(boxGeometry, material)
                    box.position.set(-0.95, 0.1, 0.2)
                    box.rotation.set(0.3, 0.6, 0)
                    let sphere = Mesh(sphereGeometry, material)
                    sphere.position.set(0.9, -0.15, -0.2)
                    sphere.rotation.set(-0.2, 0.4, 0.25)
                    scene.add(box, sphere)
                }
                return scene
            }

            let camera = batchedOrthoCamera()
            renderer.render(try buildScene(batched: true), camera)
            let batchedReadback = try await renderer.readPixels()
            renderer.render(try buildScene(batched: false), camera)
            let ordinaryReadback = try await renderer.readPixels()

            #expect(batchedMismatches(batchedReadback, ordinaryReadback, tolerance: 1) == 0)
            #expect(
                !batchedPixelMatches(
                    batchedReadback,
                    worldX: -0.95,
                    worldY: 0.1,
                    color: [0, 0, 0, 255],
                )
            )
        }

        @Test("Transparent batched instances render back to front")
        func transparentSorting() async throws {
            let renderer = try batchedRenderer()
            let scene = Scene()
            scene.background = Color(0, 0, 0)
            let material = MeshBasicMaterial(parameters: .init(opacity: 0.5, transparent: true, color: 0xffffff))
            let batched = BatchedMesh(4, 100, 200, material)
            let geometryId = try batched.addGeometry(PlaneGeometry(4, 4))
            let far = try batched.addInstance(geometryId)
            let near = try batched.addInstance(geometryId)
            try batched.setMatrixAt(far, batchedTransform(Vector3(0, 0, -0.5)))
            try batched.setMatrixAt(near, batchedTransform(Vector3(0, 0, 0.5)))
            try batched.setColorAt(far, Color(0, 1, 0))
            try batched.setColorAt(near, Color(1, 0, 0))
            batched.computeBoundingSphere()
            scene.add(batched)
            renderer.render(scene, batchedOrthoCamera(left: -1, right: 1, top: 1, bottom: -1))
            let readback = try await renderer.readPixels()
            let blended = batchedPixel(readback, worldX: 0, worldY: 0, left: -1, right: 1, top: 1, bottom: -1)
            let expectedRed = UInt8((LinearToSRGB(0.5) * 255).rounded())
            let expectedGreen = UInt8((LinearToSRGB(0.25) * 255).rounded())
            #expect(abs(Int(blended[0]) - Int(expectedRed)) <= 1)
            #expect(abs(Int(blended[1]) - Int(expectedGreen)) <= 1)
            #expect(blended[2] == 0)
            #expect(blended[3] == 255)
        }

        @Test("Batched RGBA instance colors include alpha")
        func rgbaColors() async throws {
            let renderer = try batchedRenderer()
            let scene = Scene()
            scene.background = Color(0, 0, 0)
            let material = MeshBasicMaterial(parameters: .init(color: 0xffffff))
            let batched = BatchedMesh(4, 100, 200, material)
            let geometryId = try batched.addGeometry(PlaneGeometry(1, 1))
            let instanceId = try batched.addInstance(geometryId)
            try batched.setMatrixAt(instanceId, batchedTransform())
            try batched.setColorAt(instanceId, Vector4(1, 0, 0, 0.5))
            batched.computeBoundingSphere()
            scene.add(batched)
            renderer.render(scene, batchedOrthoCamera())
            let readback = try await renderer.readPixels()
            let pixel = batchedPixel(readback, worldX: 0, worldY: 0)
            #expect(pixel[0] == 255)
            #expect(pixel[1] == 0)
            #expect(pixel[2] == 0)
            #expect((126...129).contains(Int(pixel[3])))
        }

        @Test("Non-indexed batched geometry renders its ranges")
        func nonIndexedBatch() async throws {
            let renderer = try batchedRenderer()
            let scene = Scene()
            scene.background = Color(0, 0, 0)
            let material = MeshBasicMaterial(parameters: .init(color: 0xffffff))
            let batched = BatchedMesh(4, 64, 64, material)
            let quadPositions: [CGFloat] = [
                -0.25, -0.25, 0, 0.25, -0.25, 0, 0.25, 0.25, 0,
                -0.25, -0.25, 0, 0.25, 0.25, 0, -0.25, 0.25, 0,
            ]
            let firstGeometry = BufferGeometry()
            firstGeometry.setAttribute("position", Float32BufferAttribute(quadPositions, 3))
            let secondGeometry = BufferGeometry()
            var trianglePositions = quadPositions
            trianglePositions.append(contentsOf: [
                -0.2, 0, 0, 0, 0.35, 0, 0.2, 0, 0,
            ])
            secondGeometry.setAttribute("position", Float32BufferAttribute(trianglePositions, 3))
            let firstId = try batched.addGeometry(firstGeometry)
            let secondId = try batched.addGeometry(secondGeometry)
            let first = try batched.addInstance(firstId)
            let second = try batched.addInstance(secondId)
            try batched.setMatrixAt(first, batchedTransform(Vector3(-1, 0, 0)))
            try batched.setMatrixAt(second, batchedTransform(Vector3(1, 0, 0)))
            try batched.setColorAt(first, Color(1, 0, 0))
            try batched.setColorAt(second, Color(0, 0, 1))
            batched.computeBoundingSphere()
            scene.add(batched)
            renderer.render(scene, batchedOrthoCamera())
            let readback = try await renderer.readPixels()
            #expect(batchedPixelMatches(readback, worldX: -1, worldY: 0, color: [255, 0, 0, 255]))
            #expect(batchedPixelMatches(readback, worldX: 1, worldY: 0.1, color: [0, 0, 255, 255]))
            #expect(batchedPixelMatches(readback, worldX: 1, worldY: 0.5, color: [0, 0, 0, 255]))
        }

        @Test("BatchedMesh casts shadows through the depth pass")
        func batchedShadows() async throws {
            let positions = [Vector3(0.8, 0.8, 1.5), Vector3(-0.5, 0.35, 1.5)]
            func buildScene(castShadow: Bool) throws -> Scene {
                let scene = Scene()
                scene.background = Color(0, 0, 1)
                let floor = Mesh(
                    PlaneGeometry(4, 4),
                    MeshLambertMaterial(parameters: .init(color: 0xffffff)),
                )
                floor.receiveShadow = true
                scene.add(floor)
                let material = MeshLambertMaterial(parameters: .init(color: 0xffffff))
                let batched = BatchedMesh(4, 200, 400, material)
                let geometryId = try batched.addGeometry(BoxGeometry(1, 1, 1))
                for position in positions {
                    let instanceId = try batched.addInstance(geometryId)
                    try batched.setMatrixAt(instanceId, batchedTransform(position))
                }
                batched.castShadow = castShadow
                scene.add(batched)
                let light = DirectionalLight(0xffffff, 1)
                light.position.set(2, 3, 4)
                light.castShadow = true
                scene.add(light)
                return scene
            }

            let renderer = try batchedRenderer()
            renderer.shadowMap.enabled = true
            renderer.shadowMap.type = .pcf
            let camera = batchedOrthoCamera()
            renderer.render(try buildScene(castShadow: true), camera)
            let shadowed = try await renderer.readPixels()
            renderer.render(try buildScene(castShadow: false), camera)
            let unshadowed = try await renderer.readPixels()

            var shadowedPixelCount = 0
            for index in 0..<(shadowed.width * shadowed.height) {
                let offset = index * 4
                let shadowPixel = Array(shadowed.pixels[offset..<(offset + 4)])
                let litPixel = Array(unshadowed.pixels[offset..<(offset + 4)])
                if batchedLuminance(shadowPixel) + 30 < batchedLuminance(litPixel) {
                    shadowedPixelCount += 1
                }
            }
            #expect(shadowedPixelCount > 50)
        }
    }
#endif
