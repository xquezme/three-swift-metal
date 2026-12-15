#if canImport(Metal)
    import Metal
    import Testing
    @testable import ThreeRenderMetal

    @Suite("Material shader library")
    struct MaterialShaderLibraryTests {
        private func compile(_ source: String, device: any MTLDevice) throws -> any MTLLibrary {
            try device.makeLibrary(source: source, options: nil)
        }

        private let shadowDefines: [String: String] = [
            "USE_SHADOWMAP": "",
            "SHADOWMAP_TYPE_PCF": "",
            "NUM_DIR_LIGHT_SHADOWS": "1",
            "NUM_SPOT_LIGHT_SHADOWS": "1",
        ]

        @Test("Registry provides material, map, and physical chunk names")
        func registryProvidesMaterialChunks() {
            let required = [
                "materialExtendedUniforms",
                "surfaceUniforms",
                "dashedParams",
                "lit_uv_pars_vertex",
                "lit_uv_vertex",
                "lit_uv_pars_fragment",
                "beginnormal_vertex",
                "displacementmap_pars_vertex",
                "displacementmap_vertex",
                "alphamap_pars_fragment",
                "alphamap_fragment",
                "aomap_pars_fragment",
                "aomap_fragment",
                "lightmap_pars_fragment",
                "lightmap_irradiance_fragment",
                "specularmap_pars_fragment",
                "specularmap_fragment",
                "normalmap_common",
                "normalmap_pars_fragment",
                "bumpmap_pars_fragment",
                "normal_fragment_maps",
                "clearcoat_pars_fragment",
                "clearcoat_normal_fragment_begin",
                "clearcoat_normal_fragment_maps",
                "clearcoat_fragment",
                "transmission_pars_fragment",
                "transmission_fragment",
                "matcap_pars_fragment",
                "gradientmap_pars_fragment",
                "gradientmap_common",
                "shadowmask_pars_fragment",
            ]
            for name in required {
                #expect(ShaderChunks.chunks[name] != nil, "missing chunk \(name)")
            }
        }

        @Test("New built-in material shaders compile with Metal")
        @MainActor
        func newShadersCompile() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let cases: [(String, BuiltinShader, (([String: String]) throws -> String))] = [
                ("normal", MeshNormalShader.shader, MeshNormalShader.make),
                ("depth", MeshDepthShader.shader, MeshDepthShader.make),
                ("distance", MeshDistanceShader.shader, MeshDistanceShader.make),
                ("toon", MeshToonShader.shader, MeshToonShader.make),
                ("matcap", MeshMatcapShader.shader, MeshMatcapShader.make),
                ("shadow", ShadowShader.shader, ShadowShader.make),
                ("line dashed", LineDashedShader.shader, LineDashedShader.make),
            ]
            for (label, shader, make) in cases {
                let source = try make([:])
                #expect(!source.contains("<three:"), "\(label): unresolved chunk")
                let library = try compile(source, device: device)
                #expect(library.makeFunction(name: shader.vertexFunction) != nil, "\(label): vertex")
                #expect(library.makeFunction(name: shader.fragmentFunction) != nil, "\(label): fragment")
            }
        }

        @Test("New material feature variants compile with Metal")
        @MainActor
        func newShaderVariantsCompile() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let lightDefines: [String: String] = [
                "NUM_DIR_LIGHTS": "1",
                "NUM_POINT_LIGHTS": "1",
                "NUM_SPOT_LIGHTS": "1",
                "NUM_HEMI_LIGHTS": "1",
            ]
            let variants: [(String, BuiltinShader, (([String: String]) throws -> String), [String: String])] = [
                (
                    "normal tangent",
                    MeshNormalShader.shader,
                    MeshNormalShader.make,
                    [
                        "USE_NORMALMAP": "",
                        "USE_NORMALMAP_TANGENTSPACE": "",
                        "DOUBLE_SIDED": "",
                        "FLAT_SHADED": "",
                        "RAW_SRGB_OUTPUT": "",
                    ],
                ),
                (
                    "normal object",
                    MeshNormalShader.shader,
                    MeshNormalShader.make,
                    ["USE_NORMALMAP": "", "USE_NORMALMAP_OBJECTSPACE": "", "USE_BUMPMAP": ""],
                ),
                (
                    "normal displacement",
                    MeshNormalShader.shader,
                    MeshNormalShader.make,
                    ["USE_DISPLACEMENTMAP": "", "DISPLACEMENTMAP_UV": "uv1"],
                ),
                (
                    "depth rgba",
                    MeshDepthShader.shader,
                    MeshDepthShader.make,
                    [
                        "DEPTH_PACKING": "3201",
                        "USE_MAP": "",
                        "USE_ALPHAMAP": "",
                        "USE_ALPHATEST": "",
                        "USE_DISPLACEMENTMAP": "",
                        "RAW_SRGB_OUTPUT": "",
                    ],
                ),
                (
                    "depth rg",
                    MeshDepthShader.shader,
                    MeshDepthShader.make,
                    ["DEPTH_PACKING": "3203"],
                ),
                (
                    "distance",
                    MeshDistanceShader.shader,
                    MeshDistanceShader.make,
                    [
                        "USE_MAP": "",
                        "USE_ALPHAMAP": "",
                        "USE_ALPHATEST": "",
                        "USE_DISPLACEMENTMAP": "",
                        "RAW_SRGB_OUTPUT": "",
                    ],
                ),
                (
                    "matcap",
                    MeshMatcapShader.shader,
                    MeshMatcapShader.make,
                    [
                        "USE_MATCAP": "",
                        "USE_MAP": "",
                        "USE_ALPHAMAP": "",
                        "USE_NORMALMAP": "",
                        "USE_NORMALMAP_TANGENTSPACE": "",
                        "USE_BUMPMAP": "",
                        "USE_DISPLACEMENTMAP": "",
                        "USE_COLOR_ALPHA": "",
                        "USE_FOG": "",
                    ],
                ),
                (
                    "toon",
                    MeshToonShader.shader,
                    MeshToonShader.make,
                    lightDefines.merging([
                        "USE_MAP": "",
                        "USE_GRADIENTMAP": "",
                        "USE_EMISSIVEMAP": "",
                        "USE_NORMALMAP": "",
                        "USE_NORMALMAP_TANGENTSPACE": "",
                        "USE_BUMPMAP": "",
                        "USE_ALPHAMAP": "",
                        "USE_AOMAP": "",
                        "USE_LIGHTMAP": "",
                        "USE_DISPLACEMENTMAP": "",
                        "USE_ALPHATEST": "",
                        "FLAT_SHADED": "",
                        "USE_COLOR_ALPHA": "",
                        "USE_FOG": "",
                    ]) { _, new in new }.merging(shadowDefines) { _, new in new },
                ),
                (
                    "shadow",
                    ShadowShader.shader,
                    ShadowShader.make,
                    shadowDefines.merging(["RECEIVE_SHADOW": "", "USE_FOG": ""]) { _, new in new },
                ),
                (
                    "dashed",
                    LineDashedShader.shader,
                    LineDashedShader.make,
                    [
                        "USE_MAP": "",
                        "USE_COLOR_ALPHA": "",
                        "USE_ALPHATEST": "",
                        "USE_FOG": "",
                    ],
                ),
            ]
            for (label, shader, make, defines) in variants {
                let source = try make(defines)
                for key in defines.keys {
                    #expect(source.contains("#define \(key)"), "\(label): missing define \(key)")
                }
                let library = try compile(source, device: device)
                #expect(library.makeFunction(name: shader.vertexFunction) != nil, "\(label): vertex")
                #expect(library.makeFunction(name: shader.fragmentFunction) != nil, "\(label): fragment")
            }
        }

        @Test("Lit map and physical feature variants compile with Metal")
        @MainActor
        func litMapVariantsCompile() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let base: [String: String] = [
                "NUM_DIR_LIGHTS": "1",
                "NUM_POINT_LIGHTS": "1",
                "NUM_SPOT_LIGHTS": "1",
                "NUM_HEMI_LIGHTS": "1",
            ]
            let allMaps: [String: String] = [
                "USE_MAP": "",
                "USE_EMISSIVEMAP": "",
                "USE_ROUGHNESSMAP": "",
                "USE_METALNESSMAP": "",
                "USE_NORMALMAP": "",
                "USE_NORMALMAP_TANGENTSPACE": "",
                "USE_BUMPMAP": "",
                "USE_WRAP_MAPS": "",
                "USE_ALPHAMAP": "",
                "USE_AOMAP": "",
                "USE_LIGHTMAP": "",
                "USE_SPECULARMAP": "",
                "USE_DISPLACEMENTMAP": "",
                "FLAT_SHADED": "",
                "USE_ALPHATEST": "",
                "USE_COLOR_ALPHA": "",
            ]
            let physical: [String: String] = [
                "PHYSICAL": "",
                "USE_CLEARCOAT": "",
                "USE_CLEARCOATMAP": "",
                "USE_CLEARCOAT_ROUGHNESSMAP": "",
                "USE_CLEARCOAT_NORMALMAP": "",
                "USE_TRANSMISSION": "",
                "USE_TRANSMISSIONMAP": "",
                "USE_THICKNESSMAP": "",
            ]
            let cases: [(String, BuiltinShader, (([String: String]) throws -> String))] = [
                ("lambert", MeshLambertShader.shader, MeshLambertShader.make),
                ("phong", MeshPhongShader.shader, MeshPhongShader.make),
                ("standard", MeshStandardShader.shader, MeshStandardShader.make),
            ]
            for (label, shader, make) in cases {
                for (variant, extra) in [
                    ("maps", allMaps), ("physical", physical),
                    ("combined", allMaps.merging(physical) { _, new in new }),
                ] {
                    var defines = base
                    for (key, value) in extra { defines[key] = value }
                    if variant == "physical" && label != "standard" {
                        continue
                    }
                    let source = try make(defines)
                    let library = try compile(source, device: device)
                    #expect(library.makeFunction(name: shader.vertexFunction) != nil, "\(label)/\(variant): vertex")
                    #expect(
                        library.makeFunction(name: shader.fragmentFunction) != nil,
                        "\(label)/\(variant): fragment",
                    )
                }
            }
        }

        @Test("Feature flags map shader defines to distinct pipeline bits")
        func featureFlags() {
            let base = ShaderFeatureFlags.flags(for: [:])
            let map = ShaderFeatureFlags.flags(for: ["USE_MAP": ""])
            let normal = ShaderFeatureFlags.flags(for: ["USE_NORMALMAP": "", "USE_NORMALMAP_TANGENTSPACE": ""])
            let clearcoat = ShaderFeatureFlags.flags(for: ["PHYSICAL": "", "USE_CLEARCOAT": ""])
            let uv1 = ShaderFeatureFlags.flags(for: ["USE_UV1": ""])
            let uv2 = ShaderFeatureFlags.flags(for: ["USE_UV2": ""])
            let wireframe = ShaderFeatureFlags.flags(for: ["USE_MAP": ""], wireframe: true)
            #expect(base == 0)
            #expect(map != base)
            #expect(normal != map)
            #expect(clearcoat != map)
            #expect(uv1 == ShaderFeatureFlags.uvChannel1)
            #expect(uv2 == ShaderFeatureFlags.uvChannel2)
            #expect(wireframe & ShaderFeatureFlags.wireframe != 0)
            #expect(wireframe & ShaderFeatureFlags.map != 0)
        }

        @Test("Swift material uniform mirrors match MSL layouts")
        func materialUniformLayouts() {
            #expect(GPUUniformPacker.bytes(of: ThreeSurfaceUniforms()).count == 368)
            let surface: [(String, Int)] = [
                ("modelMatrix", 0),
                ("modelViewMatrix", 64),
                ("projectionMatrix", 128),
                ("normalMatrix", 192),
                ("color", 240),
                ("emissive", 256),
                ("fogColor", 272),
                ("cameraPosition", 288),
                ("opacity", 304),
                ("alphaTest", 308),
                ("fogNear", 312),
                ("fogFar", 316),
                ("fogDensity", 320),
                ("toneMappingExposure", 324),
                ("reference", 336),
                ("params", 352),
            ]
            for (name, expected) in surface {
                #expect(GPUUniformPacker.fieldOffsets(of: ThreeSurfaceUniforms())[name] == expected, "surface \(name)")
            }
            #expect(GPUUniformPacker.bytes(of: ThreeMaterialExtendedUniforms()).count == 880)
            let extended: [(String, Int)] = [
                ("mapTransform", 0),
                ("emissiveMapTransform", 48),
                ("roughnessMapTransform", 96),
                ("metalnessMapTransform", 144),
                ("normalMapTransform", 192),
                ("bumpMapTransform", 240),
                ("displacementMapTransform", 288),
                ("alphaMapTransform", 336),
                ("aoMapTransform", 384),
                ("lightMapTransform", 432),
                ("specularMapTransform", 480),
                ("clearcoatMapTransform", 528),
                ("clearcoatRoughnessMapTransform", 576),
                ("clearcoatNormalMapTransform", 624),
                ("transmissionMapTransform", 672),
                ("thicknessMapTransform", 720),
                ("mapParams", 768),
                ("mapParams2", 784),
                ("clearcoatParams", 800),
                ("transmissionParams", 816),
                ("attenuationColor", 832),
                ("specularParams", 848),
                ("specularColor", 864),
            ]
            for (name, expected) in extended {
                #expect(
                    GPUUniformPacker.fieldOffsets(of: ThreeMaterialExtendedUniforms())[name] == expected,
                    "extended \(name)",
                )
            }
            #expect(GPUUniformPacker.bytes(of: ThreeDashedParams()).count == 16)
        }
    }
#endif
