import ThreeMacros

/// The shader source passed to a material's `onBeforeCompile` callback.
///
/// ```js
/// material.onBeforeCompile = ( shader ) => {
///   shader.vertexShader = '// custom\n' + shader.vertexShader;
/// };
/// ```
///
/// ```swift
/// material.onBeforeCompile = { shader in
///     shader.vertexShader = "// custom\n" + shader.vertexShader
/// }
/// ```
@ThreeMemberwiseInit
public struct ShaderSource: Sendable, Equatable {
    /// The vertex shader source.
    @ThreeInit(default: "")
    public var vertexShader: String

    /// The fragment shader source.
    @ThreeInit(default: "")
    public var fragmentShader: String

    /// Shader preprocessor definitions.
    @ThreeInit(default: [:])
    public var defines: [String: String]
}
