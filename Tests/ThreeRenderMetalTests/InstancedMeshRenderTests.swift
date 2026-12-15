#if canImport(Metal)
    import CoreGraphics
    import Metal
    import Testing
    import ThreeCore
    import ThreeGeometries
    import ThreeMaterials
    import ThreeMath
    import ThreeObjects
    import ThreeRenderMetal
    import ThreeTextures

    @MainActor
    private func instancedRenderer() throws -> MetalRenderer {
        _ = try #require(MTLCreateSystemDefaultDevice())
        return try MetalRenderer(offscreenWidth: 128, offscreenHeight: 128)
    }

    @MainActor
    private func instancedOrthoCamera(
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
    private func instancedTransform(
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
    private func instancedMesh(
        geometry: BufferGeometry,
        material: Material,
        transforms: [Matrix4],
        colors: [Color?] = [],
    ) -> InstancedMesh {
        let mesh = InstancedMesh(geometry, material, transforms.count)
        for (index, matrix) in transforms.enumerated() {
            mesh.setMatrixAt(index, matrix)
            if index < colors.count, let color = colors[index] {
                mesh.setColorAt(index, color)
            }
        }
        mesh.instanceMatrix.needsUpdate = true
        mesh.instanceColor?.needsUpdate = true
        mesh.computeBoundingSphere()
        return mesh
    }

    private func instancedPixel(_ readback: MetalReadback, _ x: Int, _ y: Int) -> [UInt8] {
        let offset = (y * readback.width + x) * 4
        return Array(readback.pixels[offset..<(offset + 4)])
    }

    private func instancedPixel(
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
        return instancedPixel(readback, clampedX, clampedY)
    }

    private func instancedPixelMatches(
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
        let pixel = instancedPixel(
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

    private func instancedMismatches(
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

    private func instancedLuminance(_ pixel: [UInt8]) -> Int {
        Int(pixel[0]) + Int(pixel[1]) + Int(pixel[2])
    }

    @MainActor
    private func instancedSolidTexture(red: CGFloat, green: CGFloat, blue: CGFloat) -> Texture {
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
        let context = CGContext(
            data: nil,
            width: 2,
            height: 2,
            bitsPerComponent: 8,
            bytesPerRow: 8,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
        )!
        context.setFillColor(red: red, green: green, blue: blue, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: 2, height: 2))
        let texture = Texture(.cgImage(context.makeImage()!))
        texture.colorSpace = SRGBColorSpace
        return texture
    }

    @MainActor
    private func makeColoredVertexGeometry(_ geometry: BufferGeometry, color: Color) {
        guard let position = geometry.attributes["position"] else { return }
        var values: [CGFloat] = []
        values.reserveCapacity(position.count * 3)
        for _ in 0..<position.count {
            values.append(contentsOf: [color.r, color.g, color.b])
        }
        geometry.setAttribute("color", Float32BufferAttribute(values, 3))
    }

    @MainActor
    @Suite("InstancedMesh rendering")
    struct InstancedMeshRenderTests {
        @Test("Three instances render at their transforms with their colors")
        func threeInstances() async throws {
            let renderer = try instancedRenderer()
            let scene = Scene()
            scene.background = Color(0, 0, 0)
            let material = MeshBasicMaterial(parameters: .init(color: 0xffffff))
            let mesh = instancedMesh(
                geometry: PlaneGeometry(1, 1),
                material: material,
                transforms: [
                    instancedTransform(Vector3(-1, 0, 0)),
                    instancedTransform(Vector3(0, 0, 0)),
                    instancedTransform(Vector3(1, 0, 0)),
                ],
                colors: [Color(1, 0, 0), Color(0, 1, 0), Color(0, 0, 1)],
            )
            scene.add(mesh)
            renderer.render(scene, instancedOrthoCamera())
            let readback = try await renderer.readPixels()

            #expect(instancedPixelMatches(readback, worldX: -1, worldY: 0, color: [255, 0, 0, 255]))
            #expect(instancedPixelMatches(readback, worldX: 0, worldY: 0, color: [0, 255, 0, 255]))
            #expect(instancedPixelMatches(readback, worldX: 1, worldY: 0, color: [0, 0, 255, 255]))
            #expect(instancedPixelMatches(readback, worldX: -1, worldY: 0.8, color: [0, 0, 0, 255]))
            #expect(instancedPixelMatches(readback, worldX: 0, worldY: -0.8, color: [0, 0, 0, 255]))
        }

        @Test("Matrix and color updates reupload and re-render")
        func updates() async throws {
            let renderer = try instancedRenderer()
            let scene = Scene()
            scene.background = Color(0, 0, 0)
            let material = MeshBasicMaterial(parameters: .init(color: 0xffffff))
            let mesh = instancedMesh(
                geometry: PlaneGeometry(0.5, 0.5),
                material: material,
                transforms: [
                    instancedTransform(Vector3(-1, 0, 0)),
                    instancedTransform(Vector3(1, 0, 0)),
                ],
                colors: [Color(1, 0, 0), Color(0, 0, 1)],
            )
            scene.add(mesh)
            let camera = instancedOrthoCamera()
            renderer.render(scene, camera)
            let initial = try await renderer.readPixels()
            #expect(instancedPixelMatches(initial, worldX: -1, worldY: 0, color: [255, 0, 0, 255]))
            #expect(instancedPixelMatches(initial, worldX: -0.5, worldY: 0, color: [0, 0, 0, 255]))
            #expect(instancedPixelMatches(initial, worldX: 1, worldY: 0, color: [0, 0, 255, 255]))

            mesh.setMatrixAt(0, instancedTransform(Vector3(-0.5, 0, 0)))
            mesh.setColorAt(0, Color(1, 1, 0))
            mesh.instanceMatrix.needsUpdate = true
            mesh.instanceColor?.needsUpdate = true
            mesh.computeBoundingSphere()
            renderer.render(scene, camera)
            let updated = try await renderer.readPixels()
            #expect(instancedPixelMatches(updated, worldX: -1, worldY: 0, color: [0, 0, 0, 255]))
            #expect(instancedPixelMatches(updated, worldX: -0.5, worldY: 0, color: [255, 255, 0, 255]))
            #expect(instancedPixelMatches(updated, worldX: 1, worldY: 0, color: [0, 0, 255, 255]))
        }

        @Test("Instance count limits the draw and can grow back")
        func countChange() async throws {
            let renderer = try instancedRenderer()
            let scene = Scene()
            scene.background = Color(0, 0, 0)
            let material = MeshBasicMaterial(parameters: .init(color: 0xffffff))
            let mesh = instancedMesh(
                geometry: PlaneGeometry(0.5, 0.5),
                material: material,
                transforms: [
                    instancedTransform(Vector3(-1, 0, 0)),
                    instancedTransform(Vector3(0, 0, 0)),
                    instancedTransform(Vector3(1, 0, 0)),
                ],
                colors: [Color(1, 0, 0), Color(0, 1, 0), Color(0, 0, 1)],
            )
            scene.add(mesh)
            let camera = instancedOrthoCamera()
            renderer.render(scene, camera)
            let all = try await renderer.readPixels()
            #expect(instancedPixelMatches(all, worldX: -1, worldY: 0, color: [255, 0, 0, 255]))
            #expect(instancedPixelMatches(all, worldX: 0, worldY: 0, color: [0, 255, 0, 255]))
            #expect(instancedPixelMatches(all, worldX: 1, worldY: 0, color: [0, 0, 255, 255]))

            mesh.count = 1
            renderer.render(scene, camera)
            let reduced = try await renderer.readPixels()
            #expect(instancedPixelMatches(reduced, worldX: -1, worldY: 0, color: [255, 0, 0, 255]))
            #expect(instancedPixelMatches(reduced, worldX: 0, worldY: 0, color: [0, 0, 0, 255]))
            #expect(instancedPixelMatches(reduced, worldX: 1, worldY: 0, color: [0, 0, 0, 255]))

            mesh.count = 3
            renderer.render(scene, camera)
            let restored = try await renderer.readPixels()
            #expect(instancedPixelMatches(restored, worldX: -1, worldY: 0, color: [255, 0, 0, 255]))
            #expect(instancedPixelMatches(restored, worldX: 0, worldY: 0, color: [0, 255, 0, 255]))
            #expect(instancedPixelMatches(restored, worldX: 1, worldY: 0, color: [0, 0, 255, 255]))
        }

        @Test("Instance scale and rotation transform the geometry")
        func scaleAndRotation() async throws {
            let renderer = try instancedRenderer()
            let scene = Scene()
            scene.background = Color(0, 0, 0)
            let material = MeshBasicMaterial(parameters: .init(color: 0xffffff))
            let mesh = instancedMesh(
                geometry: PlaneGeometry(1, 1),
                material: material,
                transforms: [instancedTransform(Vector3(0, 0, 0), Vector3(0, 0, 0), Vector3(2, 1, 1))],
                colors: [Color(1, 0, 0)],
            )
            scene.add(mesh)
            let camera = instancedOrthoCamera()
            renderer.render(scene, camera)
            let scaled = try await renderer.readPixels()
            #expect(instancedPixelMatches(scaled, worldX: 0.9, worldY: 0, color: [255, 0, 0, 255]))
            #expect(instancedPixelMatches(scaled, worldX: -0.9, worldY: 0, color: [255, 0, 0, 255]))
            #expect(instancedPixelMatches(scaled, worldX: 0.9, worldY: 0.6, color: [0, 0, 0, 255]))

            mesh.setMatrixAt(0, instancedTransform(Vector3(0, 0, 0), Vector3(0, 0, CGFloat.pi / 4)))
            mesh.instanceMatrix.needsUpdate = true
            mesh.computeBoundingSphere()
            renderer.render(scene, camera)
            let rotated = try await renderer.readPixels()
            #expect(instancedPixelMatches(rotated, worldX: 0, worldY: 0.6, color: [255, 0, 0, 255]))
            #expect(instancedPixelMatches(rotated, worldX: 0.5, worldY: 0.5, color: [0, 0, 0, 255]))
            #expect(instancedPixelMatches(rotated, worldX: 0.45, worldY: 0, color: [255, 0, 0, 255]))
        }

        @Test("Frustum culling uses the instance bounds")
        func frustumCulling() async throws {
            let renderer = try instancedRenderer()
            let scene = Scene()
            scene.background = Color(0, 0, 0)
            let material = MeshBasicMaterial(parameters: .init(color: 0xffffff))
            let mesh = instancedMesh(
                geometry: PlaneGeometry(0.5, 0.5),
                material: material,
                transforms: [instancedTransform(Vector3(1.5, 0, 0))],
                colors: [Color(1, 0, 0)],
            )
            #expect(mesh.frustumCulled)
            scene.add(mesh)
            let camera = instancedOrthoCamera(left: 0.75, right: 2.25, top: 1, bottom: -1)
            renderer.render(scene, camera)
            let readback = try await renderer.readPixels()
            #expect(
                instancedPixelMatches(
                    readback,
                    worldX: 1.5,
                    worldY: 0,
                    color: [255, 0, 0, 255],
                    left: 0.75,
                    right: 2.25,
                    top: 1,
                    bottom: -1,
                )
            )
        }

        @Test("Standard lit instances match equivalent meshes")
        func standardLitInstances() async throws {
            let renderer = try instancedRenderer()
            let geometry = BoxGeometry(1, 0.8, 0.9)
            let material = MeshStandardMaterial(parameters: .init(color: 0xffffff, roughness: 0.6, metalness: 0))
            let positions = [Vector3(-0.95, 0.1, 0.2), Vector3(0.9, -0.15, -0.2)]
            let rotations = [Vector3(0.3, 0.6, 0), Vector3(-0.2, 0.4, 0.25)]

            func buildScene(instanced: Bool) -> Scene {
                let scene = Scene()
                scene.background = Color(0, 0, 0)
                scene.add(AmbientLight(0xffffff, 0.25))
                let light = DirectionalLight(0xffffff, 2)
                light.position.set(2, 3, 4)
                scene.add(light)
                if instanced {
                    let mesh = instancedMesh(
                        geometry: geometry,
                        material: material,
                        transforms: [
                            instancedTransform(positions[0], rotations[0]),
                            instancedTransform(positions[1], rotations[1]),
                        ],
                    )
                    scene.add(mesh)
                } else {
                    for index in 0..<2 {
                        let mesh = Mesh(geometry, material)
                        mesh.position.copy(positions[index])
                        mesh.rotation.set(rotations[index].x, rotations[index].y, rotations[index].z)
                        scene.add(mesh)
                    }
                }
                return scene
            }

            let camera = instancedOrthoCamera()
            renderer.render(buildScene(instanced: true), camera)
            let instanced = try await renderer.readPixels()
            renderer.render(buildScene(instanced: false), camera)
            let ordinary = try await renderer.readPixels()

            #expect(instancedMismatches(instanced, ordinary, tolerance: 1) == 0)
            #expect(
                !instancedPixelMatches(
                    instanced,
                    worldX: positions[0].x,
                    worldY: positions[0].y,
                    color: [0, 0, 0, 255],
                )
            )
        }

        @Test("Basic, Lambert, Phong, Standard, and Physical instances match meshes")
        func materialSupport() async throws {
            let renderer = try instancedRenderer()
            let geometry = BoxGeometry(1, 1, 1)
            let factories: [(String, () -> Material)] = [
                ("basic", { MeshBasicMaterial(parameters: .init(color: 0xffffff)) }),
                ("lambert", { MeshLambertMaterial(parameters: .init(color: 0xffffff)) }),
                ("phong", { MeshPhongMaterial(parameters: .init(color: 0xffffff)) }),
                (
                    "standard",
                    { MeshStandardMaterial(parameters: .init(color: 0xffffff, roughness: 0.5, metalness: 0.1)) },
                ),
                (
                    "physical",
                    { MeshPhysicalMaterial(parameters: .init(color: 0xffffff, roughness: 0.5, metalness: 0.1)) },
                ),
            ]
            let camera = instancedOrthoCamera()
            let positions = [Vector3(-0.95, 0, 0), Vector3(0.95, 0, 0)]
            let rotations = [Vector3(0.2, 0.5, 0), Vector3(-0.2, 0.4, 0.1)]
            for (name, factory) in factories {
                let material = factory()
                func buildScene(instanced: Bool) -> Scene {
                    let scene = Scene()
                    scene.background = Color(0, 0, 0)
                    scene.add(AmbientLight(0xffffff, 0.3))
                    let light = DirectionalLight(0xffffff, 2)
                    light.position.set(2, 3, 4)
                    scene.add(light)
                    if instanced {
                        let transforms = [
                            instancedTransform(positions[0], rotations[0]),
                            instancedTransform(positions[1], rotations[1]),
                        ]
                        scene.add(instancedMesh(geometry: geometry, material: material, transforms: transforms))
                    } else {
                        for index in 0..<2 {
                            let mesh = Mesh(geometry, material)
                            mesh.position.copy(positions[index])
                            mesh.rotation.set(rotations[index].x, rotations[index].y, rotations[index].z)
                            scene.add(mesh)
                        }
                    }
                    return scene
                }
                renderer.render(buildScene(instanced: true), camera)
                let instanced = try await renderer.readPixels()
                renderer.render(buildScene(instanced: false), camera)
                let ordinary = try await renderer.readPixels()
                #expect(
                    instancedMismatches(instanced, ordinary, tolerance: 1) == 0,
                    "\(name) instanced render differs from the equivalent mesh render",
                )
            }
        }

        @Test("Instance colors modulate vertex colors and map textures")
        func colorsWithVertexColorsAndMap() async throws {
            let renderer = try instancedRenderer()
            let camera = instancedOrthoCamera()

            let vertexScene = Scene()
            vertexScene.background = Color(0, 0, 0)
            let vertexGeometry = PlaneGeometry(1, 1)
            makeColoredVertexGeometry(vertexGeometry, color: Color(1, 1, 0))
            let vertexMaterial = MeshBasicMaterial(parameters: .init(vertexColors: true, color: 0xffffff))
            vertexScene.add(
                instancedMesh(
                    geometry: vertexGeometry,
                    material: vertexMaterial,
                    transforms: [instancedTransform()],
                    colors: [Color(1, 0, 0)],
                )
            )
            renderer.render(vertexScene, camera)
            let vertexReadback = try await renderer.readPixels()
            #expect(instancedPixelMatches(vertexReadback, worldX: 0, worldY: 0, color: [255, 0, 0, 255]))

            let mapScene = Scene()
            mapScene.background = Color(0, 0, 0)
            let texture = instancedSolidTexture(red: 1, green: 1, blue: 0)
            let mapMaterial = MeshBasicMaterial(parameters: .init(color: 0xffffff, map: texture))
            mapScene.add(
                instancedMesh(
                    geometry: PlaneGeometry(1, 1),
                    material: mapMaterial,
                    transforms: [instancedTransform()],
                    colors: [Color(1, 0, 0)],
                )
            )
            renderer.render(mapScene, camera)
            let mapReadback = try await renderer.readPixels()
            #expect(instancedPixelMatches(mapReadback, worldX: 0, worldY: 0, color: [255, 0, 0, 255]))
        }

        @Test("InstancedMesh respects fog using instance-transformed depth")
        func instancedFog() async throws {
            let renderer = try instancedRenderer()
            let geometry = PlaneGeometry(1, 1)
            let material = MeshBasicMaterial(parameters: .init(color: 0x00ff00))
            func buildScene(instanced: Bool) -> Scene {
                let scene = Scene()
                scene.background = Color(0, 0, 0)
                scene.fog = Fog(0xff0000, 4, 8)
                if instanced {
                    scene.add(
                        instancedMesh(
                            geometry: geometry,
                            material: material,
                            transforms: [instancedTransform(Vector3(0, 0, -1))],
                        )
                    )
                } else {
                    let mesh = Mesh(geometry, material)
                    mesh.position.set(0, 0, -1)
                    scene.add(mesh)
                }
                return scene
            }
            let camera = instancedOrthoCamera()
            renderer.render(buildScene(instanced: true), camera)
            let instanced = try await renderer.readPixels()
            renderer.render(buildScene(instanced: false), camera)
            let ordinary = try await renderer.readPixels()
            #expect(instancedMismatches(instanced, ordinary, tolerance: 1) == 0)
            #expect(!instancedPixelMatches(instanced, worldX: 0, worldY: 0, color: [0, 255, 0, 255]))
        }

        @Test("Transparent instanced material blends with the background")
        func transparentInstance() async throws {
            let renderer = try instancedRenderer()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshBasicMaterial(parameters: .init(color: 0xff0000))
            material.color = Color(1, 0, 0)
            material.transparent = true
            material.opacity = 0.5
            scene.add(
                instancedMesh(
                    geometry: PlaneGeometry(4, 4),
                    material: material,
                    transforms: [instancedTransform()],
                )
            )
            renderer.render(scene, instancedOrthoCamera(left: -1, right: 1, top: 1, bottom: -1))
            let readback = try await renderer.readPixels()
            let blended = instancedPixel(readback, worldX: 0, worldY: 0, left: -1, right: 1, top: 1, bottom: -1)
            let expected = UInt8((LinearToSRGB(0.5) * 255).rounded())
            #expect(blended == [expected, 0, expected, 255])
        }

        @Test("InstancedMesh casts shadows through the depth pass")
        func instancedShadows() async throws {
            let positions = [Vector3(0.8, 0.8, 1.5), Vector3(-0.5, 0.35, 1.5)]
            func buildScene(instanced: Bool, castShadow: Bool) -> Scene {
                let scene = Scene()
                scene.background = Color(0, 0, 1)
                let floor = Mesh(
                    PlaneGeometry(4, 4),
                    MeshLambertMaterial(parameters: .init(color: 0xffffff)),
                )
                floor.receiveShadow = true
                scene.add(floor)
                let casterMaterial = MeshLambertMaterial(parameters: .init(color: 0xffffff))
                if instanced {
                    let mesh = instancedMesh(
                        geometry: BoxGeometry(1, 1, 1),
                        material: casterMaterial,
                        transforms: positions.map { instancedTransform($0) },
                    )
                    mesh.castShadow = castShadow
                    scene.add(mesh)
                } else {
                    for position in positions {
                        let mesh = Mesh(BoxGeometry(1, 1, 1), casterMaterial)
                        mesh.position.copy(position)
                        mesh.castShadow = castShadow
                        scene.add(mesh)
                    }
                }
                let light = DirectionalLight(0xffffff, 1)
                light.position.set(2, 3, 4)
                light.castShadow = true
                scene.add(light)
                return scene
            }

            let renderer = try instancedRenderer()
            renderer.shadowMap.enabled = true
            renderer.shadowMap.type = .pcf
            let camera = instancedOrthoCamera()

            renderer.render(buildScene(instanced: true, castShadow: true), camera)
            let instancedShadow = try await renderer.readPixels()
            renderer.render(buildScene(instanced: false, castShadow: true), camera)
            let ordinaryShadow = try await renderer.readPixels()
            renderer.render(buildScene(instanced: true, castShadow: false), camera)
            let unshadowed = try await renderer.readPixels()

            #expect(instancedMismatches(instancedShadow, ordinaryShadow, tolerance: 1) == 0)
            var shadowedPixelCount = 0
            for index in 0..<(instancedShadow.width * instancedShadow.height) {
                let offset = index * 4
                let shadowPixel = Array(instancedShadow.pixels[offset..<(offset + 4)])
                let litPixel = Array(unshadowed.pixels[offset..<(offset + 4)])
                if instancedLuminance(shadowPixel) + 30 < instancedLuminance(litPixel) {
                    shadowedPixelCount += 1
                }
            }
            #expect(shadowedPixelCount > 50)
        }
    }
#endif
