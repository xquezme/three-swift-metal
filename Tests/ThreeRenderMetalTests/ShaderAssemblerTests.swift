#if canImport(Metal)
    import Metal
    import Testing
    @testable import ThreeRenderMetal

    @Suite("ShaderAssembler")
    struct ShaderAssemblerTests {
        @Test("Expands chunk includes recursively")
        func expandsIncludes() throws {
            let assembler = ShaderAssembler(
                chunks: [
                    "base": "#define THREE_BASE 1",
                    "nested": "#include <three:base>\n#define THREE_NESTED 2",
                ],
                prelude: "// prelude",
            )
            let source = """
                #include <three:nested>
                float value = THREE_BASE + THREE_NESTED;
                """
            let output = try assembler.assemble(source: source)
            #expect(output.contains("#define THREE_BASE 1"))
            #expect(output.contains("#define THREE_NESTED 2"))
            #expect(output.contains("float value = THREE_BASE + THREE_NESTED;"))
            #expect(!output.contains("<three:"))
        }

        @Test("Injects defines in sorted key order after the prelude")
        func sortedDefines() throws {
            let assembler = ShaderAssembler(chunks: [:], prelude: "// prelude")
            let output = try assembler.assemble(
                source: "float x;",
                defines: ["ZETA": "1", "ALPHA": "2", "MIDDLE": ""],
            )
            let preludeRange = try #require(output.range(of: "// prelude"))
            let alphaRange = try #require(output.range(of: "#define ALPHA 2"))
            let middleRange = try #require(output.range(of: "#define MIDDLE"))
            let zetaRange = try #require(output.range(of: "#define ZETA 1"))
            #expect(preludeRange.lowerBound < alphaRange.lowerBound)
            #expect(alphaRange.lowerBound < middleRange.lowerBound)
            #expect(middleRange.lowerBound < zetaRange.lowerBound)
            #expect(output.contains("float x;"))
        }

        @Test("Missing chunk reports the include line")
        func missingChunk() {
            let assembler = ShaderAssembler(chunks: ["known": "float known;"], prelude: "// prelude")
            let source = "float before;\n#include <three:missing>\nfloat after;"
            do {
                _ = try assembler.assemble(source: source)
                Issue.record("Expected missingChunk error")
            } catch let error as ShaderAssemblerError {
                #expect(error == .missingChunk(name: "missing", line: 2))
                #expect(error.description.contains("line 2"))
                #expect(error.description.contains("missing"))
            } catch {
                Issue.record("Unexpected error: \(error)")
            }
        }

        @Test("Recursive chunk includes are rejected")
        func recursiveChunk() {
            let assembler = ShaderAssembler(
                chunks: [
                    "a": "#include <three:b>",
                    "b": "#include <three:a>",
                ],
                prelude: "",
            )
            do {
                _ = try assembler.assemble(source: "#include <three:a>")
                Issue.record("Expected recursiveInclude error")
            } catch let error as ShaderAssemblerError {
                #expect(error == .recursiveInclude(name: "a", line: 1))
            } catch {
                Issue.record("Unexpected error: \(error)")
            }
        }

        @MainActor
        @Test("Assembled prelude chunks compile as Metal source")
        func compilesAssembledSource() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let context = try MetalContext(device: device)
            let source = """
                #include <three:common>
                #include <three:color>
                #include <three:frameUniforms>
                #include <three:objectUniforms>

                struct AssembledOut {
                    float4 position [[position]];
                    float4 color;
                };

                vertex AssembledOut assembledVertex(uint vertexID [[vertex_id]]) {
                    AssembledOut out;
                    out.position = float4(0.0f, 0.0f, 0.0f, 1.0f);
                    out.color = float4(threeSaturate(float3(1.0f, 0.5f, 0.0f)), 1.0f);
                    return out;
                }

                fragment float4 assembledFragment(
                    AssembledOut in [[stage_in]],
                    constant ThreeFrameUniforms &frame [[buffer(0)]],
                    constant ThreeObjectUniforms &object [[buffer(1)]]
                ) {
                    float3 linear = threeSRGBToLinear(in.color.rgb);
                    float3 srgb = threeLinearToSRGB(linear);
                    float luminance = threeLuminance(srgb);
                    float weight = frame.flags == 0 ? 1.0f : frame.time;
                    float3 premultiplied = threePremultiplyAlpha(object.color.rgb, 0.5f);
                    return float4(srgb * weight + premultiplied * luminance * 0.0f, 1.0f);
                }
                """
            let assembled = try ShaderAssembler().assemble(source: source, defines: ["THREE_ASSEMBLED": "1"])
            let library = try context.makeLibrary(
                source: assembled,
                material: "AssembledTest",
                defines: ["THREE_ASSEMBLED": "1"],
            )
            #expect(library.functionNames.contains("assembledVertex"))
            #expect(library.functionNames.contains("assembledFragment"))
        }
    }
#endif
