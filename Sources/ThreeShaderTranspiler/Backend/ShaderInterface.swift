import ThreeMacros

/// The pipeline stage of a GLSL shader.
public enum ShaderStage: Equatable, Sendable {
    /// The vertex shader stage.
    case vertex
    /// The fragment shader stage.
    case fragment
}

/// The GLSL value types supported in shader interface declarations.
public enum ShaderValueType: String, Equatable, Sendable {
    /// A single-precision floating-point scalar.
    case float
    /// A signed integer scalar.
    case int
    /// An unsigned integer scalar.
    case uint
    /// A boolean scalar.
    case bool
    /// A two-component floating-point vector.
    case vec2
    /// A three-component floating-point vector.
    case vec3
    /// A four-component floating-point vector.
    case vec4
    /// A two-component signed integer vector.
    case ivec2
    /// A three-component signed integer vector.
    case ivec3
    /// A four-component signed integer vector.
    case ivec4
    /// A two-component unsigned integer vector.
    case uvec2
    /// A three-component unsigned integer vector.
    case uvec3
    /// A four-component unsigned integer vector.
    case uvec4
    /// A two-component boolean vector.
    case bvec2
    /// A three-component boolean vector.
    case bvec3
    /// A four-component boolean vector.
    case bvec4
    /// A two-by-two floating-point matrix.
    case mat2
    /// A two-column, three-row floating-point matrix.
    case mat2x3
    /// A two-column, four-row floating-point matrix.
    case mat2x4
    /// A three-column, two-row floating-point matrix.
    case mat3x2
    /// A three-by-three floating-point matrix.
    case mat3
    /// A three-column, four-row floating-point matrix.
    case mat3x4
    /// A four-column, two-row floating-point matrix.
    case mat4x2
    /// A four-column, three-row floating-point matrix.
    case mat4x3
    /// A four-by-four floating-point matrix.
    case mat4
    /// A two-dimensional texture sampler.
    case sampler2D
    /// A cube-map texture sampler.
    case samplerCube
    /// A three-dimensional texture sampler.
    case sampler3D
    /// A two-dimensional array texture sampler.
    case sampler2DArray

    /// Whether this type is a texture sampler excluded from uniform buffers.
    public var isSampler: Bool {
        switch self {
        case .sampler2D, .samplerCube, .sampler3D, .sampler2DArray:
            true
        default:
            false
        }
    }
}

extension ShaderValueType {
    var mslName: String {
        switch self {
        case .float: "float"
        case .int: "int"
        case .uint: "uint"
        case .bool: "bool"
        case .vec2: "float2"
        case .vec3: "float3"
        case .vec4: "float4"
        case .ivec2: "int2"
        case .ivec3: "int3"
        case .ivec4: "int4"
        case .uvec2: "uint2"
        case .uvec3: "uint3"
        case .uvec4: "uint4"
        case .bvec2: "bool2"
        case .bvec3: "bool3"
        case .bvec4: "bool4"
        case .mat2: "float2x2"
        case .mat2x3: "float2x3"
        case .mat2x4: "float2x4"
        case .mat3x2: "float3x2"
        case .mat3: "float3x3"
        case .mat3x4: "float3x4"
        case .mat4x2: "float4x2"
        case .mat4x3: "float4x3"
        case .mat4: "float4x4"
        case .sampler2D: "texture2d<float>"
        case .samplerCube: "texturecube<float>"
        case .sampler3D: "texture3d<float>"
        case .sampler2DArray: "texture2d_array<float>"
        }
    }

    var expressionType: ShaderType? {
        switch self {
        case .float: .float
        case .int: .int
        case .uint: .uint
        case .bool: .bool
        case .vec2: .vec2
        case .vec3: .vec3
        case .vec4: .vec4
        case .ivec2: .ivec2
        case .ivec3: .ivec3
        case .ivec4: .ivec4
        case .uvec2: .uvec2
        case .uvec3: .uvec3
        case .uvec4: .uvec4
        case .bvec2: .bvec2
        case .bvec3: .bvec3
        case .bvec4: .bvec4
        case .mat2: .mat2
        case .mat2x3: .mat2x3
        case .mat2x4: .mat2x4
        case .mat3x2: .mat3x2
        case .mat3: .mat3
        case .mat3x4: .mat3x4
        case .mat4x2: .mat4x2
        case .mat4x3: .mat4x3
        case .mat4: .mat4
        case .sampler2D, .samplerCube, .sampler3D, .sampler2DArray:
            nil
        }
    }

    init?(type: ShaderType) {
        if case .array(let element, _) = type {
            self.init(type: element)
            return
        }
        switch type {
        case .float: self = .float
        case .int: self = .int
        case .uint: self = .uint
        case .bool: self = .bool
        case .vec2: self = .vec2
        case .vec3: self = .vec3
        case .vec4: self = .vec4
        case .ivec2: self = .ivec2
        case .ivec3: self = .ivec3
        case .ivec4: self = .ivec4
        case .uvec2: self = .uvec2
        case .uvec3: self = .uvec3
        case .uvec4: self = .uvec4
        case .bvec2: self = .bvec2
        case .bvec3: self = .bvec3
        case .bvec4: self = .bvec4
        case .mat2: self = .mat2
        case .mat2x3: self = .mat2x3
        case .mat2x4: self = .mat2x4
        case .mat3x2: self = .mat3x2
        case .mat3: self = .mat3
        case .mat3x4: self = .mat3x4
        case .mat4x2: self = .mat4x2
        case .mat4x3: self = .mat4x3
        case .mat4: self = .mat4
        case .sampler2D: self = .sampler2D
        case .samplerCube: self = .samplerCube
        case .sampler3D: self = .sampler3D
        case .sampler2DArray: self = .sampler2DArray
        case .structType, .array, .void:
            return nil
        }
    }
}

/// A uniform declared at the top of a GLSL shader.
@ThreeMemberwiseInit
public struct ShaderUniform: Equatable, Sendable {
    /// The GLSL identifier of the uniform.
    public let name: String
    /// The GLSL type of the uniform.
    public let type: ShaderValueType
    /// The array length of the uniform declaration, or `1` for non-array uniforms.
    @ThreeInit(default: 1)
    public let arrayCount: Int
}

/// A vertex attribute declared at the top of a GLSL shader.
@ThreeMemberwiseInit
public struct ShaderAttribute: Equatable, Sendable {
    /// The GLSL identifier of the attribute.
    public let name: String
    /// The GLSL type of the attribute.
    public let type: ShaderValueType
    /// The array length of the attribute declaration, or `1` for non-array attributes.
    @ThreeInit(default: 1)
    public let arrayCount: Int
}

/// A varying declared at the top of a GLSL shader.
@ThreeMemberwiseInit
public struct ShaderVarying: Equatable, Sendable {
    /// The GLSL identifier of the varying.
    public let name: String
    /// The GLSL type of the varying.
    public let type: ShaderValueType
    /// The array length of the varying declaration, or `1` for non-array varyings.
    @ThreeInit(default: 1)
    public let arrayCount: Int
}

/// A sampler declared at the top of a GLSL shader.
@ThreeMemberwiseInit
public struct ShaderSampler: Equatable, Sendable {
    /// The GLSL identifier of the sampler.
    public let name: String
}

/// The result of translating a GLSL shader into Metal Shading Language.
public struct TranspiledShader: Equatable, Sendable {
    /// The generated Metal Shading Language source.
    public let msl: String
    /// The uniforms declared by the shader, in source order.
    public let uniforms: [ShaderUniform]
    /// The vertex attributes declared by the shader, in source order.
    public let attributes: [ShaderAttribute]
    /// The varyings declared by the shader, in source order.
    public let varyings: [ShaderVarying]
    /// The sampler uniforms declared by the shader, in source order.
    public let samplers: [ShaderSampler]
    /// The name of the generated Metal entry point.
    public let functionName: String

    /// Creates the result of translating a shader.
    ///
    /// - Parameters:
    ///   - msl: The generated Metal Shading Language source.
    ///   - uniforms: The uniforms declared by the shader.
    ///   - attributes: The vertex attributes declared by the shader.
    ///   - varyings: The varyings declared by the shader.
    ///   - functionName: The name of the generated Metal entry point.
    ///   - samplers: The sampler uniforms declared by the shader.
    public init(
        msl: String,
        uniforms: [ShaderUniform],
        attributes: [ShaderAttribute],
        varyings: [ShaderVarying],
        functionName: String,
        samplers: [ShaderSampler] = [],
    ) {
        self.msl = msl
        self.uniforms = uniforms
        self.attributes = attributes
        self.varyings = varyings
        self.samplers = samplers
        self.functionName = functionName
    }
}
