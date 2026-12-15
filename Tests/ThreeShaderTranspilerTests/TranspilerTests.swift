import Testing
import ThreeShaderTranspiler

@Suite("Transpiler")
struct TranspilerTests {
    @Test("Transpiles a fragment shader")
    func transpilesFragment() throws {
        let source = """
            void main() {
                gl_FragColor = vec4(1.0, 0.0, 0.0, 1.0);
            }
            """
        let output = try Transpiler().parse(source)
        #expect(output.contains("fragment"))
    }
}
