import simd

#if canImport(Metal)
    import Metal
    import Testing
    @testable import ThreeRenderMetal

    @Suite("BuiltinShaderLibrary")
    struct BuiltinShaderLibraryTests {
        private func compile(_ source: String, device: any MTLDevice) throws -> any MTLLibrary {
            try device.makeLibrary(source: source, options: nil)
        }

        @Test("Registry provides the MeshBasic chunk names")
        func registryProvidesChunks() {
            let required = [
                "common",
                "packing",
                "color_pars_vertex",
                "color_vertex",
                "color_pars_fragment",
                "color_fragment",
                "uv_pars_vertex",
                "uv_vertex",
                "uv_pars_fragment",
                "map_pars_fragment",
                "map_fragment",
                "alphatest_fragment",
                "fog_pars_vertex",
                "fog_vertex",
                "fog_pars_fragment",
                "fog_fragment",
                "tonemapping_pars_fragment",
                "tonemapping_fragment",
                "colorspace_fragment",
                "worldpos_vertex",
                "begin_vertex",
                "project_vertex",
            ]
            for name in required {
                #expect(ShaderChunks.chunks[name] != nil, "missing chunk \(name)")
            }
        }

        @Test("Unknown chunk names report the include line")
        func unknownChunk() {
            let assembler = ShaderAssembler(chunks: ShaderChunks.chunks)
            do {
                _ = try assembler.assemble(source: "float before;\n#include <three:no_such_chunk>")
                Issue.record("Expected missingChunk error")
            } catch let error as ShaderAssemblerError {
                #expect(error == .missingChunk(name: "no_such_chunk", line: 2))
            } catch {
                Issue.record("Unexpected error: \(error)")
            }
        }

        @Test("BuiltinShader exposes Three.js names and templates")
        func builtinShaderEntry() {
            let shader = MeshBasicShader.shader
            #expect(shader.vertexFunction == "basic_vert")
            #expect(shader.fragmentFunction == "basic_frag")
            #expect(shader.vertex.contains("#include <three:begin_vertex>"))
            #expect(shader.vertex.contains("#include <three:project_vertex>"))
            #expect(shader.vertex.contains("#include <three:fog_vertex>"))
            #expect(shader.fragment.contains("#include <three:map_fragment>"))
            #expect(shader.fragment.contains("#include <three:alphatest_fragment>"))
            #expect(shader.source.contains(shader.vertex))
            #expect(shader.source.contains(shader.fragment))
        }

        @Test("Default MeshBasic source expands chunks and omits map parameters")
        func defaultSourceAssembly() throws {
            let source = try MeshBasicShader.make()
            #expect(!source.contains("<three:"))
            #expect(source.contains("struct ThreeBasicUniforms"))
            #expect(source.contains("vertex ThreeBasicVertexOut basic_vert"))
            #expect(source.contains("fragment float4 basic_frag"))
            #expect(!source.contains("texture2d<float> map [[texture(0)]]"))
            #expect(!source.contains("sampler mapSampler [[sampler(0)]]"))
            #expect(!source.contains("#define USE_MAP"))
        }

        @Test("Default MeshBasic shader compiles with Metal")
        @MainActor
        func defaultShaderCompiles() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let source = try MeshBasicShader.make()
            let library = try compile(source, device: device)
            #expect(library.makeFunction(name: "basic_vert") != nil)
            #expect(library.makeFunction(name: "basic_frag") != nil)
        }

        @Test("Assembled source injects defines in sorted key order")
        func sortedDefines() throws {
            let source = try MeshBasicShader.make(
                defines: ["ZETA": "2", "USE_FOG": "", "USE_MAP": "", "ALPHA": "1"]
            )
            let alpha = try #require(source.range(of: "#define ALPHA 1"))
            let fog = try #require(source.range(of: "#define USE_FOG"))
            let map = try #require(source.range(of: "#define USE_MAP"))
            let zeta = try #require(source.range(of: "#define ZETA 2"))
            #expect(alpha.lowerBound < fog.lowerBound)
            #expect(fog.lowerBound < map.lowerBound)
            #expect(map.lowerBound < zeta.lowerBound)
            #expect(!source.contains("<three:"))
        }

        @Test("USE_MAP adds texture and sampler parameters and compiles")
        @MainActor
        func useMapVariant() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let source = try MeshBasicShader.make(defines: ["USE_MAP": ""])
            #expect(source.contains("#define USE_MAP"))
            #expect(source.contains("texture2d<float> map [[texture(0)]]"))
            #expect(source.contains("sampler mapSampler [[sampler(0)]]"))
            let library = try compile(source, device: device)
            #expect(library.makeFunction(name: "basic_vert") != nil)
            #expect(library.makeFunction(name: "basic_frag") != nil)
        }

        @Test("Feature variants compile with Metal")
        @MainActor
        func featureVariantsCompile() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let variants: [(String, [String: String])] = [
                ("color", ["USE_COLOR": ""]),
                ("color alpha", ["USE_COLOR_ALPHA": ""]),
                ("uv", ["USE_UV": ""]),
                ("map", ["USE_MAP": "", "MAP_UV": "uv"]),
                ("alphatest", ["USE_ALPHATEST": ""]),
                ("alpha to coverage", ["USE_ALPHATEST": "", "ALPHA_TO_COVERAGE": ""]),
                ("fog", ["USE_FOG": ""]),
                ("fog exp2", ["USE_FOG": "", "FOG_EXP2": ""]),
                ("tone mapping linear", ["TONE_MAPPING": ""]),
                ("tone mapping linear define", ["TONE_MAPPING": "", "TONE_MAPPING_LINEAR": ""]),
                ("tone mapping reinhard", ["TONE_MAPPING": "", "TONE_MAPPING_REINHARD": ""]),
                ("tone mapping cineon", ["TONE_MAPPING": "", "TONE_MAPPING_CINEON": ""]),
                ("tone mapping aces", ["TONE_MAPPING": "", "TONE_MAPPING_ACES": ""]),
                ("tone mapping agx", ["TONE_MAPPING": "", "TONE_MAPPING_AGX": ""]),
                ("tone mapping neutral", ["TONE_MAPPING": "", "TONE_MAPPING_NEUTRAL": ""]),
                ("tone mapping custom", ["TONE_MAPPING": "", "TONE_MAPPING_CUSTOM": ""]),
                ("srgb transfer", ["SRGB_TRANSFER": ""]),
                (
                    "combined",
                    [
                        "USE_MAP": "",
                        "USE_COLOR": "",
                        "USE_ALPHATEST": "",
                        "USE_FOG": "",
                        "TONE_MAPPING": "",
                        "TONE_MAPPING_ACES": "",
                        "SRGB_TRANSFER": "",
                    ],
                ),
            ]
            for (label, defines) in variants {
                let source = try MeshBasicShader.make(defines: defines)
                for key in defines.keys {
                    #expect(source.contains("#define \(key)"), "\(label): missing define \(key)")
                }
                if defines["USE_MAP"] != nil {
                    #expect(source.contains("texture2d<float> map [[texture(0)]]"), "\(label)")
                    #expect(source.contains("sampler mapSampler [[sampler(0)]]"), "\(label)")
                } else {
                    #expect(!source.contains("texture2d<float> map [[texture(0)]]"), "\(label)")
                }
                let library = try compile(source, device: device)
                #expect(library.makeFunction(name: "basic_vert") != nil, "\(label): basic_vert")
                #expect(library.makeFunction(name: "basic_frag") != nil, "\(label): basic_frag")
                if defines["USE_ALPHATEST"] != nil {
                    #expect(source.contains("discard_fragment()"), "\(label)")
                }
            }
        }

        @Test("Packing chunk compiles as Metal source")
        @MainActor
        func packingChunkCompiles() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let source = try ShaderAssembler(chunks: ShaderChunks.chunks).assemble(
                source: """
                    #include <three:common>
                    #include <three:packing>

                    fragment float4 packingProbe() {
                        float4 packed = packDepthToRGBA(0.5f) + pack2HalfToRGBA(float2(0.25f, 0.75f));
                        float depth = unpackRGBAToDepth(float4(0.5f)) + unpackRGBToDepth(float3(0.5f));
                        depth += unpackRGToDepth(float2(0.5f));
                        depth += viewZToOrthographicDepth(-1.0f, 0.1f, 10.0f);
                        depth += orthographicDepthToViewZ(0.5f, 0.1f, 10.0f);
                        depth += viewZToPerspectiveDepth(-1.0f, 0.1f, 10.0f);
                        depth += perspectiveDepthToViewZ(0.5f, 0.1f, 10.0f);
                        float3 rgb = packNormalToRGB(float3(0.0f, 0.0f, 1.0f)) + unpackRGBToNormal(float3(0.5f));
                        return packed + float4(rgb * depth, depth) + float4(packDepthToRGB(0.5f), 0.0f)
                            + float4(packDepthToRG(0.5f), 0.0f, 0.0f) + float4(unpackRGBATo2Half(float4(0.5f)), 0.0f, 0.0f);
                    }
                    """
            )
            let library = try compile(source, device: device)
            #expect(library.makeFunction(name: "packingProbe") != nil)
        }

        @Test("Registry provides lit and lighting chunk names")
        func litChunkNames() {
            let required = [
                "litUniforms",
                "lightingUniforms",
                "normal_pars_vertex",
                "normal_vertex",
                "normal_pars_fragment",
                "normal_fragment_begin",
                "lights_pars_begin",
                "bsdfs",
                "emissivemap_pars_fragment",
                "emissivemap_fragment",
                "roughnessmap_pars_fragment",
                "roughnessmap_fragment",
                "metalnessmap_pars_fragment",
                "metalnessmap_fragment",
            ]
            for name in required {
                #expect(ShaderChunks.chunks[name] != nil, "missing chunk \(name)")
            }
        }

        @Test("Lit shader defaults compile with Metal")
        @MainActor
        func litShadersCompile() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let cases: [(String, BuiltinShader, (([String: String]) throws -> String))] = [
                ("lambert", MeshLambertShader.shader, MeshLambertShader.make),
                ("phong", MeshPhongShader.shader, MeshPhongShader.make),
                ("standard", MeshStandardShader.shader, MeshStandardShader.make),
            ]
            for (label, shader, make) in cases {
                let source = try make([:])
                #expect(!source.contains("<three:"), "\(label): unresolved chunk")
                #expect(source.contains("struct ThreeLitUniforms"), "\(label): lit uniforms")
                #expect(source.contains("struct ThreeLightingUniforms"), "\(label): lighting uniforms")
                let library = try compile(source, device: device)
                #expect(library.makeFunction(name: shader.vertexFunction) != nil, "\(label): vertex")
                #expect(library.makeFunction(name: shader.fragmentFunction) != nil, "\(label): fragment")
            }
        }

        @Test("Lit shader feature variants compile with Metal")
        @MainActor
        func litFeatureVariantsCompile() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let baseDefines: [String: String] = [
                "NUM_DIR_LIGHTS": "1",
                "NUM_POINT_LIGHTS": "1",
                "NUM_SPOT_LIGHTS": "1",
                "NUM_HEMI_LIGHTS": "1",
            ]
            let featureDefines: [(String, [String: String])] = [
                ("lit", [:]),
                ("map", ["USE_MAP": ""]),
                ("emissive map", ["USE_EMISSIVEMAP": ""]),
                ("color", ["USE_COLOR": ""]),
                ("alpha", ["USE_COLOR_ALPHA": "", "USE_ALPHATEST": ""]),
                ("fog", ["USE_FOG": ""]),
                ("fog exp2", ["USE_FOG": "", "FOG_EXP2": ""]),
                ("double sided", ["DOUBLE_SIDED": ""]),
                ("flip sided", ["FLIP_SIDED": ""]),
                ("tonemapping", ["TONE_MAPPING": "", "TONE_MAPPING_ACES": ""]),
                ("tonemapping cineon", ["TONE_MAPPING": "", "TONE_MAPPING_CINEON": ""]),
                ("tonemapping agx", ["TONE_MAPPING": "", "TONE_MAPPING_AGX": ""]),
                ("tonemapping neutral", ["TONE_MAPPING": "", "TONE_MAPPING_NEUTRAL": ""]),
                ("srgb", ["SRGB_TRANSFER": ""]),
                (
                    "all textures",
                    [
                        "USE_MAP": "",
                        "USE_EMISSIVEMAP": "",
                        "USE_ROUGHNESSMAP": "",
                        "USE_METALNESSMAP": "",
                    ],
                ),
            ]
            let cases: [(String, BuiltinShader, (([String: String]) throws -> String))] = [
                ("lambert", MeshLambertShader.shader, MeshLambertShader.make),
                ("phong", MeshPhongShader.shader, MeshPhongShader.make),
                ("standard", MeshStandardShader.shader, MeshStandardShader.make),
            ]
            for (label, shader, make) in cases {
                for (feature, featureDefines) in featureDefines {
                    var defines = baseDefines.merging(featureDefines) { _, new in new }
                    defines["NUM_DIR_LIGHTS"] = "1"
                    let source = try make(defines)
                    let library = try compile(source, device: device)
                    #expect(
                        library.makeFunction(name: shader.vertexFunction) != nil,
                        "\(label)/\(feature): vertex",
                    )
                    #expect(
                        library.makeFunction(name: shader.fragmentFunction) != nil,
                        "\(label)/\(feature): fragment",
                    )
                }
            }
        }

        @Test("Swift uniform mirror matches the MSL layout")
        func uniformLayout() {
            typealias Uniforms = ThreeBasicUniforms
            let base = Uniforms(
                modelMatrix: matrix_identity_double4x4,
                modelViewMatrix: matrix_identity_double4x4,
                projectionMatrix: matrix_identity_double4x4,
                normalMatrix: matrix_identity_double3x3,
                mapTransform: matrix_identity_double3x3,
                color: .zero,
                fogColor: .zero,
                cameraPosition: .zero,
                opacity: 0,
                alphaTest: 0,
                fogNear: 0,
                fogFar: 0,
                fogDensity: 0,
                toneMappingExposure: 0,
            )
            #expect(GPUUniformPacker.bytes(of: base).count == 368)
            let offsets: [(String, Int)] = [
                ("modelMatrix", 0),
                ("modelViewMatrix", 64),
                ("projectionMatrix", 128),
                ("normalMatrix", 192),
                ("mapTransform", 240),
                ("color", 288),
                ("fogColor", 304),
                ("cameraPosition", 320),
                ("opacity", 336),
                ("alphaTest", 340),
                ("fogNear", 344),
                ("fogFar", 348),
                ("fogDensity", 352),
                ("toneMappingExposure", 356),
            ]
            for (name, expected) in offsets {
                let offset = GPUUniformPacker.fieldOffsets(of: base)[name]
                #expect(offset == expected, "\(name): \(String(describing: offset))")
            }
        }
    }
#endif
