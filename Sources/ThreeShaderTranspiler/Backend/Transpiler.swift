import Foundation

/// Transpiles GLSL shader source into Metal Shading Language.
///
/// ```js
/// const transpiler = new Transpiler( decoder, encoder );
/// const output = transpiler.parse( glslSource );
/// ```
///
/// ```swift
/// let transpiler = Transpiler()
/// let output = try transpiler.parse(glslSource)
/// ```
public struct Transpiler: Sendable {
    private let shaderTranspiler = ShaderTranspiler()

    public init() {}

    /// Parses shader source and returns Metal Shading Language source.
    public func parse(_ source: String, stage: ShaderStage = .fragment) throws -> String {
        switch stage {
        case .vertex:
            return try shaderTranspiler.translateVertex(source)
        case .fragment:
            return try shaderTranspiler.translateFragment(source)
        }
    }
}
