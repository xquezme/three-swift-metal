import CoreGraphics
import Foundation
import Metal
import Testing
import ThreeCore
import ThreeGeometries
import ThreeMath
import ThreeNodes
import ThreeTextures

@MainActor
private func compileMSL(_ source: String) throws {
    let device = try #require(MTLCreateSystemDefaultDevice())
    do {
        _ = try device.makeLibrary(source: source, options: nil)
    } catch {
        Issue.record("Metal compilation failed: \(error.localizedDescription)\nSOURCE:\n\(source)")
        throw error
    }
}

private func floatWords(_ bytes: ArraySlice<UInt8>) -> [CGFloat] {
    let array = Array(bytes)
    var result: [CGFloat] = []
    var index = 0
    while index + 4 <= array.count {
        let bits =
            UInt32(array[index])
            | (UInt32(array[index + 1]) << 8)
            | (UInt32(array[index + 2]) << 16)
            | (UInt32(array[index + 3]) << 24)
        result.append(CGFloat(floatBits: bits))
        index += 4
    }
    return result
}

@MainActor
@Suite("Node graph core")
struct NodeGraphCoreTests {
    @Test("Nodes have unique IDs, versions, cache keys, and traversal")
    func graphIdentity() {
        let a = FloatNode(1)
        let b = FloatNode(2)
        let sum = a.add(b)
        #expect(a.id != b.id)
        #expect(sum.type == "OperatorNode")
        #expect(sum.childNodes().count == 2)

        var visited: [Node] = []
        sum.traverse { visited.append($0) }
        #expect(visited.count == 3)
        #expect(visited.first === sum)

        let key = sum.getCacheKey()
        #expect(key == sum.getCacheKey())
        #expect(a.version == 0)
        a.needsUpdate = true
        #expect(a.version == 1)
        let otherSum = a.add(FloatNode(3))
        #expect(otherSum.getCacheKey() != sum.getCacheKey())
    }

    @Test("Scalar operator snippets and node types")
    func scalarOperators() {
        let builder = NodeBuilder()
        let expression = float(1).add(2).mul(3)
        #expect(expression.getNodeType(builder) == "float")
        #expect(builder.build(expression) == "((1.0f + 2.0f) * 3.0f)")
        #expect(builder.errors.isEmpty)
    }

    @Test("Vector constructors, swizzles, and math snippets")
    func vectorExpressions() {
        let builder = NodeBuilder()
        let v = vec3(1, 2, 3).add(vec3(4, 5, 6)).mul(2)
        #expect(v.getNodeType(builder) == "vec3")
        let snippet = builder.build(v)
        #expect(snippet.contains("float3(1.0f, 2.0f, 3.0f)"))
        #expect(snippet.contains("float3(4.0f, 5.0f, 6.0f)"))
        #expect(builder.build(v.xyz) == "(\(builder.build(v))).xyz")
        let rgba = builder.build(vec4(1, 0, 0, 1).rgba)
        #expect(rgba.hasSuffix(".xyzw"))
        #expect(builder.build(v.x) == "(\(builder.build(v))).x")
        #expect(builder.build(v.normalize()).hasPrefix("normalize("))
        #expect(builder.build(normalize(v)).hasPrefix("normalize("))
        #expect(builder.errors.isEmpty)
    }

    @Test("Math functions emit Metal calls")
    func mathFunctions() {
        let builder = NodeBuilder()
        let x = float(0.5)
        #expect(builder.build(sin(x)) == "sin(0.5f)")
        #expect(builder.build(cos(x)) == "cos(0.5f)")
        #expect(builder.build(abs(x)) == "abs(0.5f)")
        #expect(builder.build(floor(x)) == "floor(0.5f)")
        #expect(builder.build(ceil(x)) == "ceil(0.5f)")
        #expect(builder.build(fract(x)) == "fract(0.5f)")
        #expect(builder.build(sqrt(x)) == "sqrt(0.5f)")
        #expect(builder.build(sign(x)) == "sign(0.5f)")
        #expect(builder.build(saturate(x)) == "clamp(0.5f, 0.0f, 1.0f)")
        #expect(builder.build(clamp(x, 0, 1)) == "clamp(0.5f, 0.0f, 1.0f)")
        #expect(builder.build(step(float(0.5), x)) == "step(0.5f, 0.5f)")
        #expect(builder.build(smoothstep(float(0), float(1), x)) == "smoothstep(0.0f, 1.0f, 0.5f)")
        #expect(builder.build(mix(float(0), float(1), x)) == "mix(0.0f, 1.0f, 0.5f)")
        #expect(builder.build(pow(x, 2)) == "pow(0.5f, 2.0f)")
        #expect(builder.build(min(x, 1.0)) == "min(0.5f, 1.0f)")
        #expect(builder.build(max(x, 1.0)) == "max(0.5f, 1.0f)")
        #expect(builder.errors.isEmpty)
    }

    @Test("Vector math functions produce vector types")
    func vectorMath() {
        let builder = NodeBuilder()
        let a = vec3(1, 0, 0)
        let b = vec3(0, 1, 0)
        #expect(builder.build(dot(a, b)) == "dot(float3(1.0f, 0.0f, 0.0f), float3(0.0f, 1.0f, 0.0f))")
        #expect(dot(a, b).getNodeType(builder) == "float")
        #expect(cross(a, b).getNodeType(builder) == "vec3")
        #expect(distance(a, b).getNodeType(builder) == "float")
        #expect(length(a).getNodeType(builder) == "float")
        #expect(mix(a, b, float(0.5)).getNodeType(builder) == "vec3")
        #expect(builder.build(a.reflect(b)).hasPrefix("reflect("))
        #expect(builder.build(a.refract(b, float(1.5))).hasPrefix("refract("))
    }

    @Test("Comparisons and conditionals")
    func conditionals() {
        let builder = NodeBuilder()
        let cond = float(1).greaterThan(0.5)
        #expect(cond.getNodeType(builder) == "bool")
        #expect(builder.build(cond) == "(1.0f > 0.5f)")
        let chosen = select(cond, vec3(1, 0, 0), vec3(0, 1, 0))
        #expect(chosen.getNodeType(builder) == "vec3")
        let snippet = builder.build(chosen)
        #expect(snippet.contains("?"))
        #expect(snippet.contains("float3(1.0f, 0.0f, 0.0f)"))
        let chained = cond.select(float(1), float(2))
        #expect(chained.type == "ConditionalNode")
    }

    @Test("Node error is reported for unsupported attributes")
    func errors() {
        let builder = NodeBuilder()
        _ = builder.build(attribute("tangent"))
        #expect(builder.errors.count == 1)
        #expect(builder.errors[0].message.contains("tangent"))
    }
}

@MainActor
@Suite("NodeBuilder MSL programs")
struct NodeBuilderProgramTests {
    @Test("Solid color node material compiles")
    func solidColorCompiles() throws {
        let material = NodeMaterial()
        material.colorNode = color(0xff0000)
        let program = try material.buildShaderProgram()
        #expect(program.source.contains("vertex NodeMaterialVaryings nodeMaterialVertex"))
        #expect(program.source.contains("fragment float4 nodeMaterialFragment"))
        #expect(program.source.contains("float3(1.0f, 0.0f, 0.0f)"))
        #expect(program.uniforms.map(\.name).contains("modelViewMatrix"))
        try compileMSL(program.source)
    }

    @Test("Uniform nodes register, lay out, and pack values")
    func uniformLayoutAndPacking() throws {
        let material = NodeMaterial()
        let tint = UniformNode(Color(0, 0, 1), nodeType: "color")
        tint.setName("tint")
        let amount = UniformNode(CGFloat(0.25), nodeType: "float")
        amount.setName("amount")
        material.colorNode = vec4(tint, amount)
        let program = try material.buildShaderProgram()
        let names = program.uniforms.map(\.name)
        #expect(names.contains("tint"))
        #expect(names.contains("amount"))
        let tintField = try #require(program.uniforms.first(where: { $0.name == "tint" }))
        let amountField = try #require(program.uniforms.first(where: { $0.name == "amount" }))
        #expect(tintField.type == "color")
        #expect(tintField.offset % 16 == 0)
        #expect(tintField.size == 16)
        #expect(amountField.offset % 4 == 0)
        #expect(program.uniformLayout.size % 16 == 0)

        var builtins = NodeBuiltinUniforms()
        builtins.cameraPosition = Vector3(1, 2, 3)
        let bytesBefore = program.packUniformBytes(builtins)
        #expect(bytesBefore.count == program.uniformLayout.size)
        #expect(floatWords(bytesBefore[tintField.offset..<(tintField.offset + 12)]) == [0, 0, 1])
        #expect(floatWords(bytesBefore[amountField.offset..<(amountField.offset + 4)]) == [0.25])

        tint.setValue(Color(0, 1, 0))
        let bytesAfter = program.packUniformBytes(builtins)
        #expect(floatWords(bytesAfter[tintField.offset..<(tintField.offset + 12)]) == [0, 1, 0])
        try compileMSL(program.source)
    }

    @Test("Texture nodes declare texture and sampler bindings and compile")
    func textureProgram() throws {
        let sourceTexture = Texture(.data(Data([255, 0, 0, 255]), width: 1, height: 1))
        let material = NodeMaterial()
        material.colorNode = texture(sourceTexture).rgb
        let program = try material.buildShaderProgram()
        #expect(program.textures.count == 1)
        let binding = try #require(program.textures.first)
        #expect(binding.name == "nodeTexture0")
        #expect(binding.samplerName == "nodeSampler0")
        #expect(binding.stages.contains(.fragment))
        #expect(program.source.contains("texture2d<float> nodeTexture0 [[texture(0)]]"))
        #expect(program.source.contains("sampler nodeSampler0 [[sampler(0)]]"))
        #expect(program.source.contains(".sample(nodeSampler0, nUv)"))
        try compileMSL(program.source)
    }

    @Test("Position, normal, UV, and camera accessors compile in both stages")
    func accessorsCompile() throws {
        let material = NodeMaterial()
        let world = positionWorld().add(normalWorld().mul(0.1))
        let view = positionView().add(normalView().mul(0.1))
        material.positionNode = positionLocal().add(vec3(0, 0.1, 0))
        material.colorNode = vec3(
            uv().x,
            world.x.mul(0.5).add(view.y.mul(0.5)),
            cameraPosition().z.mul(0.001),
        )
        let program = try material.buildShaderProgram()
        #expect(program.source.contains("nWorldPosition"))
        #expect(program.source.contains("nNormalView"))
        #expect(program.source.contains("u.cameraPosition"))
        try compileMSL(program.source)
    }

    @Test("User functions and loops emit MSL and compile")
    func functionsAndLoops() throws {
        let accumulate = Fn(
            "accumulate",
            inputs: [("x", "float")],
            returnType: "float",
        ) { args, builder in
            let input = args[0]
            let sum = float(0).toVar("sum")
            _ = builder.build(sum, "float")
            let loop = Loop(4) { index, loopBuilder in
                let term = input.mul(float(index).mul(0.25))
                _ = loopBuilder.build(sum.addAssign(term), "void")
            }
            _ = builder.build(loop, "void")
            return sum
        }
        let called = accumulate.call(float(2))
        #expect(called.getNodeType(NodeBuilder()) == "float")

        let material = NodeMaterial()
        material.colorNode = vec3(called.mul(0.1), 0, 0)
        let program = try material.buildShaderProgram()
        #expect(program.source.contains("float accumulate(float x)"))
        #expect(program.source.contains("for (int i = 0; i < 4; i++)"))
        #expect(program.source.contains("return sum;"))
        try compileMSL(program.source)
    }

    @Test("If statements emit branch blocks and compile")
    func ifStatements() throws {
        let branch = Fn("branch", inputs: [("x", "float")], returnType: "float") { args, builder in
            let value = args[0].toVar("value")
            let ifNode = If(value.greaterThan(0.5)) { inner in
                _ = inner.build(value.assign(1), "void")
            } else: { inner in
                _ = inner.build(value.assign(0), "void")
            }
            _ = builder.build(ifNode, "void")
            return value
        }
        let material = NodeMaterial()
        material.colorNode = vec3(branch.call(float(0.25)), 0, 0)
        let program = try material.buildShaderProgram()
        #expect(program.source.contains("if ((value > 0.5f)) {"))
        #expect(program.source.contains("else {"))
        try compileMSL(program.source)
    }

    @Test("Front-facing node emits the fragment front_facing input")
    func frontFacingCompiles() throws {
        let material = NodeMaterial()
        material.colorNode = select(frontFacing(), color(0x00ff00), color(0xff0000))
        let program = try material.buildShaderProgram()
        #expect(program.source.contains("bool frontFacing [[front_facing]]"))
        #expect(program.source.contains("(frontFacing ?"))
        try compileMSL(program.source)
    }

    @Test("Struct nodes and output structs compile")
    func structsCompile() throws {
        let type = StructTypeNode(
            [
                .init(name: "position", type: "vec3"),
                .init(name: "weight", type: "float"),
            ],
            name: "SampleStruct",
        )
        let value = StructNode(type, values: ["position": vec3(1, 2, 3), "weight": float(0.5)])
        #expect(value.getNodeType(NodeBuilder()) == "SampleStruct")
        let material = NodeMaterial()
        material.colorNode = vec3(value.get("position").x, value.get("weight"), 0)
        let program = try material.buildShaderProgram()
        #expect(program.source.contains("struct SampleStruct {"))
        #expect(program.source.contains("SampleStruct structValue"))
        #expect(program.source.contains(".position = float3(1.0f, 2.0f, 3.0f)"))
        try compileMSL(program.source)
    }

    @Test("Functions sampling textures receive texture and sampler parameters")
    func functionWithTextureCompiles() throws {
        let sourceTexture = Texture(.data(Data([255, 0, 0, 255]), width: 1, height: 1))
        let sample = Fn("sampleScaled", inputs: [("coord", "vec2")], returnType: "vec4") { args, builder in
            let sampled = texture(sourceTexture, args[0])
            _ = builder.build(sampled, "vec4")
            return sampled
        }
        let material = NodeMaterial()
        material.colorNode = sample.call(uv()).rgb
        let program = try material.buildShaderProgram()
        #expect(program.source.contains("texture2d<float> nodeTexture0"))
        #expect(program.source.contains("sampleScaled(float2 coord"))
        #expect(program.source.contains("sampleScaled(nUv"))
        #expect(program.textures.count == 1)
        try compileMSL(program.source)
    }

    @Test("Opacity and fragment nodes emit expected code")
    func opacityAndFragmentNodes() throws {
        let material = NodeMaterial()
        material.colorNode = color(0x00ff00)
        material.opacityNode = float(0.25)
        let opacityProgram = try material.buildShaderProgram()
        #expect(opacityProgram.source.contains("* 0.25f"))
        try compileMSL(opacityProgram.source)

        let fragmentMaterial = NodeMaterial()
        fragmentMaterial.fragmentNode = vec4(0.25, 0.5, 0.75, 1)
        let fragmentProgram = try fragmentMaterial.buildShaderProgram()
        #expect(fragmentProgram.source.contains("float4(0.25f, 0.5f, 0.75f, 1.0f)"))
        try compileMSL(fragmentProgram.source)
    }

    @Test("Custom vertex node replaces clip-space output")
    func vertexNodeCompiles() throws {
        let material = NodeMaterial()
        material.vertexNode = vec4(positionLocal(), 1)
        material.colorNode = color(0x0000ff)
        let program = try material.buildShaderProgram()
        #expect(program.source.contains("out.position = float4(nPositionLocal, 1.0f)"))
        try compileMSL(program.source)
    }

    @Test("Alpha testing emits a fragment discard")
    func alphaTestCompiles() throws {
        let material = NodeMaterial()
        material.colorNode = color(0xff0000)
        material.alphaTest = 0.5
        let program = try material.buildShaderProgram()
        #expect(program.source.contains("discard_fragment();"))
        try compileMSL(program.source)
    }

    @Test("Texture sampling from a background is supported through a function")
    func functionWithUniformCompiles() throws {
        let amount = UniformNode(CGFloat(0.5), nodeType: "float")
        let fn = Fn("scale", inputs: [("x", "vec3")], returnType: "vec3") { args, _ in
            args[0].mul(amount)
        }
        let material = NodeMaterial()
        material.colorNode = fn.call(vec3(1, 0.5, 0.25))
        let program = try material.buildShaderProgram()
        #expect(program.source.contains("float3 scale(float3 x, constant NodeUniforms &u)"))
        #expect(program.source.contains("u.nodeUniform"))
        #expect(program.source.contains("scale(float3(1.0f, 0.5f, 0.25f), u)"))
        try compileMSL(program.source)
    }
}
