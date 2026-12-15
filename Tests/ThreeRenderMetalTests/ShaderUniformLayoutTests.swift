#if canImport(Metal)
    import Metal
    import Testing
    import ThreeCore
    import ThreeMaterials
    import ThreeMath
    import ThreeShaderTranspiler
    import CoreGraphics
    @testable import ThreeRenderMetal

    private func float(at offset: Int, in bytes: [UInt8]) -> CGFloat {
        let bits =
            UInt32(bytes[offset])
            | (UInt32(bytes[offset + 1]) << 8)
            | (UInt32(bytes[offset + 2]) << 16)
            | (UInt32(bytes[offset + 3]) << 24)
        return CGFloat(floatBits: bits)
    }

    private func int32(at offset: Int, in bytes: [UInt8]) -> Int32 {
        let bits =
            UInt32(bytes[offset])
            | (UInt32(bytes[offset + 1]) << 8)
            | (UInt32(bytes[offset + 2]) << 16)
            | (UInt32(bytes[offset + 3]) << 24)
        return Int32(bitPattern: bits)
    }

    private func emptyBuiltins() -> ShaderBuiltinUniformValues {
        ShaderBuiltinUniformValues(
            modelMatrix: Matrix4(),
            modelViewMatrix: Matrix4(),
            projectionMatrix: Matrix4(),
            viewMatrix: Matrix4(),
            normalMatrix: Matrix3(),
            cameraPosition: Vector3(),
            isOrthographic: false,
        )
    }

    @MainActor
    @Suite("Shader uniform layout")
    struct ShaderUniformLayoutTests {
        @Test("MSL constant buffer alignment sizes follow field order")
        func alignment() throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let uniforms = [
                ShaderUniform(name: "a", type: .bool),
                ShaderUniform(name: "b", type: .float),
                ShaderUniform(name: "c", type: .vec3),
                ShaderUniform(name: "d", type: .vec4),
                ShaderUniform(name: "e", type: .mat3),
                ShaderUniform(name: "f", type: .mat4),
                ShaderUniform(name: "g", type: .sampler2D),
                ShaderUniform(name: "h", type: .vec2),
            ]
            let layout = ShaderUniformLayout(uniforms: uniforms)
            #expect(layout.fields.map(\.name) == ["a", "b", "c", "d", "e", "f", "h"])
            #expect(layout.fields.map(\.offset) == [0, 4, 16, 32, 48, 96, 160])
            #expect(layout.fields.map(\.size) == [1, 4, 16, 16, 48, 64, 8])
            #expect(layout.fields.map(\.alignment) == [1, 4, 16, 16, 16, 16, 8])
            #expect(layout.size == 176)
        }

        @Test("Packing writes scalars, vectors, matrices, and padding bytes")
        func packing() throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let matrix = Matrix3(
                1,
                2,
                3,
                4,
                5,
                6,
                7,
                8,
                9,
            )
            let shader = TranspiledShader(
                msl: "",
                uniforms: [
                    ShaderUniform(name: "flag", type: .bool),
                    ShaderUniform(name: "amount", type: .int),
                    ShaderUniform(name: "scale", type: .float),
                    ShaderUniform(name: "offset", type: .vec3),
                    ShaderUniform(name: "direction", type: .vec2),
                    ShaderUniform(name: "rotation", type: .mat3),
                ],
                attributes: [],
                varyings: [],
                functionName: "fragment_main",
            )
            let material = ShaderMaterial()
            material.uniforms = [
                "flag": Uniform(true),
                "amount": Uniform(7),
                "scale": Uniform(CGFloat(0.5)),
                "offset": Uniform(Vector3(1, 2, 3)),
                "direction": Uniform(Vector2(4, 5)),
                "rotation": Uniform(matrix),
            ]
            let layout = ShaderUniformLayout(uniforms: shader.uniforms)
            let bytes = try #require(
                try ShaderUniformPacker.pack(
                    shader: shader,
                    material: material,
                    builtins: emptyBuiltins(),
                    stage: .fragment,
                    label: "PackingTest",
                )
            )
            #expect(bytes.count == max(layout.size, 4))

            let fields = Dictionary(uniqueKeysWithValues: layout.fields.map { ($0.name, $0) })
            let flag = try #require(fields["flag"])
            let amount = try #require(fields["amount"])
            let scale = try #require(fields["scale"])
            let offset = try #require(fields["offset"])
            let direction = try #require(fields["direction"])
            let rotation = try #require(fields["rotation"])

            #expect(bytes[flag.offset] == 1)
            #expect(int32(at: amount.offset, in: bytes) == 7)
            #expect(float(at: scale.offset, in: bytes) == 0.5)
            #expect(float(at: offset.offset, in: bytes) == 1)
            #expect(float(at: offset.offset + 4, in: bytes) == 2)
            #expect(float(at: offset.offset + 8, in: bytes) == 3)
            #expect(Array(bytes[(offset.offset + 12)..<(offset.offset + 16)]) == [0, 0, 0, 0])
            #expect(float(at: direction.offset, in: bytes) == 4)
            #expect(float(at: direction.offset + 4, in: bytes) == 5)

            for column in 0..<3 {
                for row in 0..<3 {
                    let expected = matrix.elements[column * 3 + row]
                    #expect(float(at: rotation.offset + column * 16 + row * 4, in: bytes) == expected)
                }
                let pad = rotation.offset + column * 16 + 12
                #expect(Array(bytes[pad..<(pad + 4)]) == [0, 0, 0, 0])
            }
        }

        @Test("Color values pack into vec3 and vec4 uniforms and built-ins override material entries")
        func colorAndBuiltins() throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let shader = TranspiledShader(
                msl: "",
                uniforms: [
                    ShaderUniform(name: "tint", type: .vec3),
                    ShaderUniform(name: "cameraPosition", type: .vec3),
                    ShaderUniform(name: "isOrthographic", type: .bool),
                    ShaderUniform(name: "alreadyTinted", type: .vec4),
                ],
                attributes: [],
                varyings: [],
                functionName: "fragment_main",
            )
            let material = ShaderMaterial()
            material.uniforms = [
                "tint": Uniform(Color(1, 0.5, 0.25)),
                "cameraPosition": Uniform(Vector3(9, 9, 9)),
                "isOrthographic": Uniform(false),
                "alreadyTinted": Uniform(Color(0.25, 0.5, 0.75)),
            ]
            let builtins = ShaderBuiltinUniformValues(
                modelMatrix: Matrix4(),
                modelViewMatrix: Matrix4(),
                projectionMatrix: Matrix4(),
                viewMatrix: Matrix4(),
                normalMatrix: Matrix3(),
                cameraPosition: Vector3(1, 2, 3),
                isOrthographic: true,
            )
            let layout = ShaderUniformLayout(uniforms: shader.uniforms)
            let bytes = try #require(
                try ShaderUniformPacker.pack(
                    shader: shader,
                    material: material,
                    builtins: builtins,
                    stage: .fragment,
                    label: "BuiltinTest",
                )
            )
            let fields = Dictionary(uniqueKeysWithValues: layout.fields.map { ($0.name, $0) })
            let tint = try #require(fields["tint"])
            let cameraPosition = try #require(fields["cameraPosition"])
            let isOrthographic = try #require(fields["isOrthographic"])
            let alreadyTinted = try #require(fields["alreadyTinted"])

            #expect(float(at: tint.offset, in: bytes) == 1)
            #expect(float(at: tint.offset + 4, in: bytes) == 0.5)
            #expect(float(at: tint.offset + 8, in: bytes) == 0.25)
            #expect(float(at: cameraPosition.offset, in: bytes) == 1)
            #expect(float(at: cameraPosition.offset + 4, in: bytes) == 2)
            #expect(float(at: cameraPosition.offset + 8, in: bytes) == 3)
            #expect(bytes[isOrthographic.offset] == 1)
            #expect(float(at: alreadyTinted.offset, in: bytes) == 0.25)
            #expect(float(at: alreadyTinted.offset + 4, in: bytes) == 0.5)
            #expect(float(at: alreadyTinted.offset + 8, in: bytes) == 0.75)
            #expect(float(at: alreadyTinted.offset + 12, in: bytes) == 1)
        }

        @Test("Unsupported uniform value types report the uniform name")
        func unsupportedValue() throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let shader = TranspiledShader(
                msl: "",
                uniforms: [ShaderUniform(name: "tint", type: .vec4)],
                attributes: [],
                varyings: [],
                functionName: "fragment_main",
            )
            let material = ShaderMaterial()
            material.uniforms = ["tint": Uniform("red")]
            do {
                _ = try ShaderUniformPacker.pack(
                    shader: shader,
                    material: material,
                    builtins: emptyBuiltins(),
                    stage: .fragment,
                    label: "BadUniform",
                )
                Issue.record("Expected shaderCompilation error")
            } catch let error as MetalRenderError {
                guard case .shaderCompilation(let message) = error else {
                    Issue.record("Unexpected error: \(error)")
                    return
                }
                #expect(message.contains("BadUniform"))
                #expect(message.contains("uniform 'tint' expects a vec4 value"))
            } catch {
                Issue.record("Unexpected error: \(error)")
            }
        }
    }
#endif
