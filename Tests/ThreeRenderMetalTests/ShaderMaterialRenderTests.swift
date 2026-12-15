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
    @testable import ThreeRenderMetal

    @MainActor
    private func makeRenderer(width: Int = 128, height: Int = 128) throws -> MetalRenderer {
        _ = try #require(MTLCreateSystemDefaultDevice())
        return try MetalRenderer(offscreenWidth: width, offscreenHeight: height)
    }

    @MainActor
    private func makeOrthoCamera(
        left: CGFloat = -2,
        right: CGFloat = 2,
        top: CGFloat = 2,
        bottom: CGFloat = -2,
        near: CGFloat = 0.1,
        far: CGFloat = 100,
        position: Vector3 = Vector3(0, 0, 5),
    ) -> OrthographicCamera {
        let camera = OrthographicCamera(left, right, top, bottom, near, far)
        camera.position.copy(position)
        return camera
    }

    @MainActor
    private func makePerspectiveCamera(
        fov: CGFloat = 60,
        aspect: CGFloat = 1,
        near: CGFloat = 0.1,
        far: CGFloat = 100,
        position: Vector3 = Vector3(0, 0, 5),
    ) -> PerspectiveCamera {
        let camera = PerspectiveCamera(fov, aspect, near, far)
        camera.position.copy(position)
        return camera
    }

    @MainActor
    private func makeScene(background: Color? = Color(0, 1, 0)) -> Scene {
        let scene = Scene()
        scene.background = background
        return scene
    }

    private func pixel(_ readback: MetalReadback, _ x: Int, _ y: Int) -> [UInt8] {
        let offset = (y * readback.width + x) * 4
        return Array(readback.pixels[offset..<(offset + 4)])
    }

    private func quadrantImage() -> CGImage {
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
        context.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
        context.fill(CGRect(x: 0, y: 1, width: 1, height: 1))
        context.setFillColor(red: 0, green: 1, blue: 0, alpha: 1)
        context.fill(CGRect(x: 1, y: 1, width: 1, height: 1))
        context.setFillColor(red: 0, green: 0, blue: 1, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: 1, height: 1))
        context.setFillColor(red: 1, green: 1, blue: 0, alpha: 1)
        context.fill(CGRect(x: 1, y: 0, width: 1, height: 1))
        return context.makeImage()!
    }

    private let defaultVertexShader = """
        void main() {
            gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
        }
        """

    @MainActor
    @Suite("ShaderMaterial rendering")
    struct ShaderMaterialRenderTests {
        @Test("ShaderMaterial renders a red box with built-in declarations")
        func rendersRedBox() async throws {
            let renderer = try makeRenderer()
            let scene = makeScene()
            let material = ShaderMaterial()
            material.vertexShader = defaultVertexShader
            material.fragmentShader = """
                void main() {
                    gl_FragColor = vec4(1.0, 0.0, 0.0, 1.0);
                }
                """
            scene.add(Mesh(BoxGeometry(1, 1, 1), material))
            renderer.render(scene, makeOrthoCamera())
            let readback = try await renderer.readPixels()
            #expect(pixel(readback, 64, 64) == [255, 0, 0, 255])
            #expect(pixel(readback, 4, 4) == [0, 255, 0, 255])
        }

        @Test("Uniform vec4 tint updates on the next render without rebuilding the pipeline")
        func uniformUpdate() async throws {
            let renderer = try makeRenderer()
            let scene = makeScene()
            let tint = Uniform(Vector4(1, 0, 0, 1))
            let material = ShaderMaterial(
                parameters: .init(
                    uniforms: ["tint": tint],
                    vertexShader: defaultVertexShader,
                    fragmentShader: """
                        uniform vec4 tint;
                        void main() {
                            gl_FragColor = tint;
                        }
                        """,
                )
            )
            scene.add(Mesh(BoxGeometry(1, 1, 1), material))
            let camera = makeOrthoCamera()
            renderer.render(scene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [255, 0, 0, 255])
            #expect(renderer.pipelineCache.pipelineCount == 1)

            tint.value = Vector4(0, 0, 1, 1)
            renderer.render(scene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [0, 0, 255, 255])
            #expect(renderer.pipelineCache.pipelineCount == 1)
        }

        @Test("Uniform float scale multiplies the fragment color")
        func floatScale() async throws {
            let renderer = try makeRenderer()
            let scene = makeScene()
            let scale = Uniform(CGFloat(1))
            let material = ShaderMaterial(
                parameters: .init(
                    uniforms: ["scale": scale],
                    vertexShader: defaultVertexShader,
                    fragmentShader: """
                        uniform float scale;
                        void main() {
                            gl_FragColor = vec4(1.0 * scale, 0.0 * scale, 0.0 * scale, 1.0);
                        }
                        """,
                )
            )
            scene.add(Mesh(BoxGeometry(1, 1, 1), material))
            let camera = makeOrthoCamera()
            renderer.render(scene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [255, 0, 0, 255])

            scale.value = CGFloat(0.5)
            renderer.render(scene, camera)
            let half = pixel(try await renderer.readPixels(), 64, 64)
            let expected = UInt8((LinearToSRGB(0.5) * 255).rounded())
            #expect(half[0] == expected)
            #expect(half[1] == 0)
            #expect(half[2] == 0)
            #expect(half[3] == 255)

            scale.value = CGFloat(0)
            renderer.render(scene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [0, 0, 0, 255])
        }

        @Test("Varying uv samples a sampler2D uniform texture")
        func texturedQuad() async throws {
            let renderer = try makeRenderer()
            let texture = Texture(.cgImage(quadrantImage()))
            texture.colorSpace = SRGBColorSpace
            texture.magFilter = .nearest
            texture.minFilter = .nearest
            texture.generateMipmaps = false
            let material = ShaderMaterial(
                parameters: .init(
                    uniforms: ["map": Uniform(texture)],
                    vertexShader: """
                        varying vec2 vUv;
                        void main() {
                            vUv = uv;
                            gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
                        }
                        """,
                    fragmentShader: """
                        uniform sampler2D map;
                        varying vec2 vUv;
                        void main() {
                            gl_FragColor = texture2D(map, vUv);
                        }
                        """,
                )
            )
            let scene = makeScene()
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            renderer.render(scene, makeOrthoCamera(left: -1, right: 1, top: 1, bottom: -1))
            let readback = try await renderer.readPixels()
            #expect(pixel(readback, 32, 32) == [255, 0, 0, 255])
            #expect(pixel(readback, 96, 32) == [0, 255, 0, 255])
            #expect(pixel(readback, 32, 96) == [0, 0, 255, 255])
            #expect(pixel(readback, 96, 96) == [255, 255, 0, 255])
            #expect(renderer.sceneRenderer.textureCacheCount == 1)
        }

        @Test("ShaderMaterial skips built-in declarations already present in source")
        func explicitBuiltinsNotDuplicated() async throws {
            let renderer = try makeRenderer()
            let scene = makeScene()
            let material = ShaderMaterial(
                parameters: .init(
                    vertexShader: """
                        // uniform mat4 modelMatrix;
                        attribute vec3 position;
                        uniform mat4 modelViewMatrix;
                        uniform mat4 projectionMatrix;
                        void main() {
                            gl_Position = projectionMatrix * modelViewMatrix * modelMatrix * vec4(position, 1.0);
                        }
                        """,
                    fragmentShader: "void main() { gl_FragColor = vec4(1.0, 0.0, 0.0, 1.0); }",
                )
            )
            scene.add(Mesh(BoxGeometry(1, 1, 1), material))
            renderer.render(scene, makeOrthoCamera())
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [255, 0, 0, 255])
            #expect(renderer.lastShaderMaterialError == nil)
        }

        @Test("RawShaderMaterial renders with explicit uniform and attribute declarations")
        func rawShaderMaterial() async throws {
            let renderer = try makeRenderer()
            let scene = makeScene()
            let material = RawShaderMaterial()
            material.vertexShader = """
                attribute vec3 position;
                uniform mat4 modelViewMatrix;
                uniform mat4 projectionMatrix;
                void main() {
                    gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
                }
                """
            material.fragmentShader = """
                uniform vec4 tint;
                void main() {
                    gl_FragColor = tint;
                }
                """
            material.uniforms = ["tint": Uniform(Vector4(0, 1, 0, 1))]
            scene.add(Mesh(BoxGeometry(1, 1, 1), material))
            renderer.render(scene, makeOrthoCamera())
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [0, 255, 0, 255])
        }

        @Test("Material defines select preprocessor branches")
        func definesBranch() async throws {
            let renderer = try makeRenderer()
            let scene = makeScene()
            let material = ShaderMaterial(
                parameters: .init(
                    vertexShader: defaultVertexShader,
                    fragmentShader: """
                        void main() {
                        #ifdef USE_GREEN
                            gl_FragColor = vec4(0.0, 1.0, 0.0, 1.0);
                        #else
                            gl_FragColor = vec4(1.0, 0.0, 0.0, 1.0);
                        #endif
                        }
                        """,
                )
            )
            material.defines = ["USE_GREEN": "1"]
            scene.add(Mesh(BoxGeometry(1, 1, 1), material))
            let camera = makeOrthoCamera()
            renderer.render(scene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [0, 255, 0, 255])
            #expect(renderer.pipelineCache.pipelineCount == 1)

            material.defines = [:]
            renderer.render(scene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [255, 0, 0, 255])
            #expect(renderer.pipelineCache.pipelineCount == 2)
        }

        @Test("Normal attribute and normalMatrix reach the fragment shader through a varying")
        func normalVarying() async throws {
            let renderer = try makeRenderer()
            let scene = makeScene()
            let material = ShaderMaterial(
                parameters: .init(
                    vertexShader: """
                        varying vec3 vNormal;
                        void main() {
                            vNormal = normalMatrix * normal;
                            gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
                        }
                        """,
                    fragmentShader: """
                        varying vec3 vNormal;
                        void main() {
                            gl_FragColor = vec4(vNormal.z, 0.0, 0.0, 1.0);
                        }
                        """,
                )
            )
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            renderer.render(scene, makeOrthoCamera(left: -1, right: 1, top: 1, bottom: -1))
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [255, 0, 0, 255])
        }

        @Test("Built-in isOrthographic uniform reflects the camera type")
        func isOrthographicUniform() async throws {
            let renderer = try makeRenderer()
            let scene = makeScene()
            let material = ShaderMaterial(
                parameters: .init(
                    vertexShader: defaultVertexShader,
                    fragmentShader: """
                        void main() {
                            if (isOrthographic) {
                                gl_FragColor = vec4(0.0, 1.0, 0.0, 1.0);
                            } else {
                                gl_FragColor = vec4(1.0, 0.0, 0.0, 1.0);
                            }
                        }
                        """,
                )
            )
            scene.add(Mesh(BoxGeometry(1, 1, 1), material))
            renderer.render(scene, makeOrthoCamera())
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [0, 255, 0, 255])

            renderer.render(scene, makePerspectiveCamera())
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [255, 0, 0, 255])
        }

        @Test("ShaderMaterial honors side culling")
        func sideCulling() async throws {
            let renderer = try makeRenderer()
            let camera = makeOrthoCamera(left: -1, right: 1, top: 1, bottom: -1)
            let material = ShaderMaterial(
                parameters: .init(
                    vertexShader: defaultVertexShader,
                    fragmentShader: "void main() { gl_FragColor = vec4(1.0, 0.0, 0.0, 1.0); }",
                )
            )
            let mesh = Mesh(PlaneGeometry(4, 4), material)
            let scene = makeScene()
            scene.add(mesh)
            renderer.render(scene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [255, 0, 0, 255])

            mesh.rotation.y = CGFloat.pi
            renderer.render(scene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [0, 255, 0, 255])

            material.side = .back
            renderer.render(scene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [255, 0, 0, 255])

            material.side = .double
            renderer.render(scene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [255, 0, 0, 255])
        }

        @Test("Transparent ShaderMaterial blends with source alpha")
        func transparentBlend() async throws {
            let renderer = try makeRenderer()
            let scene = makeScene(background: Color(0, 0, 1))
            let material = ShaderMaterial(
                parameters: .init(
                    transparent: true,
                    vertexShader: defaultVertexShader,
                    fragmentShader: "void main() { gl_FragColor = vec4(1.0, 0.0, 0.0, 0.5); }",
                )
            )
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            renderer.render(scene, makeOrthoCamera(left: -1, right: 1, top: 1, bottom: -1))
            let blended = pixel(try await renderer.readPixels(), 64, 64)
            let expected = UInt8((LinearToSRGB(0.5) * 255).rounded())
            #expect(blended[0] == expected)
            #expect(blended[1] == 0)
            #expect(blended[2] == expected)
            #expect(blended[3] == 255)
        }

        @Test("Missing or non-Texture samplers bind a white fallback and record a diagnostic")
        func samplerFallback() async throws {
            let renderer = try makeRenderer()
            let scene = makeScene()
            let material = ShaderMaterial(
                parameters: .init(
                    vertexShader: """
                        varying vec2 vUv;
                        void main() {
                            vUv = uv;
                            gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
                        }
                        """,
                    fragmentShader: """
                        uniform sampler2D map;
                        varying vec2 vUv;
                        void main() {
                            gl_FragColor = texture2D(map, vUv);
                        }
                        """,
                )
            )
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            let camera = makeOrthoCamera(left: -1, right: 1, top: 1, bottom: -1)

            renderer.render(scene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [255, 255, 255, 255])
            let missing = try #require(renderer.lastShaderMaterialError)
            guard case .shaderCompilation(let missingMessage) = missing else {
                Issue.record("Unexpected error: \(missing)")
                return
            }
            #expect(missingMessage.contains("sampler2D uniform 'map'"))
            #expect(missingMessage.contains("missing from material.uniforms"))

            material.uniforms = ["map": Uniform(CGFloat(1))]
            renderer.render(scene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [255, 255, 255, 255])
            let nonTexture = try #require(renderer.lastShaderMaterialError)
            guard case .shaderCompilation(let nonTextureMessage) = nonTexture else {
                Issue.record("Unexpected error: \(nonTexture)")
                return
            }
            #expect(nonTextureMessage.contains("sampler2D uniform 'map'"))
            #expect(nonTextureMessage.contains("expects a Texture value"))
        }

        @Test("Standard fragment includes apply tone mapping and output encoding")
        func fragmentIncludes() async throws {
            let renderer = try makeRenderer()
            renderer.toneMapping = .linear
            renderer.toneMappingExposure = 0.5
            let scene = makeScene()
            let material = ShaderMaterial(
                parameters: .init(
                    vertexShader: defaultVertexShader,
                    fragmentShader: """
                        void main() {
                            gl_FragColor = vec4(1.0, 1.0, 1.0, 1.0);
                            #include <tonemapping_fragment>
                            #include <colorspace_fragment>
                        }
                        """,
                )
            )
            scene.add(Mesh(BoxGeometry(1, 1, 1), material))
            renderer.render(scene, makeOrthoCamera())
            let readback = try await renderer.readPixels()
            let rendered = pixel(readback, 64, 64)
            let expected = UInt8((LinearToSRGB(0.5) * 255).rounded())
            #expect(abs(Int(rendered[0]) - Int(expected)) <= 2)
            #expect(rendered[3] == 255)
        }

        @Test("Standard common and packing includes expose helper functions")
        func commonAndPackingIncludes() async throws {
            let renderer = try makeRenderer()
            let scene = makeScene()
            let material = ShaderMaterial(
                parameters: .init(
                    vertexShader: defaultVertexShader,
                    fragmentShader: """
                        #include <common>
                        #include <packing>
                        void main() {
                            vec4 packedDepth = packDepthToRGBA(0.5);
                            float unpacked = unpackRGBAToDepth(packedDepth);
                            float perspective = viewZToPerspectiveDepth(-5.0, 0.1, 100.0);
                            gl_FragColor = vec4(perspective, unpacked, rand(vec2(0.5, 0.5)), 1.0);
                        }
                        """,
                )
            )
            scene.add(Mesh(BoxGeometry(1, 1, 1), material))
            renderer.render(scene, makeOrthoCamera())
            if let error = renderer.lastShaderMaterialError {
                Issue.record("ShaderMaterial error: \(error)")
            }
            let readback = try await renderer.readPixels()
            let rendered = pixel(readback, 64, 64)
            #expect(Int(rendered[0]) >= 245, "pixel \(rendered)")
            #expect(abs(Int(rendered[1]) - Int((LinearToSRGB(0.5) * 255).rounded())) <= 4, "pixel \(rendered)")
            #expect(rendered[3] == 255)
        }

        @Test("Invalid GLSL skips the mesh and records a readable diagnostic")
        func invalidShader() async throws {
            let renderer = try makeRenderer()
            let scene = makeScene()
            let material = ShaderMaterial(
                parameters: .init(
                    name: "BrokenShader",
                    vertexShader: defaultVertexShader,
                    fragmentShader: """
                        void main() {
                            gl_FragColor = vec4(missingValue, 0.0, 0.0, 1.0);
                        }
                        """,
                )
            )
            scene.add(Mesh(BoxGeometry(1, 1, 1), material))
            let camera = makeOrthoCamera()
            renderer.render(scene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [0, 255, 0, 255])
            let error = try #require(renderer.lastShaderMaterialError)
            guard case .shaderCompilation(let message) = error else {
                Issue.record("Unexpected error: \(error)")
                return
            }
            #expect(message.contains("BrokenShader"))
            #expect(message.contains("stage: fragment"))
            #expect(message.contains("line: 2"))
            #expect(message.contains("column:"))
            #expect(message.contains("Unknown identifier 'missingValue'"))

            let validScene = makeScene()
            let validMaterial = ShaderMaterial(
                parameters: .init(
                    vertexShader: defaultVertexShader,
                    fragmentShader: "void main() { gl_FragColor = vec4(1.0, 0.0, 0.0, 1.0); }",
                )
            )
            validScene.add(Mesh(BoxGeometry(1, 1, 1), validMaterial))
            renderer.render(validScene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [255, 0, 0, 255])
            #expect(renderer.lastShaderMaterialError == nil)
        }

        @Test("GLSL3 materials report an unsupported version diagnostic")
        func glsl3Unsupported() async throws {
            let renderer = try makeRenderer()
            let scene = makeScene()
            let material = ShaderMaterial(
                parameters: .init(
                    name: "VersionedShader",
                    vertexShader: defaultVertexShader,
                    fragmentShader: "void main() { gl_FragColor = vec4(1.0, 0.0, 0.0, 1.0); }",
                )
            )
            material.glslVersion = .glsl3
            scene.add(Mesh(BoxGeometry(1, 1, 1), material))
            renderer.render(scene, makeOrthoCamera())
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [0, 255, 0, 255])
            let error = try #require(renderer.lastShaderMaterialError)
            guard case .shaderCompilation(let message) = error else {
                Issue.record("Unexpected error: \(error)")
                return
            }
            #expect(message.contains("VersionedShader"))
            #expect(message.contains("glslVersion '300 es' is not supported"))
        }

        @Test("Unsupported uniform value types skip the mesh with a diagnostic")
        func unsupportedUniformValue() async throws {
            let renderer = try makeRenderer()
            let scene = makeScene()
            let material = ShaderMaterial(
                parameters: .init(
                    name: "BadUniform",
                    uniforms: ["tint": Uniform("red")],
                    vertexShader: defaultVertexShader,
                    fragmentShader: """
                        uniform vec4 tint;
                        void main() {
                            gl_FragColor = tint;
                        }
                        """,
                )
            )
            scene.add(Mesh(BoxGeometry(1, 1, 1), material))
            renderer.render(scene, makeOrthoCamera())
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [0, 255, 0, 255])
            let error = try #require(renderer.lastShaderMaterialError)
            guard case .shaderCompilation(let message) = error else {
                Issue.record("Unexpected error: \(error)")
                return
            }
            #expect(message.contains("BadUniform"))
            #expect(message.contains("uniform 'tint' expects a vec4 value"))
            #expect(message.contains("String"))
        }

        @Test("Non-indexed ShaderMaterial triangles and missing uv defaults render")
        func nonIndexedGeometry() async throws {
            let renderer = try makeRenderer()
            let geometry = BufferGeometry()
            geometry.setAttribute(
                "position",
                Float32BufferAttribute([-1, -1, 0, 1, -1, 0, 0, 1, 0], 3),
            )
            let material = ShaderMaterial(
                parameters: .init(
                    vertexShader: """
                        varying vec2 vUv;
                        void main() {
                            vUv = uv;
                            gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
                        }
                        """,
                    fragmentShader: """
                        varying vec2 vUv;
                        void main() {
                            gl_FragColor = vec4(vUv, 0.0, 1.0);
                        }
                        """,
                )
            )
            let scene = makeScene()
            scene.add(Mesh(geometry, material))
            renderer.render(scene, makeOrthoCamera(left: -1, right: 1, top: 1, bottom: -1))
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [0, 0, 0, 255])
            #expect(renderer.lastShaderMaterialError == nil)
        }
    }
#endif
