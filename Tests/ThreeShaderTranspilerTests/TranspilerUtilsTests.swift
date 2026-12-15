import Testing
import ThreeShaderTranspiler

@Suite("TranspilerUtils")
struct TranspilerUtilsTests {
    @Test("Classifies and converts GLSL types")
    func utils() {
        #expect(TranspilerUtils.isExpression(TranspilerStatementInfo()))
        #expect(!TranspilerUtils.isExpression(TranspilerStatementInfo(isConditional: true)))
        #expect(TranspilerUtils.isPrimitive("true"))
        #expect(TranspilerUtils.isPrimitive("-1.5"))
        #expect(!TranspilerUtils.isPrimitive("abc"))
        #expect(TranspilerUtils.isBuiltinType("vec3"))
        #expect(TranspilerUtils.isBuiltinType("mat4x2"))
        #expect(TranspilerUtils.isBuiltinType("uint"))
        #expect(!TranspilerUtils.isBuiltinType("MyType"))
        #expect(TranspilerUtils.toFloatType("int") == "float")
        #expect(TranspilerUtils.toFloatType("uvec2") == "vec2")
        #expect(TranspilerUtils.toFloatType("ivec4") == "vec4")
        #expect(TranspilerUtils.toFloatType("mat3") == "mat3")
    }
}
