import Testing

@testable import ThreeShaderTranspiler

#if canImport(Metal)
    import Metal
#endif

private func transpilerError(from source: String, vertex: Bool = false) -> ShaderTranspilerError? {
    let transpiler = ShaderTranspiler()
    do {
        if vertex {
            _ = try transpiler.translateVertex(source)
        } else {
            _ = try transpiler.translateFragment(source)
        }
        return nil
    } catch let error as ShaderTranspilerError {
        return error
    } catch {
        return nil
    }
}

@Suite("ShaderTranspiler")
struct ShaderTranspilerTests {
    @Test("fragment red color translation")
    func fragmentRedColor() throws {
        let source = """
            void main() {
                gl_FragColor = vec4(1.0, 0.0, 0.0, 1.0);
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.hasPrefix("#include <metal_stdlib>\nusing namespace metal;\n\nfragment float4 fragment_main() {\n"))
        #expect(msl.contains("float4 threeOutput = float4(0.0, 0.0, 0.0, 0.0);"))
        #expect(msl.contains("threeOutput = float4(1.0, 0.0, 0.0, 1.0);"))
        #expect(msl.contains("return threeOutput;"))
        #expect(msl.hasSuffix("}\n"))
    }

    @Test("fragment gl_FragData output")
    func fragmentDataOutput() throws {
        let source = """
            void main() {
                gl_FragData[0] = vec4(0.0, 0.5, 1.0, 1.0);
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.contains("threeOutput = float4(0.0, 0.5, 1.0, 1.0);"))
        #expect(msl.contains("return threeOutput;"))
    }

    @Test("float literal forms")
    func floatLiteralForms() throws {
        let source = """
            void main() {
                gl_FragColor = vec4(.5, 1e-3, 1.0, 1.0);
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.contains("threeOutput = float4(0.5, 1.0e-3, 1.0, 1.0);"))
    }

    @Test("comments are ignored")
    func comments() throws {
        let source = """
            // leading comment
            void main() { /* inline */
                gl_FragColor = vec4(1.0, 0.0, 0.0, 1.0); // trailing
            }
            /* block
               comment */
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.contains("fragment float4 fragment_main() {"))
        #expect(msl.contains("threeOutput = float4(1.0, 0.0, 0.0, 1.0);"))
    }

    @Test("return statement")
    func returnStatement() throws {
        let source = """
            void main() {
                gl_FragColor = vec4(1.0, 0.0, 0.0, 1.0);
                return;
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.hasSuffix("    threeOutput = float4(1.0, 0.0, 0.0, 1.0);\n    return threeOutput;\n}\n"))
        #expect(msl.components(separatedBy: "return threeOutput;").count == 2)
    }

    @Test("float and int constructors")
    func scalarConstructors() throws {
        let source = """
            void main() {
                float scale = float(2);
                int count = int(1.0);
                gl_FragColor = vec4(scale, float(count), 0.0, 1.0);
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.contains("float scale = float(2);"))
        #expect(msl.contains("int count = int(1.0);"))
        #expect(msl.contains("threeOutput = float4(scale, float(count), 0.0, 1.0);"))
    }

    @Test("arithmetic precedence")
    func arithmeticPrecedence() throws {
        let source = """
            void main() {
                gl_FragColor = vec4(1.0 + 2.0 * 3.0, (1.0 + 2.0) * 3.0, 1.0 - 2.0 - 3.0, 12.0 / 3.0 / 2.0);
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.contains("float4(1.0 + 2.0 * 3.0, (1.0 + 2.0) * 3.0, 1.0 - 2.0 - 3.0, 12.0 / 3.0 / 2.0)"))
    }

    @Test("int literals convert to float in arithmetic and constructors")
    func implicitFloatConversion() throws {
        let source = """
            void main() {
                vec4 base = vec4(1.0, 0.0, 0.0, 1.0);
                gl_FragColor = base * 2 + vec4(1, 0.0, 0.0, 0.0);
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.contains("base * float4(float(2)) + float4(float(1), 0.0, 0.0, 0.0)"))
    }

    @Test("swizzles")
    func swizzles() throws {
        let source = """
            void main() {
                vec4 color = vec4(0.25, 0.5, 0.75, 1.0);
                vec2 uv = vec2(0.25, 0.5);
                vec3 rgb = color.rgb;
                vec2 rg = color.xy + uv;
                gl_FragColor = vec4(rg, rgb.z, color.a);
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.contains("float2 uv = float2(0.25, 0.5);"))
        #expect(msl.contains("float3 rgb = color.rgb;"))
        #expect(msl.contains("float2 rg = color.xy + uv;"))
        #expect(msl.contains("threeOutput = float4(rg, rgb.z, color.a);"))
    }

    @Test("local variable declarations and assignments")
    func localVariables() throws {
        let source = """
            void main() {
                float r = 1.0;
                float g;
                g = 0.0;
                float b = 0.0;
                float a = 1.0;
                vec4 color = vec4(r, g, b, a);
                gl_FragColor = color;
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.contains("float r = 1.0;"))
        #expect(msl.contains("float g;"))
        #expect(msl.contains("g = 0.0;"))
        #expect(msl.contains("float4 color = float4(r, g, b, a);"))
        #expect(msl.contains("threeOutput = color;"))
    }

    @Test("vector indexing")
    func vectorIndexing() throws {
        let source = """
            void main() {
                vec4 color = vec4(1.0, 0.5, 0.25, 1.0);
                float r = color[0];
                gl_FragColor = vec4(r, color[1], color[2], color[3]);
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.contains("float r = color[0];"))
        #expect(msl.contains("float4(r, color[1], color[2], color[3])"))
    }

    @Test("bool declarations and logical operators")
    func booleanLogic() throws {
        let source = """
            void main() {
                float x = 1.0;
                float y = 2.0;
                bool enabled = true;
                bool disabled = false;
                bool less = x < y && x == 1.0;
                bool different = x != y || !(y <= x);
                gl_FragColor = vec4(1.0, 0.0, 0.0, 1.0);
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.contains("bool enabled = true;"))
        #expect(msl.contains("bool disabled = false;"))
        #expect(msl.contains("bool less = x < y && x == 1.0;"))
        #expect(msl.contains("bool different = x != y || !(y <= x);"))
    }

    @Test("vertex gl_Position translation")
    func vertexPosition() throws {
        let source = """
            void main() {
                vec4 position = vec4(0.5, -0.5, 0.0, 1.0);
                gl_Position = position;
            }
            """
        let msl = try ShaderTranspiler().translateVertex(source)
        #expect(msl.hasPrefix("#include <metal_stdlib>\nusing namespace metal;\n\nvertex float4 vertex_main() {\n"))
        #expect(msl.contains("float4 position = float4(0.5, -0.5, 0.0, 1.0);"))
        #expect(msl.contains("threeOutput = position;"))
        #expect(msl.contains("return threeOutput;"))
    }

    @Test("lexer errors")
    func lexerErrors() throws {
        let comment = try #require(transpilerError(from: "/* unterminated"))
        #expect(comment.kind == .lexer)
        #expect(comment.line == 1)
        #expect(comment.column == 1)
        #expect(comment.message == "Unterminated block comment")
        #expect(comment.description.contains("lexer"))
        #expect(comment.description.contains("line 1, column 1"))
        #expect(comment.description.contains("Unterminated block comment"))

        let character = try #require(transpilerError(from: "void main() {\n    @\n}"))
        #expect(character.kind == .lexer)
        #expect(character.line == 2)
        #expect(character.column == 5)
        #expect(character.message.contains("@"))

        let number = try #require(transpilerError(from: "void main() {\n    float x = 1e;\n}"))
        #expect(number.kind == .lexer)
        #expect(number.line == 2)
        #expect(number.column == 15)
        #expect(number.message == "Invalid numeric literal '1e'")
    }

    @Test("parser errors")
    func parserErrors() throws {
        let semicolon = try #require(
            transpilerError(from: "void main() {\n    gl_FragColor = vec4(1.0, 0.0, 0.0, 1.0)\n}")
        )
        #expect(semicolon.kind == .parser)
        #expect(semicolon.line == 3)
        #expect(semicolon.column == 1)
        #expect(semicolon.message.contains("Expected ';' after assignment"))

        let brace = try #require(transpilerError(from: "void main() {\n    gl_FragColor = vec4(1.0);\n"))
        #expect(brace.kind == .parser)
        #expect(brace.line == 3)
        #expect(brace.column == 1)
        #expect(brace.message.contains("expected '}'"))

        let missingMain = try #require(transpilerError(from: "   "))
        #expect(missingMain.kind == .parser)
        #expect(missingMain.line == 1)
        #expect(missingMain.column == 4)
        #expect(missingMain.message.contains("Expected function definition"))
    }

    @Test("for, while, do-while, switch, and break/continue translate and compile")
    func loopsAndSwitch() throws {
        let source = """
            void main() {
                float sum = 0.0;
                for (int i = 0; i < 4; i++) {
                    if (i == 2) {
                        continue;
                    }
                    sum += float(i);
                }
                int j = 0;
                while (j < 3) {
                    sum += 0.5;
                    j++;
                }
                do {
                    sum *= 0.5;
                } while (false);
                switch (j) {
                case 0:
                    sum = 0.0;
                    break;
                case 3:
                    sum += 1.0;
                    break;
                default:
                    sum -= 1.0;
                    break;
                }
                gl_FragColor = vec4(sum, 0.0, 0.0, 1.0);
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.contains("for (int i = 0; float(i) < float(4); i++) {"))
        #expect(msl.contains("if (float(i) == float(2)) {"))
        #expect(msl.contains("continue;"))
        #expect(msl.contains("while (float(j) < float(3)) {"))
        #expect(msl.contains("j++;"))
        #expect(msl.contains("do {"))
        #expect(msl.contains("} while (false);"))
        #expect(msl.contains("switch (j) {"))
        #expect(msl.contains("case 0:"))
        #expect(msl.contains("default:"))
        #expect(msl.contains("break;"))

        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: msl, options: nil)
            #expect(library.makeFunction(name: "fragment_main") != nil)
        #endif

        let breakError = try #require(
            transpilerError(from: "void main() {\n    break;\n    gl_FragColor = vec4(1.0);\n}")
        )
        #expect(breakError.kind == .type)
        #expect(breakError.message.contains("break is only valid"))
        let continueError = try #require(
            transpilerError(from: "void main() {\n    continue;\n    gl_FragColor = vec4(1.0);\n}")
        )
        #expect(continueError.kind == .type)
        #expect(continueError.message.contains("continue is only valid"))
    }

    @Test("unsupported declarations report location")
    func unsupportedDeclarations() throws {
        let cases: [(source: String, messagePart: String)] = [
            ("void main() {\n    uniform vec4 color;\n    gl_FragColor = color;\n}", "Uniform"),
            ("void main() {\n    attribute vec3 position;\n    gl_FragColor = vec4(position, 1.0);\n}", "Attribute"),
            ("void main() {\n    varying vec2 vUv;\n    gl_FragColor = vec4(vUv, 0.0, 1.0);\n}", "Varying"),
        ]
        for item in cases {
            let error = try #require(transpilerError(from: item.source))
            #expect(error.kind == .unsupported)
            #expect(error.line == 2)
            #expect(error.column == 5)
            #expect(error.message.contains(item.messagePart))
        }
    }

    @Test("unknown preprocessor directives report location")
    func preprocessorDirective() throws {
        let directives = ["include <metal_stdlib>", "version 300 es", "extension GL_OES_standard_derivatives : enable"]
        for directive in directives {
            let source = "#\(directive)\nvoid main() {\n    gl_FragColor = vec4(1.0);\n}"
            let error = try #require(transpilerError(from: source))
            #expect(error.kind == .unsupported)
            #expect(error.line == 1)
            #expect(error.column == 1)
            #expect(error.message.contains("#\(directive.split(separator: " ").first ?? "")"))
            #expect(error.message.contains("not supported"))
        }
    }

    @Test("texture calls reject unknown sampler names")
    func textureCall() throws {
        let source = "void main() {\n    vec4 color = texture2D(sampler, uv);\n    gl_FragColor = color;\n}"
        let error = try #require(transpilerError(from: source))
        #expect(error.kind == .type)
        #expect(error.line == 2)
        #expect(error.column == 28)
        #expect(error.message == "Unknown sampler 'sampler' for 'texture2D'")
    }

    @Test("unsupported types report location")
    func unsupportedType() throws {
        let source = "void main() {\n    dmat4 transform;\n    gl_FragColor = vec4(1.0);\n}\n"
        let error = try #require(transpilerError(from: source))
        #expect(error.kind == .unsupported)
        #expect(error.line == 2)
        #expect(error.column == 5)
        #expect(error.message.contains("dmat4"))
        #expect(error.message.contains("not supported"))
    }

    @Test("local sampler declarations report location")
    func localSampler() throws {
        let sampler = try #require(
            transpilerError(from: "void main() {\n    sampler2D tex;\n    gl_FragColor = vec4(1.0);\n}")
        )
        #expect(sampler.kind == .unsupported)
        #expect(sampler.line == 2)
        #expect(sampler.column == 5)
        #expect(sampler.message.contains("sampler2D"))
    }

    @Test("gl_FragData other indices are unsupported")
    func unsupportedFragDataIndex() throws {
        let source = "void main() {\n    gl_FragData[1] = vec4(1.0);\n}"
        let error = try #require(transpilerError(from: source))
        #expect(error.kind == .unsupported)
        #expect(error.line == 2)
        #expect(error.column == 17)
        #expect(error.message == "Only gl_FragData[0] is supported")
    }

    @Test("type errors report location and conversion hints")
    func typeErrors() throws {
        let intInit = try #require(
            transpilerError(from: "void main() {\n    int x = 1.5;\n    gl_FragColor = vec4(1.0);\n}")
        )
        #expect(intInit.kind == .type)
        #expect(intInit.line == 2)
        #expect(intInit.column == 13)
        #expect(intInit.message.contains("expected 'int'"))
        #expect(intInit.message.contains("int(...)"))

        let unknown = try #require(transpilerError(from: "void main() {\n    gl_FragColor = missing;\n}"))
        #expect(unknown.kind == .type)
        #expect(unknown.line == 2)
        #expect(unknown.column == 20)
        #expect(unknown.message.contains("Unknown identifier 'missing'"))

        let outputType = try #require(transpilerError(from: "void main() {\n    gl_FragColor = vec3(1.0);\n}"))
        #expect(outputType.kind == .type)
        #expect(outputType.line == 2)
        #expect(outputType.column == 20)
        #expect(outputType.message.contains("gl_FragColor requires a vec4"))

        let assignment = try #require(
            transpilerError(from: "void main() {\n    int x = 1;\n    x = 2.0;\n    gl_FragColor = vec4(1.0);\n}")
        )
        #expect(assignment.kind == .type)
        #expect(assignment.line == 3)
        #expect(assignment.column == 9)
        #expect(assignment.message.contains("Cannot assign to 'x'"))
        #expect(assignment.message.contains("int(...)"))
    }

    @Test("output targets are stage specific")
    func stageSpecificOutputs() throws {
        let fragment = try #require(transpilerError(from: "void main() {\n    gl_Position = vec4(1.0);\n}"))
        #expect(fragment.kind == .type)
        #expect(fragment.line == 2)
        #expect(fragment.column == 5)
        #expect(fragment.message.contains("gl_Position is only valid in vertex shaders"))

        let vertex = try #require(
            transpilerError(from: "void main() {\n    gl_FragColor = vec4(1.0);\n}", vertex: true)
        )
        #expect(vertex.kind == .type)
        #expect(vertex.line == 2)
        #expect(vertex.column == 5)
        #expect(vertex.message.contains("gl_FragColor is only valid in fragment shaders"))
    }

    @Test("shader must assign its output")
    func missingOutput() throws {
        let error = try #require(transpilerError(from: "void main() {\n    float x = 1.0;\n}"))
        #expect(error.kind == .type)
        #expect(error.line == 1)
        #expect(error.column == 1)
        #expect(error.message.contains("must assign gl_FragColor"))
    }

    @Test("translated fragment and vertex shaders compile with Metal")
    func metalCompilation() throws {
        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())

            let fragmentMSL = try ShaderTranspiler().translateFragment(
                """
                void main() {
                    gl_FragColor = vec4(1.0, 0.0, 0.0, 1.0);
                }
                """
            )
            let fragmentLibrary = try device.makeLibrary(source: fragmentMSL, options: nil)
            #expect(fragmentLibrary.makeFunction(name: "fragment_main") != nil)

            let vertexMSL = try ShaderTranspiler().translateVertex(
                """
                void main() {
                    gl_Position = vec4(0.0, 0.0, 0.0, 1.0);
                }
                """
            )
            let vertexLibrary = try device.makeLibrary(source: vertexMSL, options: nil)
            #expect(vertexLibrary.makeFunction(name: "vertex_main") != nil)

            let compositeMSL = try ShaderTranspiler().translateFragment(
                """
                void main() {
                    vec4 base = vec4(1.0, 0.0, 0.0, 1.0);
                    float scale = float(2);
                    vec3 rgb = base.rgb;
                    float first = base[0];
                    gl_FragColor = base * scale + vec4(first, rgb.y, 0.0, 1.0);
                }
                """
            )
            let compositeLibrary = try device.makeLibrary(source: compositeMSL, options: nil)
            #expect(compositeLibrary.makeFunction(name: "fragment_main") != nil)
        #endif
    }

    @Test("object-like defines substitute identifiers")
    func objectLikeDefines() throws {
        let source = """
            #define ONE 1.0
            #define HALF 0.5
            #define RED vec4(ONE, 0.0, 0.0, 1.0)
            void main() {
                // RED should stay untouched in comments
                /*
                #include <commented_out>
                */
                gl_FragColor = RED;
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.contains("threeOutput = float4(1.0, 0.0, 0.0, 1.0);"))
        #expect(!msl.contains("RED"))
        #expect(!msl.contains("ONE"))
    }

    @Test("predefined defines and undef")
    func predefinedDefinesAndUndef() throws {
        let source = """
            #undef TINT
            #define TINT 0.75
            void main() {
                gl_FragColor = vec4(TINT, TINT, TINT, 1.0);
            }
            """
        let msl = try ShaderTranspiler(defines: ["TINT": "0.25"]).translateFragment(source)
        #expect(msl.contains("threeOutput = float4(0.75, 0.75, 0.75, 1.0);"))

        let predefinedMSL = try ShaderTranspiler(defines: ["TINT": "0.25"]).translateFragment(
            """
            void main() {
                gl_FragColor = vec4(TINT, TINT, TINT, 1.0);
            }
            """
        )
        #expect(predefinedMSL.contains("threeOutput = float4(0.25, 0.25, 0.25, 1.0);"))
    }

    @Test("function-like macros expand arguments")
    func functionLikeMacro() throws {
        let source = """
            #define SQUARE(x) ((x) * (x))
            #define DOUBLE(a) ((a) * 2.0)
            #define QUAD(a) DOUBLE(DOUBLE(a))
            void main() {
                float value = SQUARE(0.5);
                gl_FragColor = vec4(QUAD(value), 0.0, 0.0, 1.0);
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.contains("float value = 0.5 * 0.5;"))
        #expect(msl.contains("threeOutput = float4(value * 2.0 * 2.0, 0.0, 0.0, 1.0);"))

        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: msl, options: nil)
            #expect(library.makeFunction(name: "fragment_main") != nil)
        #endif

        let wrongCount = try #require(
            transpilerError(
                from: """
                    #define SQUARE(x) ((x) * (x))
                    void main() {
                        gl_FragColor = vec4(SQUARE(1.0, 2.0));
                    }
                    """
            )
        )
        #expect(wrongCount.kind == .parser)
        #expect(wrongCount.line == 3)
        #expect(wrongCount.message.contains("expects 1 arguments"))
    }

    @Test("if, elif, and nested conditional expressions select source")
    func ifElifConditionals() throws {
        let source = """
            #define MODE 2
            #define COUNT 3
            void main() {
            #if MODE == 1
                float shade = 0.25;
            #elif MODE == 2 && (COUNT > 2 || defined(EXTRA))
                #if defined(MISSING)
                    float shade = 0.1;
                #elif COUNT * 2 == 6
                    float shade = 0.5;
                #else
                    float shade = 0.6;
                #endif
            #else
                float shade = 0.75;
            #endif
            #ifdef MODE
                gl_FragColor = vec4(shade, 0.0, 0.0, 1.0);
            #endif
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.contains("float shade = 0.5;"))
        #expect(msl.contains("threeOutput = float4(shade, 0.0, 0.0, 1.0);"))
        #expect(!msl.contains("float shade = 0.25;"))
        #expect(!msl.contains("float shade = 0.1;"))
        #expect(!msl.contains("float shade = 0.75;"))

        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: msl, options: nil)
            #expect(library.makeFunction(name: "fragment_main") != nil)
        #endif

        let elseBranch = try ShaderTranspiler(defines: ["MODE": "4"]).translateFragment(
            """
            #if MODE == 1
            void main() { gl_FragColor = vec4(1.0, 0.0, 0.0, 1.0); }
            #else
            void main() { gl_FragColor = vec4(0.0, 1.0, 0.0, 1.0); }
            #endif
            """
        )
        #expect(elseBranch.contains("threeOutput = float4(0.0, 1.0, 0.0, 1.0);"))

        let malformed = try #require(
            transpilerError(
                from: """
                    #if 1
                    #else
                    #elif 1
                    void main() { gl_FragColor = vec4(1.0); }
                    #endif
                    """
            )
        )
        #expect(malformed.kind == .parser)
        #expect(malformed.line == 3)
        #expect(malformed.message.contains("#elif"))
    }

    @Test("nested ifdef, ifndef, and else select source")
    func nestedConditionals() throws {
        let source = """
            #define OUTER
            void main() {
            #ifdef OUTER
            #ifndef INNER
                float shade = 0.25;
            #else
                float shade = 0.5;
            #endif
            #else
                float shade = 0.75;
            #endif
            #ifdef OUTER
                gl_FragColor = vec4(shade, 0.0, 0.0, 1.0);
            #else
            #ifndef INNER
                gl_FragColor = vec4(0.0, shade, 0.0, 1.0);
            #else
                gl_FragColor = vec4(0.0, 0.0, shade, 1.0);
            #endif
            #endif
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.contains("float shade = 0.25;"))
        #expect(msl.contains("threeOutput = float4(shade, 0.0, 0.0, 1.0);"))
        #expect(!msl.contains("float shade = 0.5;"))
        #expect(!msl.contains("float shade = 0.75;"))
        #expect(!msl.contains("0.0, shade"))

        let elseMSL = try ShaderTranspiler().translateFragment(
            """
            #ifdef MISSING
                #include <inactive>
            #else
            void main() {
            #ifndef ALSO_MISSING
                gl_FragColor = vec4(0.0, 1.0, 0.0, 1.0);
            #else
                gl_FragColor = vec4(0.0, 0.0, 1.0, 1.0);
            #endif
            }
            #endif
            """
        )
        #expect(elseMSL.contains("threeOutput = float4(0.0, 1.0, 0.0, 1.0);"))
    }

    @Test("unknown indented directive reports its own location")
    func indentedDirectiveLocation() throws {
        let source = "void main() {\n    float x = 1.0;\n  #version 300 es\n}\n"
        let error = try #require(transpilerError(from: source))
        #expect(error.kind == .unsupported)
        #expect(error.line == 3)
        #expect(error.column == 3)
        #expect(error.message.contains("#version"))
    }

    @Test("preprocessor leaves macro names in comments and strings")
    func preprocessorSkipsCommentsAndStrings() throws {
        let source = """
            #define NAME 1.0
            // NAME
            /* NAME */
            void main() {
                gl_FragColor = vec4(NAME, 0.0, 0.0, 1.0);
            }
            """
        var preprocessor = Preprocessor(defines: [:])
        let processed = try preprocessor.process(source)
        #expect(processed.source.contains("// NAME"))
        #expect(processed.source.contains("/* NAME */"))
        #expect(processed.source.contains("vec4(1.0, 0.0, 0.0, 1.0)"))

        var stringPreprocessor = Preprocessor(defines: ["NAME": "1.0"])
        let withString = try stringPreprocessor.process("void main() { gl_FragColor = vec4(\"NAME\", 0.0, 0.0, 1.0); }")
        #expect(withString.source.contains("\"NAME\""))
    }

    @Test("if, else if, else with comparisons and logical operations")
    func conditionalBranches() throws {
        let source = """
            void main() {
                float value = 0.5;
                int count = 2;
                vec4 color = vec4(0.0, 0.0, 0.0, 1.0);
                if (value > 0.25 && count >= 2) {
                    vec4 base = vec4(1.0, 0.5, 0.25, 1.0);
                    vec3 rgb = base.rgb;
                    float first = base.x;
                    color = vec4(first, rgb.y, base[2], 1.0);
                } else if (value == 0.0 || !(count < 1)) {
                    color = vec4(0.0, 1.0, 0.0, 1.0);
                } else {
                    color = vec4(0.0, 0.0, 1.0, 1.0);
                }
                gl_FragColor = color;
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.contains("if (value > 0.25 && float(count) >= float(2)) {"))
        #expect(msl.contains("} else if (value == 0.0 || !(float(count) < float(1))) {"))
        #expect(msl.contains("} else {"))
        #expect(msl.contains("float4 base = float4(1.0, 0.5, 0.25, 1.0);"))
        #expect(msl.contains("float3 rgb = base.rgb;"))
        #expect(msl.contains("float first = base.x;"))
        #expect(msl.contains("color = float4(first, rgb.y, base[2], 1.0);"))
        #expect(msl.contains("threeOutput = color;"))
    }

    @Test("nested branches assign outer variables and keep block scope")
    func nestedBranches() throws {
        let source = """
            void main() {
                float x = 1.0;
                float y = 2.0;
                vec4 color = vec4(0.0, 0.0, 0.0, 1.0);
                if (x < y) {
                    if (x > 0.0) {
                        color = vec4(1.0, 0.0, 0.0, 1.0);
                    } else {
                        color = vec4(0.0, 1.0, 0.0, 1.0);
                    }
                } else {
                    if (y == 2.0) {
                        color = vec4(0.0, 0.0, 1.0, 1.0);
                    }
                }
                {
                    float local = color.x;
                    color = vec4(local, color.y, color.z, 1.0);
                }
                gl_FragColor = color;
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.contains("    if (x < y) {"))
        #expect(msl.contains("        if (x > 0.0) {"))
        #expect(msl.contains("        } else {"))
        #expect(msl.contains("        if (y == 2.0) {"))
        #expect(msl.contains("        float local = color.x;"))
        #expect(msl.contains("threeOutput = color;"))

        let outOfScope = try #require(
            transpilerError(
                from: """
                    void main() {
                        if (true) {
                            float local = 1.0;
                        }
                        gl_FragColor = vec4(local, 0.0, 0.0, 1.0);
                    }
                    """
            )
        )
        #expect(outOfScope.kind == .type)
        #expect(outOfScope.line == 5)
        #expect(outOfScope.column == 25)
        #expect(outOfScope.message.contains("Unknown identifier 'local'"))
    }

    @Test("if condition must be a bool")
    func conditionTypeError() throws {
        let source = """
            void main() {
                if (1.0) {
                    gl_FragColor = vec4(1.0);
                }
            }
            """
        let error = try #require(transpilerError(from: source))
        #expect(error.kind == .type)
        #expect(error.line == 2)
        #expect(error.column == 9)
        #expect(error.message.contains("Condition of 'if' must be a bool"))
        #expect(error.message.contains("float"))
    }

    @Test("discard emits discard_fragment in fragment shaders")
    func discardStatement() throws {
        let source = """
            void main() {
                float alpha = 0.5;
                if (alpha < 0.0) {
                    discard;
                } else if (alpha == 0.0) {
                    discard;
                } else {
                    gl_FragColor = vec4(1.0, 0.0, 0.0, 1.0);
                }
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.components(separatedBy: "discard_fragment();").count == 3)
        #expect(msl.contains("    if (alpha < 0.0) {"))
        #expect(msl.contains("    } else if (alpha == 0.0) {"))
        #expect(msl.contains("    } else {"))

        let vertexError = try #require(
            transpilerError(
                from: "void main() {\n    discard;\n    gl_Position = vec4(0.0, 0.0, 0.0, 1.0);\n}",
                vertex: true,
            )
        )
        #expect(vertexError.kind == .type)
        #expect(vertexError.line == 2)
        #expect(vertexError.column == 5)
        #expect(vertexError.message.contains("discard is only valid in fragment shaders"))
    }

    @Test("malformed conditional directives report location")
    func malformedConditionalDirectives() throws {
        let unterminated = try #require(
            transpilerError(from: "#ifdef FEATURE\nvoid main() {\n    gl_FragColor = vec4(1.0);\n}")
        )
        #expect(unterminated.kind == .parser)
        #expect(unterminated.line == 1)
        #expect(unterminated.column == 1)
        #expect(unterminated.message.contains("Unterminated conditional"))

        let unexpectedElse = try #require(
            transpilerError(from: "void main() {\n#else\n    gl_FragColor = vec4(1.0);\n}")
        )
        #expect(unexpectedElse.kind == .parser)
        #expect(unexpectedElse.line == 2)
        #expect(unexpectedElse.column == 1)
        #expect(unexpectedElse.message.contains("#else"))
    }

    @Test("translated conditional and discard shader compiles with Metal")
    func metalConditionalCompilation() throws {
        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let msl = try ShaderTranspiler().translateFragment(
                """
                #define THRESHOLD 0.5
                void main() {
                    float value = 0.25;
                    vec4 color = vec4(0.0, 0.0, 0.0, 1.0);
                    if (value > THRESHOLD) {
                        color = vec4(1.0, 0.0, 0.0, 1.0);
                    } else if (value < THRESHOLD) {
                        vec4 base = vec4(0.0, 1.0, 0.0, 1.0);
                        color = vec4(base.rgb, 1.0);
                    } else {
                        discard;
                    }
                    gl_FragColor = color;
                }
                """
            )
            let library = try device.makeLibrary(source: msl, options: nil)
            #expect(library.makeFunction(name: "fragment_main") != nil)
        #endif
    }

    @Test("fragment uniform metadata, codegen, and string delegation")
    func fragmentUniform() throws {
        let source = """
            uniform vec4 color;
            void main() {
                gl_FragColor = color;
            }
            """
        let transpiler = ShaderTranspiler()
        let result = try transpiler.transpileFragment(source)
        #expect(result.uniforms == [ShaderUniform(name: "color", type: .vec4)])
        #expect(result.attributes.isEmpty)
        #expect(result.varyings.isEmpty)
        #expect(result.functionName == "fragment_main")
        #expect(result.msl.contains("struct ThreeUniforms {\n    float4 color;\n};"))
        #expect(
            result.msl.contains(
                "fragment float4 fragment_main(constant ThreeUniforms& threeUniforms [[buffer(0)]]) {"
            )
        )
        #expect(result.msl.contains("threeOutput = threeUniforms.color;"))
        #expect(!result.msl.contains("ThreeAttributes"))
        #expect(!result.msl.contains("ThreeVaryings"))
        let translated = try transpiler.translateFragment(source)
        #expect(translated == result.msl)
    }

    @Test("vertex uniform and position attribute metadata and codegen")
    func vertexUniformAndAttribute() throws {
        let source = """
            uniform float scale;
            attribute vec3 position;
            void main() {
                gl_Position = vec4(position * scale, 1.0);
            }
            """
        let result = try ShaderTranspiler().transpileVertex(source)
        #expect(result.uniforms == [ShaderUniform(name: "scale", type: .float)])
        #expect(result.attributes == [ShaderAttribute(name: "position", type: .vec3)])
        #expect(result.varyings.isEmpty)
        #expect(result.functionName == "vertex_main")
        #expect(result.msl.contains("struct ThreeUniforms {\n    float scale;\n};"))
        #expect(
            result.msl.contains(
                "struct ThreeAttributes {\n    float3 position [[attribute(0)]];\n};"
            )
        )
        #expect(
            result.msl.contains(
                "vertex float4 vertex_main(ThreeAttributes in [[stage_in]], constant ThreeUniforms& threeUniforms [[buffer(0)]]) {"
            )
        )
        #expect(
            result.msl.contains(
                "threeOutput = float4(in.position * float3(threeUniforms.scale), 1.0);"
            )
        )
        #expect(!result.msl.contains("ThreeVaryings"))
        #expect(!result.msl.contains("ThreeVertexOutput"))
    }

    @Test("vertex attribute metadata preserves declaration order")
    func vertexAttributes() throws {
        let source = """
            attribute vec3 position;
            attribute vec2 uv;
            void main() {
                gl_Position = vec4(position.xy, 0.0, 1.0);
            }
            """
        let result = try ShaderTranspiler().transpileVertex(source)
        #expect(
            result.attributes == [
                ShaderAttribute(name: "position", type: .vec3),
                ShaderAttribute(name: "uv", type: .vec2),
            ]
        )
        #expect(result.uniforms.isEmpty)
        #expect(result.varyings.isEmpty)
        #expect(
            result.msl.contains(
                """
                struct ThreeAttributes {
                    float3 position [[attribute(0)]];
                    float2 uv [[attribute(1)]];
                };
                """
            )
        )
        #expect(result.msl.contains("vertex float4 vertex_main(ThreeAttributes in [[stage_in]]) {"))
        #expect(result.msl.contains("in.position.xy"))
        #expect(!result.msl.contains("ThreeUniforms"))
    }

    @Test("varying metadata and codegen for vertex and fragment stages")
    func varyingsBothStages() throws {
        let vertexSource = """
            attribute vec2 uv;
            varying vec2 vUv;
            void main() {
                vUv = uv;
                gl_Position = vec4(uv, 0.0, 1.0);
            }
            """
        let vertex = try ShaderTranspiler().transpileVertex(vertexSource)
        #expect(vertex.attributes == [ShaderAttribute(name: "uv", type: .vec2)])
        #expect(vertex.varyings == [ShaderVarying(name: "vUv", type: .vec2)])
        #expect(
            vertex.msl.contains(
                "struct ThreeVaryings {\n    float2 vUv;\n};"
            )
        )
        #expect(
            vertex.msl.contains(
                """
                struct ThreeVertexOutput {
                    float4 position [[position]];
                    float2 vUv;
                };
                """
            )
        )
        #expect(
            vertex.msl.contains(
                "vertex ThreeVertexOutput vertex_main(ThreeAttributes in [[stage_in]]) {"
            )
        )
        #expect(vertex.msl.contains("ThreeVertexOutput threeOutput = {};"))
        #expect(vertex.msl.contains("threeOutput.vUv = in.uv;"))
        #expect(vertex.msl.contains("threeOutput.position = float4(in.uv, 0.0, 1.0);"))
        #expect(vertex.msl.contains("return threeOutput;"))

        let fragmentSource = """
            uniform vec4 tint;
            varying vec2 vUv;
            void main() {
                gl_FragColor = vec4(vUv, 0.0, 1.0) * tint;
            }
            """
        let fragment = try ShaderTranspiler().transpileFragment(fragmentSource)
        #expect(fragment.uniforms == [ShaderUniform(name: "tint", type: .vec4)])
        #expect(fragment.varyings == [ShaderVarying(name: "vUv", type: .vec2)])
        #expect(fragment.msl.contains("struct ThreeUniforms {\n    float4 tint;\n};"))
        #expect(fragment.msl.contains("struct ThreeVaryings {\n    float2 vUv;\n};"))
        #expect(
            fragment.msl.contains(
                "fragment float4 fragment_main(ThreeVaryings in [[stage_in]], constant ThreeUniforms& threeUniforms [[buffer(0)]]) {"
            )
        )
        #expect(
            fragment.msl.contains(
                "threeOutput = float4(in.vUv, 0.0, 1.0) * threeUniforms.tint;"
            )
        )
        #expect(!fragment.msl.contains("ThreeVertexOutput"))
    }

    @Test("combined uniform, attribute, and varying shader")
    func combinedInterface() throws {
        let source = """
            uniform vec4 tint;
            uniform float scale;
            attribute vec3 position;
            attribute vec2 uv;
            varying vec2 vUv;
            varying vec4 vColor;
            void main() {
                vUv = uv;
                vColor = tint;
                gl_Position = vec4(position * scale, 1.0);
            }
            """
        let result = try ShaderTranspiler().transpileVertex(source)
        #expect(
            result.uniforms == [
                ShaderUniform(name: "tint", type: .vec4),
                ShaderUniform(name: "scale", type: .float),
            ]
        )
        #expect(
            result.attributes == [
                ShaderAttribute(name: "position", type: .vec3),
                ShaderAttribute(name: "uv", type: .vec2),
            ]
        )
        #expect(
            result.varyings == [
                ShaderVarying(name: "vUv", type: .vec2),
                ShaderVarying(name: "vColor", type: .vec4),
            ]
        )
        #expect(result.msl.contains("struct ThreeUniforms {\n    float4 tint;\n    float scale;\n};"))
        #expect(
            result.msl.contains(
                """
                struct ThreeAttributes {
                    float3 position [[attribute(0)]];
                    float2 uv [[attribute(1)]];
                };
                """
            )
        )
        #expect(
            result.msl.contains(
                """
                struct ThreeVaryings {
                    float2 vUv;
                    float4 vColor;
                };
                """
            )
        )
        #expect(
            result.msl.contains(
                """
                struct ThreeVertexOutput {
                    float4 position [[position]];
                    float2 vUv;
                    float4 vColor;
                };
                """
            )
        )
        #expect(
            result.msl.contains(
                "vertex ThreeVertexOutput vertex_main(ThreeAttributes in [[stage_in]], constant ThreeUniforms& threeUniforms [[buffer(0)]]) {"
            )
        )
        #expect(result.msl.contains("threeOutput.vUv = in.uv;"))
        #expect(result.msl.contains("threeOutput.vColor = threeUniforms.tint;"))
        #expect(
            result.msl.contains(
                "threeOutput.position = float4(in.position * float3(threeUniforms.scale), 1.0);"
            )
        )
    }

    @Test("duplicate and redeclared interface names report locations")
    func duplicateDeclarations() throws {
        let duplicateUniform = try #require(
            transpilerError(
                from: """
                    uniform vec4 color;
                    uniform vec4 color;
                    void main() {
                        gl_FragColor = color;
                    }
                    """
            )
        )
        #expect(duplicateUniform.kind == .type)
        #expect(duplicateUniform.line == 2)
        #expect(duplicateUniform.column == 14)
        #expect(duplicateUniform.message == "Identifier 'color' is already declared")

        let crossKind = try #require(
            transpilerError(
                from: """
                    uniform vec3 value;
                    varying vec3 value;
                    void main() {
                        gl_Position = vec4(value, 1.0);
                    }
                    """,
                vertex: true,
            )
        )
        #expect(crossKind.kind == .type)
        #expect(crossKind.line == 2)
        #expect(crossKind.column == 14)
        #expect(crossKind.message == "Identifier 'value' is already declared")

        let localRedeclaration = try #require(
            transpilerError(
                from: """
                    uniform float amount;
                    void main() {
                        float amount = 1.0;
                        gl_FragColor = vec4(amount, 0.0, 0.0, 1.0);
                    }
                    """
            )
        )
        #expect(localRedeclaration.kind == .type)
        #expect(localRedeclaration.line == 3)
        #expect(localRedeclaration.column == 11)
        #expect(localRedeclaration.message == "Variable 'amount' is already declared")
    }

    @Test("fragment attribute declarations are rejected")
    func fragmentAttributeRejected() throws {
        let error = try #require(
            transpilerError(
                from: """
                    attribute vec3 position;
                    void main() {
                        gl_FragColor = vec4(1.0, 0.0, 0.0, 1.0);
                    }
                    """
            )
        )
        #expect(error.kind == .type)
        #expect(error.line == 1)
        #expect(error.column == 1)
        #expect(error.message == "Attribute declarations are only valid in vertex shaders")
    }

    @Test("sampler2D uniform metadata without use compiles")
    func samplerMetadataOnly() throws {
        let source = """
            uniform sampler2D diffuseMap;
            void main() {
                gl_FragColor = vec4(0.5, 0.25, 0.0, 1.0);
            }
            """
        let result = try ShaderTranspiler().transpileFragment(source)
        #expect(result.uniforms == [ShaderUniform(name: "diffuseMap", type: .sampler2D)])
        #expect(result.attributes.isEmpty)
        #expect(result.varyings.isEmpty)
        #expect(result.functionName == "fragment_main")
        #expect(!result.msl.contains("ThreeUniforms"))
        #expect(result.msl.contains("fragment float4 fragment_main() {"))

        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: result.msl, options: nil)
            #expect(library.makeFunction(name: "fragment_main") != nil)
        #endif
    }

    @Test("sampler references outside texture calls are unsupported")
    func samplerUseUnsupported() throws {
        let reference = try #require(
            transpilerError(
                from: """
                    uniform sampler2D diffuseMap;
                    void main() {
                        gl_FragColor = vec4(diffuseMap, 0.0, 0.0, 1.0);
                    }
                    """
            )
        )
        #expect(reference.kind == .unsupported)
        #expect(reference.line == 3)
        #expect(reference.column == 25)
        #expect(reference.message == "Sampler 'diffuseMap' cannot be used in expressions")
    }

    @Test("multiple declarators in one global statement are unsupported")
    func multipleGlobalDeclarators() throws {
        let error = try #require(
            transpilerError(
                from: """
                    uniform float a, b;
                    void main() {
                        gl_FragColor = vec4(a, b, 0.0, 1.0);
                    }
                    """
            )
        )
        #expect(error.kind == .unsupported)
        #expect(error.line == 1)
        #expect(error.column == 16)
        #expect(error.message == "Multiple declarations in one statement are not supported")
    }

    @Test("interface declarations enforce read-only access")
    func interfaceAccessRules() throws {
        let uniformAssignment = try #require(
            transpilerError(
                from: """
                    uniform vec4 color;
                    void main() {
                        color = vec4(1.0);
                        gl_FragColor = color;
                    }
                    """
            )
        )
        #expect(uniformAssignment.kind == .type)
        #expect(uniformAssignment.line == 3)
        #expect(uniformAssignment.column == 5)
        #expect(uniformAssignment.message == "Uniform 'color' is read-only")

        let attributeAssignment = try #require(
            transpilerError(
                from: """
                    attribute vec3 position;
                    void main() {
                        position = vec3(1.0);
                        gl_Position = vec4(position, 1.0);
                    }
                    """,
                vertex: true,
            )
        )
        #expect(attributeAssignment.kind == .type)
        #expect(attributeAssignment.line == 3)
        #expect(attributeAssignment.column == 5)
        #expect(attributeAssignment.message == "Attribute 'position' is read-only")

        let varyingAssignment = try #require(
            transpilerError(
                from: """
                    varying vec2 vUv;
                    void main() {
                        vUv = vec2(1.0);
                        gl_FragColor = vec4(vUv, 0.0, 1.0);
                    }
                    """
            )
        )
        #expect(varyingAssignment.kind == .type)
        #expect(varyingAssignment.line == 3)
        #expect(varyingAssignment.column == 5)
        #expect(varyingAssignment.message == "Varying 'vUv' is only writable in vertex shaders")
    }

    @Test("global declaration errors keep preprocessed line mapping")
    func globalDeclarationLineMapping() throws {
        let error = try #require(
            transpilerError(
                from: """
                    #define USE_COLOR
                    #ifdef USE_COLOR
                    uniform vec4 color;
                    uniform vec4 color;
                    #endif
                    void main() {
                        gl_FragColor = color;
                    }
                    """
            )
        )
        #expect(error.kind == .type)
        #expect(error.line == 4)
        #expect(error.column == 14)
        #expect(error.message == "Identifier 'color' is already declared")

        let result = try ShaderTranspiler().transpileFragment(
            """
            #define TINT vec4(1.0, 0.0, 0.0, 1.0)
            uniform vec4 base;
            void main() {
                gl_FragColor = base * TINT;
            }
            """
        )
        #expect(result.uniforms == [ShaderUniform(name: "base", type: .vec4)])
        #expect(result.msl.contains("threeOutput = threeUniforms.base * float4(1.0, 0.0, 0.0, 1.0);"))
    }

    @Test("translated vertex interface compiles with Metal")
    func metalVertexInterfaceCompilation() throws {
        let source = """
            uniform float scale;
            attribute vec3 position;
            attribute vec2 uv;
            varying vec2 vUv;
            void main() {
                vUv = uv;
                gl_Position = vec4(position * scale, 1.0);
            }
            """
        let result = try ShaderTranspiler().transpileVertex(source)
        #expect(result.msl.contains("struct ThreeUniforms"))
        #expect(result.msl.contains("struct ThreeAttributes"))
        #expect(result.msl.contains("struct ThreeVaryings"))
        #expect(result.msl.contains("struct ThreeVertexOutput"))
        #expect(
            result.msl.contains(
                "vertex ThreeVertexOutput vertex_main(ThreeAttributes in [[stage_in]], constant ThreeUniforms& threeUniforms [[buffer(0)]]) {"
            )
        )

        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: result.msl, options: nil)
            #expect(library.makeFunction(name: "vertex_main") != nil)
        #endif
    }

    @Test("translated fragment interface compiles with Metal")
    func metalFragmentInterfaceCompilation() throws {
        let source = """
            uniform vec4 tint;
            varying vec2 vUv;
            void main() {
                gl_FragColor = vec4(vUv, 0.0, 1.0) * tint;
            }
            """
        let result = try ShaderTranspiler().transpileFragment(source)
        #expect(result.msl.contains("struct ThreeUniforms"))
        #expect(result.msl.contains("struct ThreeVaryings"))
        #expect(
            result.msl.contains(
                "fragment float4 fragment_main(ThreeVaryings in [[stage_in]], constant ThreeUniforms& threeUniforms [[buffer(0)]]) {"
            )
        )

        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: result.msl, options: nil)
            #expect(library.makeFunction(name: "fragment_main") != nil)
        #endif
    }

    @Test("sampler metadata and texture2D codegen")
    func samplerTexture2D() throws {
        let source = """
            uniform sampler2D diffuseMap;
            varying vec2 vUv;
            void main() {
                gl_FragColor = texture2D(diffuseMap, vUv);
            }
            """
        let result = try ShaderTranspiler().transpileFragment(source)
        #expect(result.samplers == [ShaderSampler(name: "diffuseMap")])
        #expect(result.uniforms == [ShaderUniform(name: "diffuseMap", type: .sampler2D)])
        #expect(result.varyings == [ShaderVarying(name: "vUv", type: .vec2)])
        #expect(!result.msl.contains("ThreeUniforms"))
        #expect(
            result.msl.contains(
                """
                struct ThreeVaryings {
                    float2 vUv;
                };
                """
            )
        )
        #expect(
            result.msl.contains(
                "fragment float4 fragment_main(ThreeVaryings in [[stage_in]], texture2d<float> diffuseMap [[texture(0)]], sampler diffuseMapSampler [[sampler(0)]]) {"
            )
        )
        #expect(result.msl.contains("threeOutput = diffuseMap.sample(diffuseMapSampler, in.vUv);"))
        #expect(try ShaderTranspiler().translateFragment(source) == result.msl)
    }

    @Test("texture alias and vec2 coordinates sample declared samplers")
    func textureAlias() throws {
        let source = """
            uniform sampler2D colorMap;
            void main() {
                vec2 uv = vec2(0.25, 0.5);
                vec4 sampled = texture(colorMap, uv);
                gl_FragColor = texture(colorMap, uv) + texture2D(colorMap, vec2(0.1, 0.2)) + sampled;
            }
            """
        let result = try ShaderTranspiler().transpileFragment(source)
        #expect(result.samplers == [ShaderSampler(name: "colorMap")])
        #expect(result.msl.contains("float2 uv = float2(0.25, 0.5);"))
        #expect(result.msl.contains("float4 sampled = colorMap.sample(colorMapSampler, uv);"))
        #expect(
            result.msl.contains(
                "threeOutput = colorMap.sample(colorMapSampler, uv) + colorMap.sample(colorMapSampler, float2(0.1, 0.2)) + sampled;"
            )
        )
        #expect(
            result.msl.contains(
                "fragment float4 fragment_main(texture2d<float> colorMap [[texture(0)]], sampler colorMapSampler [[sampler(0)]]) {"
            )
        )
    }

    @Test("multiple samplers use declaration-order texture and sampler indices")
    func multipleSamplers() throws {
        let source = """
            uniform sampler2D firstMap;
            uniform vec4 tint;
            uniform sampler2D secondMap;
            varying vec2 vUv;
            void main() {
                vec4 a = texture2D(firstMap, vUv);
                vec4 b = texture(secondMap, vUv);
                gl_FragColor = (a + b) * tint;
            }
            """
        let result = try ShaderTranspiler().transpileFragment(source)
        #expect(result.samplers == [ShaderSampler(name: "firstMap"), ShaderSampler(name: "secondMap")])
        #expect(
            result.uniforms == [
                ShaderUniform(name: "firstMap", type: .sampler2D),
                ShaderUniform(name: "tint", type: .vec4),
                ShaderUniform(name: "secondMap", type: .sampler2D),
            ]
        )
        #expect(
            result.msl.contains(
                """
                struct ThreeUniforms {
                    float4 tint;
                };
                """
            )
        )
        #expect(
            result.msl.contains(
                "fragment float4 fragment_main(ThreeVaryings in [[stage_in]], constant ThreeUniforms& threeUniforms [[buffer(0)]], texture2d<float> firstMap [[texture(0)]], sampler firstMapSampler [[sampler(0)]], texture2d<float> secondMap [[texture(1)]], sampler secondMapSampler [[sampler(1)]]) {"
            )
        )
        #expect(result.msl.contains("float4 a = firstMap.sample(firstMapSampler, in.vUv);"))
        #expect(result.msl.contains("float4 b = secondMap.sample(secondMapSampler, in.vUv);"))
        #expect(result.msl.contains("threeOutput = (a + b) * threeUniforms.tint;"))
    }

    @Test("unused samplers keep metadata and reserve declaration-order indices")
    func unusedSampler() throws {
        let source = """
            uniform sampler2D unusedMap;
            uniform sampler2D usedMap;
            void main() {
                gl_FragColor = texture2D(usedMap, vec2(0.5, 0.5));
            }
            """
        let result = try ShaderTranspiler().transpileFragment(source)
        #expect(result.samplers == [ShaderSampler(name: "unusedMap"), ShaderSampler(name: "usedMap")])
        #expect(
            result.msl.contains(
                "fragment float4 fragment_main(texture2d<float> usedMap [[texture(1)]], sampler usedMapSampler [[sampler(1)]]) {"
            )
        )
        #expect(!result.msl.contains("unusedMap"))
        #expect(result.msl.contains("threeOutput = usedMap.sample(usedMapSampler, float2(0.5, 0.5));"))
    }

    @Test("texture call argument diagnostics report locations")
    func textureCallDiagnostics() throws {
        let threeArguments = try #require(
            transpilerError(
                from: """
                    uniform sampler2D map;
                    void main() {
                        gl_FragColor = texture2D(map, vec2(0.0), 0.0);
                    }
                    """
            )
        )
        #expect(threeArguments.kind == .unsupported)
        #expect(threeArguments.line == 3)
        #expect(threeArguments.column == 20)
        #expect(threeArguments.message == "Texture call 'texture2D' expects 2 arguments (sampler, vec2), found 3")

        let nonSampler = try #require(
            transpilerError(
                from: """
                    uniform vec4 color;
                    void main() {
                        gl_FragColor = texture2D(color, vec2(0.0));
                    }
                    """
            )
        )
        #expect(nonSampler.kind == .type)
        #expect(nonSampler.line == 3)
        #expect(nonSampler.column == 30)
        #expect(nonSampler.message.contains("must be a sampler2D uniform"))
        #expect(nonSampler.message.contains("vec4"))

        let wrongCoordinate = try #require(
            transpilerError(
                from: """
                    uniform sampler2D map;
                    void main() {
                        gl_FragColor = texture(map, 1.0);
                    }
                    """
            )
        )
        #expect(wrongCoordinate.kind == .type)
        #expect(wrongCoordinate.line == 3)
        #expect(wrongCoordinate.column == 33)
        #expect(wrongCoordinate.message == "Texture call 'texture' requires a vec2 coordinate, found 'float'")

        let nonIdentifier = try #require(
            transpilerError(
                from: """
                    void main() {
                        gl_FragColor = texture2D(1.0, vec2(0.0));
                    }
                    """
            )
        )
        #expect(nonIdentifier.kind == .type)
        #expect(nonIdentifier.line == 2)
        #expect(nonIdentifier.column == 30)
        #expect(nonIdentifier.message == "First argument to 'texture2D' must be a sampler2D uniform")
    }

    @Test("samplers are rejected as arguments and assignment targets")
    func samplerMisuse() throws {
        let uvArgument = try #require(
            transpilerError(
                from: """
                    uniform sampler2D map;
                    void main() {
                        vec4 color = texture2D(map, map);
                        gl_FragColor = color;
                    }
                    """
            )
        )
        #expect(uvArgument.kind == .unsupported)
        #expect(uvArgument.line == 3)
        #expect(uvArgument.column == 33)
        #expect(uvArgument.message == "Sampler 'map' cannot be used in expressions")

        let constructorArgument = try #require(
            transpilerError(
                from: """
                    uniform sampler2D map;
                    void main() {
                        gl_FragColor = vec4(map, 0.0, 0.0, 1.0);
                    }
                    """
            )
        )
        #expect(constructorArgument.kind == .unsupported)
        #expect(constructorArgument.line == 3)
        #expect(constructorArgument.column == 25)
        #expect(constructorArgument.message == "Sampler 'map' cannot be used in expressions")

        let assignment = try #require(
            transpilerError(
                from: """
                    uniform sampler2D map;
                    void main() {
                        map = texture2D(map, vec2(0.0));
                        gl_FragColor = map;
                    }
                    """
            )
        )
        #expect(assignment.kind == .type)
        #expect(assignment.line == 3)
        #expect(assignment.column == 5)
        #expect(assignment.message == "Uniform 'map' is read-only")
    }

    @Test("matrix uniforms and local mat4 expressions")
    func matrixUniformAndLocal() throws {
        let source = """
            uniform mat4 modelViewMatrix;
            attribute vec3 position;
            void main() {
                mat4 identity = mat4(1.0);
                vec4 transformed = identity * vec4(position, 1.0);
                gl_Position = modelViewMatrix * transformed;
            }
            """
        let result = try ShaderTranspiler().transpileVertex(source)
        #expect(result.uniforms == [ShaderUniform(name: "modelViewMatrix", type: .mat4)])
        #expect(result.attributes == [ShaderAttribute(name: "position", type: .vec3)])
        #expect(result.samplers.isEmpty)
        #expect(
            result.msl.contains(
                """
                struct ThreeUniforms {
                    float4x4 modelViewMatrix;
                };
                """
            )
        )
        #expect(
            result.msl.contains(
                "vertex float4 vertex_main(ThreeAttributes in [[stage_in]], constant ThreeUniforms& threeUniforms [[buffer(0)]]) {"
            )
        )
        #expect(result.msl.contains("float4x4 identity = float4x4(1.0);"))
        #expect(result.msl.contains("float4 transformed = identity * float4(in.position, 1.0);"))
        #expect(result.msl.contains("threeOutput = threeUniforms.modelViewMatrix * transformed;"))
    }

    @Test("matrix constructors and mat4 and mat3 products")
    func matrixConstructorsAndProducts() throws {
        let source = """
            uniform mat4 modelMatrix;
            uniform mat3 normalMatrix;
            void main() {
                mat4 scale = mat4(2.0);
                mat4 product = modelMatrix * scale;
                vec4 position = product * vec4(1.0, 2.0, 3.0, 1.0);
                mat4 full = mat4(1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0);
                mat3 rotation = mat3(1.0);
                mat3 rotationSquared = rotation * rotation;
                vec3 direction = normalMatrix * rotationSquared * vec3(position.x, position.y, position.z);
                gl_FragColor = vec4(direction, position.w);
            }
            """
        let result = try ShaderTranspiler().transpileFragment(source)
        #expect(
            result.uniforms == [
                ShaderUniform(name: "modelMatrix", type: .mat4),
                ShaderUniform(name: "normalMatrix", type: .mat3),
            ]
        )
        #expect(
            result.msl.contains(
                """
                struct ThreeUniforms {
                    float4x4 modelMatrix;
                    float3x3 normalMatrix;
                };
                """
            )
        )
        #expect(result.msl.contains("float4x4 scale = float4x4(2.0);"))
        #expect(result.msl.contains("float4x4 product = threeUniforms.modelMatrix * scale;"))
        #expect(result.msl.contains("float4 position = product * float4(1.0, 2.0, 3.0, 1.0);"))
        #expect(
            result.msl.contains(
                "float4x4 full = float4x4(1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0);"
            )
        )
        #expect(result.msl.contains("float3x3 rotation = float3x3(1.0);"))
        #expect(result.msl.contains("float3x3 rotationSquared = rotation * rotation;"))
        #expect(
            result.msl.contains(
                "float3 direction = threeUniforms.normalMatrix * rotationSquared * float3(position.x, position.y, position.z);"
            )
        )
        #expect(result.msl.contains("threeOutput = float4(direction, position.w);"))
    }

    @Test("matrix operand and constructor type errors report locations")
    func matrixTypeErrors() throws {
        let addition = try #require(
            transpilerError(
                from: """
                    void main() {
                        mat4 m = mat4(1.0);
                        vec3 v = vec3(1.0);
                        vec3 bad = m + v;
                        gl_FragColor = vec4(1.0);
                    }
                    """
            )
        )
        #expect(addition.kind == .type)
        #expect(addition.line == 4)
        #expect(addition.column == 18)
        #expect(addition.message == "Operator '+' cannot be applied to 'mat4' and 'vec3'")

        let multiply = try #require(
            transpilerError(
                from: """
                    void main() {
                        mat4 m = mat4(1.0);
                        vec3 v = vec3(1.0);
                        vec4 bad = m * v;
                        gl_FragColor = bad;
                    }
                    """
            )
        )
        #expect(multiply.kind == .type)
        #expect(multiply.line == 4)
        #expect(multiply.column == 18)
        #expect(multiply.message == "Operator '*' cannot multiply 'mat4' by 'vec3'")

        let matrixMultiply = try #require(
            transpilerError(
                from: """
                    void main() {
                        mat4 m = mat4(1.0);
                        mat3 n = mat3(1.0);
                        mat4 bad = m * n;
                        gl_FragColor = vec4(1.0);
                    }
                    """
            )
        )
        #expect(matrixMultiply.kind == .type)
        #expect(matrixMultiply.line == 4)
        #expect(matrixMultiply.column == 18)
        #expect(matrixMultiply.message == "Operator '*' cannot multiply 'mat4' by 'mat3'")

        let constructorCount = try #require(
            transpilerError(
                from: """
                    void main() {
                        mat4 m = mat4(1.0, 2.0);
                        gl_FragColor = vec4(1.0);
                    }
                    """
            )
        )
        #expect(constructorCount.kind == .type)
        #expect(constructorCount.line == 2)
        #expect(constructorCount.column == 14)
        #expect(constructorCount.message == "Constructor 'mat4' expects 16 scalar components, found 2")
    }

    @Test("translated texture sampling shader compiles with Metal")
    func metalTextureCompilation() throws {
        let source = """
            uniform sampler2D diffuseMap;
            uniform vec4 tint;
            varying vec2 vUv;
            void main() {
                gl_FragColor = texture2D(diffuseMap, vUv) * tint;
            }
            """
        let result = try ShaderTranspiler().transpileFragment(source)
        #expect(result.samplers == [ShaderSampler(name: "diffuseMap")])
        #expect(
            result.msl.contains(
                """
                struct ThreeUniforms {
                    float4 tint;
                };
                """
            )
        )
        #expect(
            result.msl.contains(
                "fragment float4 fragment_main(ThreeVaryings in [[stage_in]], constant ThreeUniforms& threeUniforms [[buffer(0)]], texture2d<float> diffuseMap [[texture(0)]], sampler diffuseMapSampler [[sampler(0)]]) {"
            )
        )
        #expect(
            result.msl.contains(
                "threeOutput = diffuseMap.sample(diffuseMapSampler, in.vUv) * threeUniforms.tint;"
            )
        )

        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: result.msl, options: nil)
            #expect(library.makeFunction(name: "fragment_main") != nil)
        #endif
    }

    @Test("translated matrix vertex shader compiles with Metal")
    func metalMatrixVertexCompilation() throws {
        let source = """
            uniform mat4 modelViewMatrix;
            attribute vec3 position;
            void main() {
                mat4 identity = mat4(1.0);
                gl_Position = modelViewMatrix * identity * vec4(position, 1.0);
            }
            """
        let result = try ShaderTranspiler().transpileVertex(source)
        #expect(result.uniforms == [ShaderUniform(name: "modelViewMatrix", type: .mat4)])
        #expect(result.attributes == [ShaderAttribute(name: "position", type: .vec3)])
        #expect(result.msl.contains("float4x4 identity = float4x4(1.0);"))
        #expect(
            result.msl.contains(
                "threeOutput = threeUniforms.modelViewMatrix * identity * float4(in.position, 1.0);"
            )
        )

        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: result.msl, options: nil)
            #expect(library.makeFunction(name: "vertex_main") != nil)
        #endif
    }

    @Test("user functions, prototypes, and parameter qualifiers translate and compile")
    func userFunctions() throws {
        let source = """
            float proto(float x);
            float proto(float x) {
                return x + 0.5;
            }
            float scale(float x, const in float k) {
                return x * k;
            }
            void adjust(inout float value, out float doubled) {
                value += 1.0;
                doubled = value * 2.0;
            }
            void main() {
                float a = scale(2.0, 3.0);
                float doubled;
                adjust(a, doubled);
                float p = proto(a);
                gl_FragColor = vec4(p, doubled, a, 1.0);
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.contains("float proto(float x, thread float4& threeOutput);"))
        #expect(msl.contains("float proto(float x, thread float4& threeOutput) {"))
        #expect(msl.contains("    return x + 0.5;"))
        #expect(msl.contains("float scale(float x, float k, thread float4& threeOutput) {"))
        #expect(msl.contains("    return x * k;"))
        #expect(msl.contains("void adjust(thread float& value, thread float& doubled, thread float4& threeOutput) {"))
        #expect(msl.contains("    value += 1.0;"))
        #expect(msl.contains("    doubled = value * 2.0;"))
        #expect(msl.contains("    float a = scale(2.0, 3.0, threeOutput);"))
        #expect(msl.contains("    adjust(a, doubled, threeOutput);"))
        #expect(msl.contains("    float p = proto(a, threeOutput);"))

        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: msl, options: nil)
            #expect(library.makeFunction(name: "fragment_main") != nil)
        #endif
    }

    @Test("recursive user functions report diagnostics")
    func recursionDiagnostics() throws {
        let direct = """
            float recurse(float x) {
                return recurse(x - 1.0);
            }
            void main() {
                float y = recurse(1.0);
                gl_FragColor = vec4(y, 0.0, 0.0, 1.0);
            }
            """
        let directError = try #require(transpilerError(from: direct))
        #expect(directError.kind == .unsupported)
        #expect(directError.message.contains("Recursive function call to 'recurse'"))

        let indirect = """
            float first(float x) { return second(x); }
            float second(float x) { return first(x); }
            void main() {
                float y = first(1.0);
                gl_FragColor = vec4(y, 0.0, 0.0, 1.0);
            }
            """
        let indirectError = try #require(transpilerError(from: indirect))
        #expect(indirectError.kind == .unsupported)
        #expect(indirectError.message.contains("Recursive function call"))

        let mainCall = """
            void helper() { main(); }
            void main() {
                helper();
                gl_FragColor = vec4(1.0);
            }
            """
        let mainError = try #require(transpilerError(from: mainCall))
        #expect(mainError.kind == .unsupported)
        #expect(mainError.message.contains("'main' cannot be called"))
    }

    @Test("arrays support declarations, initializers, indexing, and uniform arrays")
    func arrays() throws {
        let source = """
            uniform float weights[4];
            void main() {
                float values[4] = {1.0, 2.0, 3.0, 4.0};
                float extra[3];
                extra[0] = values[1];
                extra[1] = 5.0;
                extra[2] = weights[2];
                vec2[2] points = vec2[2](vec2(0.0), vec2(1.0));
                values[0] += extra[0];
                float copy[4] = values;
                gl_FragColor = vec4(values[0], extra[1], points[1].x, 1.0);
            }
            """
        let result = try ShaderTranspiler().transpileFragment(source)
        #expect(result.uniforms == [ShaderUniform(name: "weights", type: .float, arrayCount: 4)])
        #expect(result.msl.contains("struct ThreeUniforms {\n    array<float, 4> weights;\n};"))
        #expect(result.msl.contains("array<float, 4> values = array<float, 4>{1.0, 2.0, 3.0, 4.0};"))
        #expect(result.msl.contains("array<float, 3> extra;"))
        #expect(result.msl.contains("extra[0] = values[1];"))
        #expect(result.msl.contains("extra[2] = threeUniforms.weights[2];"))
        #expect(result.msl.contains("array<float2, 2> points = array<float2, 2>{float2(0.0), float2(1.0)};"))
        #expect(result.msl.contains("values[0] += extra[0];"))
        #expect(result.msl.contains("array<float, 4> copy = values;"))
        #expect(result.msl.contains("threeOutput = float4(values[0], extra[1], points[1].x, 1.0);"))

        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: result.msl, options: nil)
            #expect(library.makeFunction(name: "fragment_main") != nil)
        #endif

        let sizeError = try #require(
            transpilerError(from: "void main() {\n    float values[2] = {1.0};\n    gl_FragColor = vec4(values[0]);\n}")
        )
        #expect(sizeError.kind == .type)
        #expect(sizeError.message.contains("expected 2 array elements, found 1"))
    }

    @Test("structs support definitions, fields, constructors, and function values")
    func structs() throws {
        let source = """
            struct Pair {
                float x;
                float y;
            };
            struct Light {
                vec3 color;
                float intensity;
            };
            Pair makePair(float a, float b) {
                return Pair(a, b);
            }
            float sumPair(Pair p) {
                return p.x + p.y;
            }
            void main() {
                Pair p = Pair(1.0, 2.0);
                Pair q = makePair(3.0, 4.0);
                p.x = q.y + 0.5;
                Light light = Light(vec3(1.0, 0.5, 0.25), 2.0);
                float s = sumPair(p);
                gl_FragColor = vec4(s, light.intensity, p.x, 1.0) * vec4(light.color, 1.0);
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.contains("struct Pair {\n    float x;\n    float y;\n};"))
        #expect(msl.contains("struct Light {\n    float3 color;\n    float intensity;\n};"))
        #expect(msl.contains("Pair makePair(float a, float b, thread float4& threeOutput) {"))
        #expect(msl.contains("    return Pair{a, b};"))
        #expect(msl.contains("float sumPair(Pair p, thread float4& threeOutput) {"))
        #expect(msl.contains("    return p.x + p.y;"))
        #expect(msl.contains("Pair p = Pair{1.0, 2.0};"))
        #expect(msl.contains("Pair q = makePair(3.0, 4.0, threeOutput);"))
        #expect(msl.contains("    p.x = q.y + 0.5;"))
        #expect(msl.contains("Light light = Light{float3(1.0, 0.5, 0.25), 2.0};"))

        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: msl, options: nil)
            #expect(library.makeFunction(name: "fragment_main") != nil)
        #endif

        let fieldError = try #require(
            transpilerError(
                from: """
                    struct Pair { float x; };
                    void main() {
                        Pair p = Pair(1.0);
                        float y = p.missing;
                        gl_FragColor = vec4(y);
                    }
                    """
            )
        )
        #expect(fieldError.kind == .type)
        #expect(fieldError.message.contains("has no field 'missing'"))
    }

    @Test("global and local const declarations translate and reject writes")
    func constants() throws {
        let source = """
            const float SCALE = 2.0;
            const vec3 TINT = vec3(1.0, 0.5, 0.25);
            const vec2 offsets[2] = {vec2(0.0), vec2(1.0)};
            void main() {
                const float k = SCALE;
                float x = k * 2.0;
                gl_FragColor = vec4(TINT * x + vec3(offsets[0], offsets[1].x), 1.0);
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.contains("constant float SCALE = 2.0;"))
        #expect(msl.contains("constant float3 TINT = float3(1.0, 0.5, 0.25);"))
        #expect(msl.contains("constant array<float2, 2> offsets = array<float2, 2>{float2(0.0), float2(1.0)};"))
        #expect(msl.contains("const float k = SCALE;"))
        #expect(msl.contains("float x = k * 2.0;"))

        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: msl, options: nil)
            #expect(library.makeFunction(name: "fragment_main") != nil)
        #endif

        let writeError = try #require(
            transpilerError(
                from: """
                    void main() {
                        const float k = 1.0;
                        k = 2.0;
                        gl_FragColor = vec4(k);
                    }
                    """
            )
        )
        #expect(writeError.kind == .type)
        #expect(writeError.message.contains("Cannot assign to constant 'k'"))
    }

    @Test("full scalar, vector, and matrix types with swizzle and compound lvalues compile")
    func fullTypesAndMatrixOperations() throws {
        let source = """
            uniform mat2 basis2;
            uniform mat2x3 basis23;
            void main() {
                mat2 m = mat2(1.0, 2.0, 3.0, 4.0);
                mat2x3 tall = mat2x3(1.0, 2.0, 3.0, 4.0, 5.0, 6.0);
                mat2x3 scaled = basis23 * 2.0;
                tall = tall + scaled;
                vec3 v3 = tall * vec2(1.0, 2.0);
                vec2 v2 = vec3(1.0, 2.0, 3.0) * tall;
                mat2 product = basis2 * m;
                ivec2 iv = ivec2(1, 2);
                uvec2 uv = uvec2(3u, 4u);
                bvec2 bv = bvec2(1.0, 0.0);
                vec2 fromInt = vec2(iv);
                vec4 color = vec4(0.25, 0.5, 0.75, 1.0);
                color.rgb *= 0.5;
                color.xy += vec2(0.1, 0.2);
                color[0] = fromInt.x + float(uv.x) + (bv.x ? 1.0 : 0.0);
                color.y = color.x + product[0][1];
                gl_FragColor = vec4(v3.x, v2.y, color.y, color.a);
            }
            """
        let result = try ShaderTranspiler().transpileFragment(source)
        #expect(
            result.uniforms == [
                ShaderUniform(name: "basis2", type: .mat2),
                ShaderUniform(name: "basis23", type: .mat2x3),
            ]
        )
        #expect(result.msl.contains("struct ThreeUniforms {\n    float2x2 basis2;\n    float2x3 basis23;\n};"))
        #expect(result.msl.contains("float2x2 m = float2x2(1.0, 2.0, 3.0, 4.0);"))
        #expect(result.msl.contains("float2x3 tall = float2x3(1.0, 2.0, 3.0, 4.0, 5.0, 6.0);"))
        #expect(result.msl.contains("float2x3 scaled = threeUniforms.basis23 * 2.0;"))
        #expect(result.msl.contains("float3 v3 = tall * float2(1.0, 2.0);"))
        #expect(result.msl.contains("float2 v2 = float3(1.0, 2.0, 3.0) * tall;"))
        #expect(result.msl.contains("float2x2 product = threeUniforms.basis2 * m;"))
        #expect(result.msl.contains("int2 iv = int2(1, 2);"))
        #expect(result.msl.contains("uint2 uv = uint2(3u, 4u);"))
        #expect(result.msl.contains("float2 fromInt = float2(iv);"))
        #expect(result.msl.contains("color.rgb *= float3(0.5);"))
        #expect(result.msl.contains("color.xy += float2(0.1, 0.2);"))
        #expect(result.msl.contains("color[0] = fromInt.x + float(uv.x) + (bv.x ? 1.0 : 0.0);"))

        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: result.msl, options: nil)
            #expect(library.makeFunction(name: "fragment_main") != nil)
        #endif
    }

    @Test("ternary, comma, and switch expressions translate and compile")
    func ternaryCommaSwitch() throws {
        let source = """
            void main() {
                int value = 2;
                float chosen = value == 1 ? 0.25 : 0.75;
                int i = 0;
                int j = 4;
                for (; i < 2; i++, j--) {
                    chosen += i == 0 ? 0.5 : 1.0;
                }
                float combined = (chosen = 0.5, chosen + chosen);
                switch (value) {
                case 1:
                    chosen = 0.0;
                    break;
                case 2:
                    chosen *= 2.0;
                    break;
                default:
                    chosen -= 1.0;
                }
                gl_FragColor = vec4(chosen, combined, float(j), 1.0);
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.contains("float chosen = float(value) == float(1) ? 0.25 : 0.75;"))
        #expect(msl.contains("for (; float(i) < float(2); i++, j--) {"))
        #expect(msl.contains("chosen += float(i) == float(0) ? 0.5 : 1.0;"))
        #expect(msl.contains("float combined = (chosen = 0.5, chosen + chosen);"))
        #expect(msl.contains("switch (value) {"))

        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: msl, options: nil)
            #expect(library.makeFunction(name: "fragment_main") != nil)
        #endif
    }

    @Test("GLSL3 in and out declarations map to attributes, varyings, and fragment output")
    func glsl3Interface() throws {
        let vertexSource = """
            layout(location = 0) in vec3 position;
            out vec2 vUv;
            void main() {
                vUv = position.xy;
                gl_Position = vec4(position, 1.0);
            }
            """
        let vertex = try ShaderTranspiler().transpileVertex(vertexSource)
        #expect(vertex.attributes == [ShaderAttribute(name: "position", type: .vec3)])
        #expect(vertex.varyings == [ShaderVarying(name: "vUv", type: .vec2)])
        #expect(vertex.msl.contains("struct ThreeAttributes {\n    float3 position [[attribute(0)]];\n};"))
        #expect(
            vertex.msl.contains("struct ThreeVertexOutput {\n    float4 position [[position]];\n    float2 vUv;\n};")
        )
        #expect(vertex.msl.contains("vertex ThreeVertexOutput vertex_main(ThreeAttributes in [[stage_in]]) {"))
        #expect(vertex.msl.contains("threeOutput.vUv = in.position.xy;"))
        #expect(vertex.msl.contains("threeOutput.position = float4(in.position, 1.0);"))

        let fragmentSource = """
            in vec2 vUv;
            out vec4 fragColor;
            uniform sampler2D map;
            void main() {
                fragColor = texture2D(map, vUv);
            }
            """
        let fragment = try ShaderTranspiler().transpileFragment(fragmentSource)
        #expect(fragment.varyings == [ShaderVarying(name: "vUv", type: .vec2)])
        #expect(fragment.samplers == [ShaderSampler(name: "map")])
        #expect(fragment.msl.contains("struct ThreeVaryings {\n    float2 vUv;\n};"))
        #expect(
            fragment.msl.contains(
                "fragment float4 fragment_main(ThreeVaryings in [[stage_in]], texture2d<float> map [[texture(0)]], sampler mapSampler [[sampler(0)]]) {"
            )
        )
        #expect(fragment.msl.contains("threeOutput = map.sample(mapSampler, in.vUv);"))

        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let vertexLibrary = try device.makeLibrary(source: vertex.msl, options: nil)
            #expect(vertexLibrary.makeFunction(name: "vertex_main") != nil)
            let fragmentLibrary = try device.makeLibrary(source: fragment.msl, options: nil)
            #expect(fragmentLibrary.makeFunction(name: "fragment_main") != nil)
        #endif
    }

    @Test("built-in math functions map to Metal and compile")
    func builtinMathFunctions() throws {
        let source = """
            uniform vec3 direction;
            uniform float time;
            void main() {
                vec3 p = normalize(direction);
                float len = length(p);
                float d = distance(p, vec3(0.0));
                float dp = dot(p, vec3(1.0));
                vec3 cr = cross(p, vec3(0.0, 1.0, 0.0));
                vec3 rf = reflect(p, vec3(0.0, 1.0, 0.0));
                vec3 rr = refract(p, vec3(0.0, 1.0, 0.0), 0.5);
                vec3 ff = faceforward(p, vec3(1.0), vec3(0.0, 0.0, 1.0));
                float a = abs(-1.0) + sign(-2.0) + floor(1.5) + ceil(1.2) + fract(1.75) + round(1.4) + trunc(1.9);
                float b = mod(time, 2.0) + sqrt(4.0) + inversesqrt(4.0) + pow(2.0, 3.0);
                float c = exp(1.0) + exp2(2.0) + log(2.0) + log2(4.0);
                float t = sin(time) + cos(time) + tan(time) + asin(0.5) + acos(0.5) + atan(0.5) + atan(1.0, 2.0) + atan2(2.0, 1.0);
                float clamped = clamp(a + b + c + t, 0.0, 10.0);
                float s = saturate(clamped) + step(0.5, clamped) + smoothstep(0.0, 1.0, clamped);
                vec3 mixed = mix(p, vec3(0.0), 0.25) + min(p, vec3(1.0)) + max(p, vec3(0.0));
                vec3 selected = mix(p, vec3(1.0), greaterThan(p, vec3(0.5)));
                float integerPart;
                float fractional = modf(time, integerPart);
                float nanCheck = (isnan(clamped) || isinf(clamped)) ? 1.0 : 0.0;
                bool flags = any(lessThanEqual(p, vec3(1.0)))
                    && all(greaterThanEqual(p, vec3(-1.0)))
                    && !any(not(bvec3(false)));
                mat3 basis = mat3(1.0);
                mat3 transposed = transpose(basis);
                float det = determinant(basis);
                mat3 inverted = inverse(basis);
                vec3 rgb = mixed + selected + cr + rf + rr + ff;
                float alpha = clamped + s + nanCheck + len + d + dp + fractional + det
                    + transposed[0][0] + inverted[0][0] + (flags ? 1.0 : 0.0);
                gl_FragColor = vec4(rgb, alpha);
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.contains("float three_mod(float x, float y) {"))
        #expect(msl.contains("float3x3 three_inverse(float3x3 m) {"))
        #expect(msl.contains("float b = three_mod(threeUniforms.time, 2.0) + sqrt(4.0) + rsqrt(4.0) + pow(2.0, 3.0);"))
        #expect(msl.contains("atan(0.5) + atan2(1.0, 2.0) + atan2(2.0, 1.0)"))
        #expect(msl.contains("float s = saturate(clamped) + step(0.5, clamped) + smoothstep(0.0, 1.0, clamped);"))
        #expect(msl.contains("float3 selected = select(p, float3(1.0), p > float3(0.5));"))
        #expect(msl.contains("float fractional = modf(threeUniforms.time, integerPart);"))
        #expect(msl.contains("float3x3 inverted = three_inverse(basis);"))
        #expect(msl.contains("bool flags = any(p <= float3(1.0))"))

        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: msl, options: nil)
            #expect(library.makeFunction(name: "fragment_main") != nil)
        #endif
    }

    @Test("texture built-ins and derivatives translate and compile")
    func builtinTextureFunctions() throws {
        let source = """
            uniform sampler2D map;
            uniform samplerCube environment;
            varying vec2 vUv;
            void main() {
                vec4 base = texture2D(map, vUv);
                vec4 lodSample = textureLod(map, vUv, 2.0);
                vec4 gradSample = textureGrad(map, vUv, dFdx(vUv), dFdy(vUv));
                vec2 size = vec2(textureSize(map, 0));
                vec4 fetched = texelFetch(map, ivec2(0, 1), 0);
                vec4 env = textureCube(environment, vec3(1.0, 0.0, 0.0));
                vec4 envLod = textureCubeLod(environment, vec3(0.0, 1.0, 0.0), 1.0);
                float w = fwidth(vUv.x);
                gl_FragColor = base + lodSample + gradSample + fetched + env + envLod
                    + vec4(size.x, size.y, w, 1.0);
            }
            """
        let result = try ShaderTranspiler().transpileFragment(source)
        #expect(
            result.uniforms == [
                ShaderUniform(name: "map", type: .sampler2D),
                ShaderUniform(name: "environment", type: .samplerCube),
            ]
        )
        #expect(result.samplers == [ShaderSampler(name: "map"), ShaderSampler(name: "environment")])
        #expect(result.varyings == [ShaderVarying(name: "vUv", type: .vec2)])
        #expect(
            result.msl.contains(
                "fragment float4 fragment_main(ThreeVaryings in [[stage_in]], texture2d<float> map [[texture(0)]], sampler mapSampler [[sampler(0)]], texturecube<float> environment [[texture(1)]], sampler environmentSampler [[sampler(1)]]) {"
            )
        )
        #expect(result.msl.contains("map.sample(mapSampler, in.vUv)"))
        #expect(result.msl.contains("map.sample(mapSampler, in.vUv, level(2.0))"))
        #expect(result.msl.contains("map.sample(mapSampler, in.vUv, gradient2d(dfdx(in.vUv), dfdy(in.vUv)))"))
        #expect(result.msl.contains("float2(int2(map.get_width(), map.get_height()))"))
        #expect(result.msl.contains("map.read(uint2(int2(0, 1)), uint(0))"))
        #expect(result.msl.contains("environment.sample(environmentSampler, float3(1.0, 0.0, 0.0))"))
        #expect(result.msl.contains("environment.sample(environmentSampler, float3(0.0, 1.0, 0.0), level(1.0))"))
        #expect(result.msl.contains("fwidth(in.vUv.x)"))

        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: result.msl, options: nil)
            #expect(library.makeFunction(name: "fragment_main") != nil)
        #endif

        let vertexDerivative = try #require(
            transpilerError(
                from: "void main() {\n    float x = dFdx(1.0);\n    gl_Position = vec4(x);\n}",
                vertex: true,
            )
        )
        #expect(vertexDerivative.kind == .type)
        #expect(vertexDerivative.message.contains("only valid in fragment shaders"))
    }

    @Test("user function overloads and array parameters translate and compile")
    func userFunctionOverloadsAndArrays() throws {
        let source = """
            float sum(float a, float b) {
                return a + b;
            }
            float sum(vec2 v) {
                return v.x + v.y;
            }
            float total(float values[3]) {
                return values[0] + values[1] + values[2];
            }
            void main() {
                float a = sum(1.0, 2.0);
                float b = sum(vec2(3.0, 4.0));
                float values[3] = {1.0, 2.0, 3.0};
                float c = total(values);
                gl_FragColor = vec4(a, b, c, 1.0);
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.contains("float sum(float a, float b, thread float4& threeOutput);"))
        #expect(msl.contains("float sum(float2 v, thread float4& threeOutput);"))
        #expect(msl.contains("float total(array<float, 3> values, thread float4& threeOutput);"))
        #expect(msl.contains("float a = sum(1.0, 2.0, threeOutput);"))
        #expect(msl.contains("float b = sum(float2(3.0, 4.0), threeOutput);"))
        #expect(msl.contains("float c = total(values, threeOutput);"))

        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: msl, options: nil)
            #expect(library.makeFunction(name: "fragment_main") != nil)
        #endif
    }

    @Test("integer modulo, bitwise, shift, and increment operators translate and compile")
    func integerOperators() throws {
        let source = """
            void main() {
                int a = 7;
                int b = a % 3;
                int c = (a << 1) | (3 & 1) ^ (a >> 1);
                int d = ~a;
                a %= 4;
                a <<= 2;
                a >>= 1;
                a |= 1;
                a &= 7;
                a ^= 2;
                int e = a++;
                int f = --b;
                b = b + e + f + c + d;
                gl_FragColor = vec4(float(b), float(c), float(a), 1.0);
            }
            """
        let msl = try ShaderTranspiler().translateFragment(source)
        #expect(msl.contains("int b = a % 3;"))
        #expect(msl.contains("int d = ~a;"))
        #expect(msl.contains("a %= 4;"))
        #expect(msl.contains("a <<= 2;"))
        #expect(msl.contains("a >>= 1;"))
        #expect(msl.contains("a |= 1;"))
        #expect(msl.contains("a &= 7;"))
        #expect(msl.contains("a ^= 2;"))
        #expect(msl.contains("int e = a++;"))
        #expect(msl.contains("int f = --b;"))

        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: msl, options: nil)
            #expect(library.makeFunction(name: "fragment_main") != nil)
        #endif
    }

    @Test("Built-in output variables can be read and component-assigned")
    func outputReadsAndComponentAssignment() throws {
        let vertexMSL = try ShaderTranspiler().translateVertex(
            """
            void main() {
                gl_Position = vec4(0.0, 0.0, 0.0, 1.0);
                gl_Position.z = gl_Position.w;
            }
            """
        )
        #expect(vertexMSL.contains("threeOutput.z = threeOutput.w;"))
        let fragmentMSL = try ShaderTranspiler().translateFragment(
            """
            void main() {
                gl_FragColor = vec4(1.0, 0.5, 0.25, 1.0);
                gl_FragColor.rgb = gl_FragColor.rgb * 0.5;
            }
            """
        )
        #expect(fragmentMSL.contains("threeOutput.rgb = threeOutput.rgb * float3(0.5);"))

        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let vertexLibrary = try device.makeLibrary(source: vertexMSL, options: nil)
            #expect(vertexLibrary.makeFunction(name: "vertex_main") != nil)
            let fragmentLibrary = try device.makeLibrary(source: fragmentMSL, options: nil)
            #expect(fragmentLibrary.makeFunction(name: "fragment_main") != nil)
        #endif
    }

    @Test("User functions that sample textures forward sampler arguments correctly")
    func samplerUserFunctionCall() throws {
        let msl = try ShaderTranspiler().translateFragment(
            """
            uniform sampler2D map;
            varying vec2 vUv;
            float sampleRed(vec2 uv) {
                return texture2D(map, uv).r;
            }
            void main() {
                gl_FragColor = vec4(sampleRed(vUv), 0.0, 0.0, 1.0);
            }
            """
        )
        #expect(msl.contains("map.sample(mapSampler, uv).r"))
        #expect(msl.contains("sampleRed(in.vUv, in, threeOutput, map, mapSampler)"))
        #expect(!msl.contains("map,,"))

        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: msl, options: nil)
            #expect(library.makeFunction(name: "fragment_main") != nil)
        #endif
    }
}
