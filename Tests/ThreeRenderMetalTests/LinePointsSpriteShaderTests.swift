import simd

#if canImport(Metal)
    import Metal
    import Testing
    @testable import ThreeRenderMetal

    @MainActor
    @Suite("LinePointsSpriteShaders")
    struct LinePointsSpriteShaderTests {
        private func compile(_ source: String, device: any MTLDevice) throws -> any MTLLibrary {
            try device.makeLibrary(source: source, options: nil)
        }

        @Test("Registry provides line, points, and sprite chunk names")
        func registryProvidesObjectChunks() {
            let required = [
                "pointsUniforms",
                "spriteUniforms",
                "map_particle_pars_fragment",
                "map_particle_fragment",
            ]
            for name in required {
                #expect(ShaderChunks.chunks[name] != nil, "missing chunk \(name)")
            }
        }

        @Test("LineBasicShader exposes its function names and compiles")
        @MainActor
        func lineBasicShaderCompiles() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let shader = LineBasicShader.shader
            #expect(shader.vertexFunction == "linebasic_vert")
            #expect(shader.fragmentFunction == "linebasic_frag")
            #expect(shader.vertex.contains("#include <three:project_vertex>"))
            #expect(shader.fragment.contains("#include <three:alphatest_fragment>"))
            let source = try LineBasicShader.make()
            #expect(!source.contains("<three:"))
            #expect(source.contains("struct ThreeBasicUniforms"))
            #expect(!source.contains("texture2d<float> map [[texture(0)]]"))
            let library = try compile(source, device: device)
            #expect(library.makeFunction(name: shader.vertexFunction) != nil)
            #expect(library.makeFunction(name: shader.fragmentFunction) != nil)
        }

        @Test("LineBasicShader feature variants compile with Metal")
        @MainActor
        func lineBasicFeatureVariantsCompile() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let variants: [(String, [String: String])] = [
                ("color", ["USE_COLOR": ""]),
                ("color alpha", ["USE_COLOR_ALPHA": ""]),
                ("map", ["USE_MAP": ""]),
                ("alphatest", ["USE_ALPHATEST": ""]),
                ("fog", ["USE_FOG": ""]),
                ("fog exp2", ["USE_FOG": "", "FOG_EXP2": ""]),
                ("tone mapping", ["TONE_MAPPING": "", "TONE_MAPPING_ACES": ""]),
                ("srgb", ["SRGB_TRANSFER": ""]),
            ]
            for (label, defines) in variants {
                let source = try LineBasicShader.make(defines: defines)
                if defines["USE_MAP"] != nil {
                    #expect(source.contains("texture2d<float> map [[texture(0)]]"), "\(label)")
                    #expect(source.contains("sampler mapSampler [[sampler(0)]]"), "\(label)")
                } else {
                    #expect(!source.contains("texture2d<float> map [[texture(0)]]"), "\(label)")
                }
                let library = try compile(source, device: device)
                #expect(
                    library.makeFunction(name: LineBasicShader.shader.vertexFunction) != nil,
                    "\(label): vertex",
                )
                #expect(
                    library.makeFunction(name: LineBasicShader.shader.fragmentFunction) != nil,
                    "\(label): fragment",
                )
            }
        }

        @Test("PointsShader emits point size and point coordinate inputs")
        @MainActor
        func pointsShaderCompiles() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let shader = PointsShader.shader
            #expect(shader.vertexFunction == "points_vert")
            #expect(shader.fragmentFunction == "points_frag")
            #expect(shader.vertex.contains("[[point_size]]"))
            #expect(shader.fragment.contains("[[point_coord]]"))
            let source = try PointsShader.make()
            #expect(!source.contains("<three:"))
            #expect(source.contains("struct ThreePointsUniforms"))
            #expect(!source.contains("texture2d<float> map [[texture(0)]]"))
            let library = try compile(source, device: device)
            #expect(library.makeFunction(name: shader.vertexFunction) != nil)
            #expect(library.makeFunction(name: shader.fragmentFunction) != nil)
        }

        @Test("PointsShader feature variants compile with Metal")
        @MainActor
        func pointsFeatureVariantsCompile() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let variants: [(String, [String: String])] = [
                ("color", ["USE_COLOR": ""]),
                ("color alpha", ["USE_COLOR_ALPHA": ""]),
                ("map", ["USE_MAP": ""]),
                ("map with color", ["USE_MAP": "", "USE_COLOR": ""]),
                ("size attenuation", ["USE_SIZEATTENUATION": ""]),
                ("alphatest", ["USE_ALPHATEST": ""]),
                ("fog", ["USE_FOG": ""]),
                ("fog exp2", ["USE_FOG": "", "FOG_EXP2": ""]),
                ("tone mapping", ["TONE_MAPPING": "", "TONE_MAPPING_REINHARD": ""]),
                ("srgb", ["SRGB_TRANSFER": ""]),
            ]
            for (label, defines) in variants {
                let source = try PointsShader.make(defines: defines)
                if defines["USE_MAP"] != nil {
                    #expect(source.contains("texture2d<float> map [[texture(0)]]"), "\(label)")
                } else {
                    #expect(!source.contains("texture2d<float> map [[texture(0)]]"), "\(label)")
                }
                let library = try compile(source, device: device)
                #expect(
                    library.makeFunction(name: PointsShader.shader.vertexFunction) != nil,
                    "\(label): vertex",
                )
                #expect(
                    library.makeFunction(name: PointsShader.shader.fragmentFunction) != nil,
                    "\(label): fragment",
                )
            }
        }

        @Test("SpriteShader generates its quad from vertex_id and compiles")
        @MainActor
        func spriteShaderCompiles() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let shader = SpriteShader.shader
            #expect(shader.vertexFunction == "sprite_vert")
            #expect(shader.fragmentFunction == "sprite_frag")
            #expect(shader.vertex.contains("[[vertex_id]]"))
            #expect(shader.vertex.contains("uniforms.modelMatrix"))
            #expect(shader.vertex.contains("uniforms.center"))
            #expect(shader.vertex.contains("uniforms.rotation"))
            let source = try SpriteShader.make()
            #expect(!source.contains("<three:"))
            #expect(source.contains("struct ThreeSpriteUniforms"))
            #expect(!source.contains("texture2d<float> map [[texture(0)]]"))
            let library = try compile(source, device: device)
            #expect(library.makeFunction(name: shader.vertexFunction) != nil)
            #expect(library.makeFunction(name: shader.fragmentFunction) != nil)
        }

        @Test("SpriteShader feature variants compile with Metal")
        @MainActor
        func spriteFeatureVariantsCompile() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let variants: [(String, [String: String])] = [
                ("map", ["USE_MAP": ""]),
                ("size attenuation", ["USE_SIZEATTENUATION": ""]),
                ("map and size attenuation", ["USE_MAP": "", "USE_SIZEATTENUATION": ""]),
                ("alphatest", ["USE_ALPHATEST": ""]),
                ("fog", ["USE_FOG": ""]),
                ("fog exp2", ["USE_FOG": "", "FOG_EXP2": ""]),
                ("tone mapping", ["TONE_MAPPING": "", "TONE_MAPPING_ACES": ""]),
                ("srgb", ["SRGB_TRANSFER": ""]),
            ]
            for (label, defines) in variants {
                let source = try SpriteShader.make(defines: defines)
                if defines["USE_MAP"] != nil {
                    #expect(source.contains("texture2d<float> map [[texture(0)]]"), "\(label)")
                } else {
                    #expect(!source.contains("texture2d<float> map [[texture(0)]]"), "\(label)")
                }
                let library = try compile(source, device: device)
                #expect(
                    library.makeFunction(name: SpriteShader.shader.vertexFunction) != nil,
                    "\(label): vertex",
                )
                #expect(
                    library.makeFunction(name: SpriteShader.shader.fragmentFunction) != nil,
                    "\(label): fragment",
                )
            }
        }

        @Test("Points uniform mirror matches the MSL layout")
        func pointsUniformLayout() {
            typealias Uniforms = ThreePointsUniforms
            let base = Uniforms(
                modelViewMatrix: matrix_identity_double4x4,
                projectionMatrix: matrix_identity_double4x4,
                mapTransform: matrix_identity_double3x3,
                color: .zero,
                fogColor: .zero,
                opacity: 0,
                alphaTest: 0,
                size: 0,
                scale: 0,
                fogNear: 0,
                fogFar: 0,
                fogDensity: 0,
                toneMappingExposure: 0,
            )
            #expect(GPUUniformPacker.bytes(of: base).count == 240)
            let offsets: [(String, Int)] = [
                ("modelViewMatrix", 0),
                ("projectionMatrix", 64),
                ("mapTransform", 128),
                ("color", 176),
                ("fogColor", 192),
                ("opacity", 208),
                ("alphaTest", 212),
                ("size", 216),
                ("scale", 220),
                ("fogNear", 224),
                ("fogFar", 228),
                ("fogDensity", 232),
                ("toneMappingExposure", 236),
            ]
            for (name, expected) in offsets {
                let offset = GPUUniformPacker.fieldOffsets(of: base)[name]
                #expect(offset == expected, "\(name): \(String(describing: offset))")
            }
        }

        @Test("Sprite uniform mirror matches the MSL layout")
        func spriteUniformLayout() {
            typealias Uniforms = ThreeSpriteUniforms
            let base = Uniforms(
                modelViewMatrix: matrix_identity_double4x4,
                modelMatrix: matrix_identity_double4x4,
                projectionMatrix: matrix_identity_double4x4,
                mapTransform: matrix_identity_double3x3,
                color: .zero,
                fogColor: .zero,
                center: .zero,
                rotation: 0,
                opacity: 0,
                alphaTest: 0,
                fogNear: 0,
                fogFar: 0,
                fogDensity: 0,
                toneMappingExposure: 0,
            )
            #expect(GPUUniformPacker.bytes(of: base).count == 320)
            let offsets: [(String, Int)] = [
                ("modelViewMatrix", 0),
                ("modelMatrix", 64),
                ("projectionMatrix", 128),
                ("mapTransform", 192),
                ("color", 240),
                ("fogColor", 256),
                ("center", 272),
                ("rotation", 280),
                ("opacity", 284),
                ("alphaTest", 288),
                ("fogNear", 292),
                ("fogFar", 296),
                ("fogDensity", 300),
                ("toneMappingExposure", 304),
            ]
            for (name, expected) in offsets {
                let offset = GPUUniformPacker.fieldOffsets(of: base)[name]
                #expect(offset == expected, "\(name): \(String(describing: offset))")
            }
        }
    }
#endif
