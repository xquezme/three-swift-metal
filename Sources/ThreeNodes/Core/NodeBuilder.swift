import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeTextures

/// A field in the generated Metal uniform structure.
@ThreeMemberwiseInit
public struct NodeUniformField: Sendable, Equatable {
    /// The field name.
    public let name: String
    /// The node type.
    public let type: String
    /// The byte offset in the constant buffer.
    public let offset: Int
    /// The byte size of the field.
    public let size: Int
    /// The byte alignment of the field.
    public let alignment: Int
}

/// Layout of a generated Metal uniform structure.
public struct NodeUniformLayout: Sendable, Equatable {
    /// The fields in declaration order.
    public let fields: [NodeUniformField]
    /// The total byte size including tail padding.
    public let size: Int

    /// Creates a layout from field specifications.
    public init(types: [(name: String, type: String)]) {
        var fields: [NodeUniformField] = []
        var offset = 0
        var maximumAlignment = 1
        for entry in types {
            let metrics = NodeBuilder.mslMetrics(for: entry.type)
            let remainder = offset % metrics.alignment
            if remainder != 0 {
                offset += metrics.alignment - remainder
            }
            fields.append(
                NodeUniformField(
                    name: entry.name,
                    type: entry.type,
                    offset: offset,
                    size: metrics.size,
                    alignment: metrics.alignment,
                )
            )
            offset += metrics.size
            maximumAlignment = max(maximumAlignment, metrics.alignment)
        }
        if offset > 0 {
            let remainder = offset % maximumAlignment
            if remainder != 0 {
                offset += maximumAlignment - remainder
            }
        }
        self.fields = fields
        self.size = offset
    }
}

/// Built-in matrix and camera values supplied by the renderer.
public struct NodeBuiltinUniforms: Sendable {
    /// The object world matrix.
    public var modelMatrix: Matrix4
    /// The object view matrix.
    public var modelViewMatrix: Matrix4
    /// The camera projection matrix.
    public var projectionMatrix: Matrix4
    /// The camera view matrix.
    public var viewMatrix: Matrix4
    /// The normal matrix in view space.
    public var normalMatrix: Matrix3
    /// The camera world position.
    public var cameraPosition: Vector3

    /// Creates built-in uniform values.
    public init(
        modelMatrix: Matrix4? = nil,
        modelViewMatrix: Matrix4? = nil,
        projectionMatrix: Matrix4? = nil,
        viewMatrix: Matrix4? = nil,
        normalMatrix: Matrix3? = nil,
        cameraPosition: Vector3? = nil,
    ) {
        self.modelMatrix = modelMatrix ?? Matrix4()
        self.modelViewMatrix = modelViewMatrix ?? Matrix4()
        self.projectionMatrix = projectionMatrix ?? Matrix4()
        self.viewMatrix = viewMatrix ?? Matrix4()
        self.normalMatrix = normalMatrix ?? Matrix3()
        self.cameraPosition = cameraPosition ?? Vector3()
    }
}

/// A uniform field binding produced by a node build.
@MainActor
public struct NodeUniformBinding {
    /// The field name in the uniform structure.
    public let name: String
    /// The node type.
    public let type: String
    /// The byte offset.
    public let offset: Int
    /// The byte size.
    public let size: Int
    /// The backing uniform node, or `nil` for built-in fields.
    public let node: UniformNode?
    /// The built-in field key, or `nil` for node-backed fields.
    public let builtinName: String?
}

/// A texture and sampler binding produced by a node build.
@MainActor
public struct NodeTextureBinding {
    /// The MSL texture parameter name.
    public let name: String
    /// The MSL sampler parameter name.
    public let samplerName: String
    /// The binding index.
    public let index: Int
    /// The texture node providing the texture.
    public let node: TextureNode
    /// The stages that sample the texture.
    public let stages: Set<NodeShaderStage>
}

/// The generated Metal shader program for a node material.
@MainActor
public struct NodeShaderProgram {
    /// The complete MSL source for both stages.
    public let source: String
    /// The vertex function name.
    public let vertexFunction: String
    /// The fragment function name.
    public let fragmentFunction: String
    /// The uniform bindings in declaration order.
    public let uniforms: [NodeUniformBinding]
    /// The uniform layout.
    public let uniformLayout: NodeUniformLayout
    /// The texture bindings.
    public let textures: [NodeTextureBinding]
    /// Whether the vertex descriptor must supply a color attribute.
    public let usesColorAttribute: Bool
    /// Compiler diagnostics recorded while building.
    public let errors: [NodeError]

    /// Packs the built-in and node uniform values into a constant-buffer byte array.
    public func packUniformBytes(_ builtins: NodeBuiltinUniforms) -> [UInt8] {
        guard uniformLayout.size > 0 else { return [] }
        var bytes = [UInt8](repeating: 0, count: uniformLayout.size)
        for binding in uniforms {
            let encoded: [UInt8]
            if let builtinName = binding.builtinName {
                encoded = Self.encodeBuiltin(builtinName, builtins: builtins, type: binding.type)
            } else if let node = binding.node {
                encoded = Self.encodeValue(node.value, type: binding.type)
            } else {
                continue
            }
            let end = min(bytes.count, binding.offset + encoded.count)
            if binding.offset < end {
                bytes.replaceSubrange(binding.offset..<end, with: encoded.prefix(end - binding.offset))
            }
        }
        return bytes
    }

    @MainActor
    private static func encodeBuiltin(
        _ name: String,
        builtins: NodeBuiltinUniforms,
        type: String,
    ) -> [UInt8] {
        switch name {
        case "modelMatrix":
            return encodeValue(builtins.modelMatrix, type: "mat4")
        case "modelViewMatrix":
            return encodeValue(builtins.modelViewMatrix, type: "mat4")
        case "projectionMatrix":
            return encodeValue(builtins.projectionMatrix, type: "mat4")
        case "viewMatrix":
            return encodeValue(builtins.viewMatrix, type: "mat4")
        case "normalMatrix":
            return encodeValue(builtins.normalMatrix, type: "mat3")
        case "cameraPosition":
            return encodeValue(builtins.cameraPosition, type: "vec3")
        default:
            return []
        }
    }

    @MainActor
    static func encodeValue(_ value: Any, type: String) -> [UInt8] {
        switch type {
        case "float":
            if let value = value as? CGFloat { return floatBytes(value) }
            if let value = value as? Double { return floatBytes(CGFloat(value)) }
            if let value = value as? Int { return floatBytes(CGFloat(value)) }
        case "int":
            if let value = value as? Int { return intBytes(Int32(clamping: value)) }
            if let value = value as? CGFloat { return intBytes(Int32(value)) }
        case "uint":
            if let value = value as? UInt { return uintBytes(UInt32(clamping: value)) }
            if let value = value as? Int { return uintBytes(UInt32(clamping: value)) }
        case "bool":
            if let value = value as? Bool { return intBytes(value ? 1 : 0) }
            if let value = value as? Int { return intBytes(value == 0 ? 0 : 1) }
        case "vec2", "color":
            if type == "color", let value = value as? Color {
                return float3Bytes(value.r, value.g, value.b)
            }
            if let value = value as? Vector2 {
                return float2Bytes(value.x, value.y)
            }
            if let array = value as? [CGFloat], array.count >= 2 {
                return float2Bytes(array[0], array[1])
            }
        case "vec3":
            if let value = value as? Vector3 { return float3Bytes(value.x, value.y, value.z) }
            if let value = value as? Color { return float3Bytes(value.r, value.g, value.b) }
            if let array = value as? [CGFloat], array.count >= 3 {
                return float3Bytes(array[0], array[1], array[2])
            }
        case "vec4":
            if let value = value as? Vector4 {
                return float4Bytes(value.x, value.y, value.z, value.w)
            }
            if let value = value as? Color {
                return float4Bytes(value.r, value.g, value.b, 1)
            }
            if let array = value as? [CGFloat], array.count >= 4 {
                return float4Bytes(array[0], array[1], array[2], array[3])
            }
        case "mat3":
            if let value = value as? Matrix3, value.elements.count == 9 {
                return mat3Bytes(value.elements)
            }
        case "mat4":
            if let value = value as? Matrix4, value.elements.count == 16 {
                return mat4Bytes(value.elements)
            }
        default:
            break
        }
        if let array = value as? [CGFloat] {
            let elementCount = max(1, getMemoryLengthFromType(type) / 4)
            var result: [UInt8] = []
            result.reserveCapacity(elementCount * 4)
            for index in 0..<elementCount {
                result.append(contentsOf: floatBytes(index < array.count ? array[index] : 0))
            }
            return result
        }
        return []
    }

    private static func floatBytes(_ value: CGFloat) -> [UInt8] {
        let bits = value.floatBitPattern.littleEndian
        return withUnsafeBytes(of: bits) { Array($0) }
    }

    private static func intBytes(_ value: Int32) -> [UInt8] {
        let bits = UInt32(bitPattern: value).littleEndian
        return withUnsafeBytes(of: bits) { Array($0) }
    }

    private static func uintBytes(_ value: UInt32) -> [UInt8] {
        let bits = value.littleEndian
        return withUnsafeBytes(of: bits) { Array($0) }
    }

    private static func float2Bytes(_ x: CGFloat, _ y: CGFloat) -> [UInt8] {
        floatBytes(x) + floatBytes(y)
    }

    private static func float3Bytes(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> [UInt8] {
        floatBytes(x) + floatBytes(y) + floatBytes(z)
    }

    private static func float4Bytes(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat) -> [UInt8] {
        floatBytes(x) + floatBytes(y) + floatBytes(z) + floatBytes(w)
    }

    private static func mat3Bytes(_ elements: [CGFloat]) -> [UInt8] {
        var bytes = [UInt8](repeating: 0, count: 48)
        for column in 0..<3 {
            for row in 0..<3 {
                let destination = column * 16 + row * 4
                let encoded = floatBytes(elements[column * 3 + row])
                bytes.replaceSubrange(destination..<(destination + 4), with: encoded)
            }
        }
        return bytes
    }

    private static func mat4Bytes(_ elements: [CGFloat]) -> [UInt8] {
        var bytes: [UInt8] = []
        bytes.reserveCapacity(64)
        for element in elements {
            bytes.append(contentsOf: floatBytes(element))
        }
        return bytes
    }
}

/// Base node builder that lowers a node graph into Metal Shading Language.
@MainActor
public final class NodeBuilder {
    /// The material being built.
    public var material: Material?
    /// The geometry being rendered, when available.
    public var geometry: BufferGeometry?
    /// The object being rendered, when available.
    public var object: Object3D?
    /// The builder context.
    public var context = WebGLNodeBuilderContext()
    /// The shader stage currently being generated.
    public private(set) var shaderStage: NodeShaderStage = .vertex
    /// The build stage marker.
    public var buildStage: NodeBuildStage = .generate
    /// Compiler diagnostics recorded during generation.
    public private(set) var errors: [NodeError] = []

    private var lines: [String] = []
    private var snippetCache: [SnippetCacheKey: String] = [:]
    private struct SnippetCacheKey: Hashable {
        let node: Int
        let output: String
    }
    private var functionSources: [String] = []
    private var emittedFunctions: [String: String] = [:]
    private var emittedFunctionContext: [String: FunctionContext] = [:]
    private var helperFunctions: Set<String> = []
    private var functionCounter = 0

    private struct FunctionContext {
        var needsUniform: Bool
        var locals: [String]
        var textures: [(name: String, sampler: String)]

        var parameterSuffix: String {
            var parts: [String] = []
            if needsUniform {
                parts.append("constant NodeUniforms &u")
            }
            for name in locals {
                parts.append("\(localType(name)) \(name)")
            }
            for texture in textures {
                parts.append("texture2d<float> \(texture.name)")
                parts.append("sampler \(texture.sampler)")
            }
            return parts.isEmpty ? "" : ", " + parts.joined(separator: ", ")
        }

        var argumentSuffix: String {
            var parts: [String] = []
            if needsUniform {
                parts.append("u")
            }
            parts.append(contentsOf: locals)
            for texture in textures {
                parts.append(texture.name)
                parts.append(texture.sampler)
            }
            return parts.isEmpty ? "" : ", " + parts.joined(separator: ", ")
        }

        private func localType(_ name: String) -> String {
            switch name {
            case "nUv": return "float2"
            case "nColor": return "float4"
            case "frontFacing": return "bool"
            default: return "float3"
            }
        }
    }
    private static let functionLocalNames = [
        "nPositionLocal", "nUv", "nNormalLocal", "nColor",
        "nWorldPosition", "nViewPosition", "nNormalView", "nNormalWorld",
        "frontFacing",
    ]
    private var structSources: [String] = []
    private var structNamesByNode: [ObjectIdentifier: String] = [:]
    private var structCounter = 0
    private var uniformEntries: [UniformEntry] = []
    private var uniformIndexByNode: [ObjectIdentifier: String] = [:]
    private var uniformIndexByBuiltin: [String: String] = [:]
    private var textureEntries: [TextureEntry] = []
    private var textureIndexByNode: [ObjectIdentifier: TextureEntry] = [:]
    private var variableNames: [ObjectIdentifier: String] = [:]
    private var retainedVariableKeys: [VariableRetentionKey] = []
    private var usedVariableNames: Set<String> = []
    private var variableCounter = 0
    private var varyingEntries: [VaryingEntry] = []
    private var varyingIndexByName: [String: Int] = [:]
    private var propertyNames: [String: String] = [:]
    private var propertyTypes: [String: String] = [:]

    // Compute build state.
    var captureHandler: ((Node, String?, NodeBuilder) -> String?)?
    private var storageBufferEntries: [ComputeStorageBufferEntry] = []
    private var storageBufferIndexByAttribute: [ObjectIdentifier: Int] = [:]
    private var storageTextureEntries: [ComputeStorageTextureEntry] = []
    private var storageTextureIndexByKey: [ObjectIdentifier: Int] = [:]
    private var scopedArrayEntries: [ComputeScopedArrayEntry] = []
    private var computeUsesSubgroups = false

    private struct ComputeStorageBufferEntry {
        let node: StorageBufferNode
        let name: String
        let index: Int
    }

    private struct ComputeStorageTextureEntry {
        let node: StorageTextureNode
        let name: String
        let index: Int
        var access: NodeAccess
    }

    private struct ComputeScopedArrayEntry {
        let name: String
        let type: String
        let count: Int
        let isAtomic: Bool
    }

    private struct UniformEntry {
        let name: String
        let type: String
        let node: UniformNode?
        let builtin: String?
    }

    private struct TextureEntry {
        let node: TextureNode
        let name: String
        let samplerName: String
        let index: Int
        var stages: Set<NodeShaderStage>
    }

    private struct VaryingEntry {
        let node: VaryingNode
        let name: String
        let type: String
        var vertexSnippet: String?
    }

    /// Creates a builder for a material and geometry.
    public init(material: Material? = nil, geometry: BufferGeometry? = nil) {
        self.material = material
        self.geometry = geometry
    }

    // MARK: - Type helpers

    /// Returns the MSL spelling of a node type.
    public func mslType(_ type: String) -> String? {
        switch type {
        case "float": return "float"
        case "int": return "int"
        case "uint": return "uint"
        case "bool": return "bool"
        case "vec2": return "float2"
        case "vec3", "color": return "float3"
        case "vec4": return "float4"
        case "ivec2": return "int2"
        case "ivec3": return "int3"
        case "ivec4": return "int4"
        case "uvec2": return "uint2"
        case "uvec3": return "uint3"
        case "uvec4": return "uint4"
        case "bvec2": return "bool2"
        case "bvec3": return "bool3"
        case "bvec4": return "bool4"
        case "mat2": return "float2x2"
        case "mat3": return "float3x3"
        case "mat4": return "float4x4"
        case "void": return "void"
        default: return nil
        }
    }

    nonisolated static func mslMetrics(for type: String) -> (size: Int, alignment: Int) {
        switch type {
        case "float", "int", "uint", "bool":
            return (4, 4)
        case "vec2", "ivec2", "uvec2", "bvec2":
            return (8, 8)
        case "vec3", "ivec3", "uvec3", "bvec3", "color":
            return (16, 16)
        case "vec4", "ivec4", "uvec4", "bvec4":
            return (16, 16)
        case "mat2":
            return (16, 8)
        case "mat3":
            return (48, 16)
        case "mat4":
            return (64, 16)
        default:
            return (4, 4)
        }
    }

    /// Returns the number of components of a type.
    public func getTypeLength(_ type: String) -> Int {
        getLengthFromType(type)
    }

    /// Whether a type is a vector or color.
    public func isVector(_ type: String) -> Bool {
        type == "vec2" || type == "vec3" || type == "vec4" || type == "color"
            || type.hasSuffix("vec2") || type.hasSuffix("vec3") || type.hasSuffix("vec4")
    }

    /// Whether a type is a matrix.
    public func isMatrix(_ type: String) -> Bool {
        type == "mat2" || type == "mat3" || type == "mat4"
    }

    /// Whether a type is a scalar.
    public func isScalar(_ type: String) -> Bool {
        !isVector(type) && !isMatrix(type)
    }

    /// Returns the scalar component type of a type.
    public func getComponentType(_ type: String) -> String {
        componentTypeOf(type)
    }

    /// Returns the vector form of a scalar or vector type.
    public func getVectorType(_ type: String) -> String {
        if type == "bool" { return "bvec2" }
        if type == "int" { return "ivec2" }
        if type == "uint" { return "uvec2" }
        if type.hasSuffix("vec2") || type.hasSuffix("vec3") || type.hasSuffix("vec4") { return type }
        return "vec2"
    }

    /// Promotes a type to a requested component type.
    public func changeComponentType(_ type: String, _ componentType: String) -> String {
        if isScalar(type) { return componentType }
        let suffix = String(type.suffix(4))
        switch componentType {
        case "int": return "ivec" + suffix.replacingOccurrences(of: "vec", with: "")
        case "uint": return "uvec" + suffix.replacingOccurrences(of: "vec", with: "")
        case "bool": return "bvec" + suffix.replacingOccurrences(of: "vec", with: "")
        default: return "vec" + suffix.replacingOccurrences(of: "vec", with: "")
        }
    }

    /// Returns the element type of a vector or scalar type.
    public func getElementType(_ type: String) -> String {
        getComponentType(type)
    }

    private func msl(_ type: String) -> String {
        mslType(type) ?? type
    }

    private func normalized(_ type: String) -> String {
        type == "color" ? "vec3" : type
    }

    /// Formats a snippet from its source type into an output type.
    public func format(_ snippet: String, from: String, to: String?) -> String {
        guard let to, to != "void" else { return snippet }
        if from == to { return snippet }
        if snippet.isEmpty { return generateConst(to) }
        let fromNorm = normalized(from)
        let toNorm = normalized(to)
        if fromNorm == toNorm { return snippet }
        if from == "color" && to == "vec4" {
            return "float4(\(snippet), 1.0f)"
        }
        if fromNorm == "vec4" && toNorm == "vec3" {
            return "(\(snippet)).xyz"
        }
        let fromLength = getTypeLength(fromNorm)
        let toLength = getTypeLength(toNorm)
        let fromScalar = !isVector(fromNorm) && !isMatrix(fromNorm)
        let toScalar = !isVector(toNorm) && !isMatrix(toNorm)
        if toScalar {
            if fromScalar {
                return "\(msl(toNorm))(\(snippet))"
            }
            if isVector(fromNorm) {
                if toNorm == "bool" {
                    return "all(\(snippet))"
                }
                return "\(msl(toNorm))((\(snippet)).x)"
            }
            return snippet
        }
        if fromScalar {
            return "\(msl(toNorm))(\(snippet))"
        }
        if isVector(fromNorm) && isVector(toNorm) {
            if toLength == 1 {
                return "(\(snippet)).x"
            }
            if fromLength == toLength {
                return "\(msl(toNorm))(\(snippet))"
            }
            if toLength < fromLength {
                let swizzle = String(["x", "y", "z", "w"].prefix(toLength).joined())
                let truncated = "(\(snippet)).\(swizzle)"
                if getComponentType(fromNorm) == getComponentType(toNorm) {
                    return truncated
                }
                return "\(msl(toNorm))(\(truncated))"
            }
            if toLength == 4 && fromLength > 1 {
                let componentType = getComponentType(toNorm)
                let vectorType = OperatorNodeVectorType(length: 3, component: componentType)
                let base = format(snippet, from: fromNorm, to: vectorType)
                let appended: String
                switch componentType {
                case "bool": appended = "true"
                case "int": appended = "1"
                case "uint": appended = "1u"
                default: appended = "1.0f"
                }
                return "\(msl(toNorm))(\(base), \(appended))"
            }
            let swizzle = String(["x", "y", "z", "w"].prefix(max(1, fromLength)).joined())
            let base = fromLength == 1 ? snippet : "(\(snippet)).\(swizzle)"
            var components = [base]
            for _ in fromLength..<toLength {
                components.append(zeroLiteral(for: getComponentType(toNorm)))
            }
            return "\(msl(toNorm))(\(components.joined(separator: ", ")))"
        }
        if isMatrix(toNorm) {
            return "\(msl(toNorm))(\(snippet))"
        }
        return snippet
    }

    private func zeroLiteral(for componentType: String) -> String {
        switch componentType {
        case "int": return "0"
        case "uint": return "0u"
        case "bool": return "false"
        default: return "0.0f"
        }
    }

    // MARK: - Literals

    /// Formats a float literal suitable for MSL.
    public func floatLiteral(_ value: CGFloat) -> String {
        if value.isNaN { return "NAN" }
        if value == .infinity { return "INFINITY" }
        if value == -.infinity { return "-INFINITY" }
        var text = String(describing: value)
        if !text.contains(".") && !text.contains("e") && !text.contains("E") {
            text += ".0"
        }
        return text + "f"
    }

    /// Generates a default constant for a type.
    public func generateConst(_ type: String) -> String {
        if let value = getValueFromType(type) {
            return generateConst(type, value)
        }
        return "0.0f"
    }

    /// Generates a typed constant literal.
    public func generateConst(_ type: String, _ value: Any?) -> String {
        let resolved = value ?? getValueFromType(type) ?? CGFloat(0)
        switch type {
        case "float":
            return floatLiteral(CGFloat(truncatingValue: resolved))
        case "int":
            if let value = resolved as? Int { return String(value) }
            if let value = resolved as? CGFloat { return String(Int(value)) }
            return "0"
        case "uint":
            if let value = resolved as? UInt { return "\(value)u" }
            if let value = resolved as? Int { return "\(max(0, value))u" }
            return "0u"
        case "bool":
            if let value = resolved as? Bool { return value ? "true" : "false" }
            if let value = resolved as? Int { return value == 0 ? "false" : "true" }
            return "false"
        case "vec2", "ivec2", "uvec2", "bvec2":
            if let value = resolved as? Vector2 {
                return
                    "\(msl(type))(\(generateConst(getComponentType(type), value.x)), \(generateConst(getComponentType(type), value.y)))"
            }
            if let array = resolved as? [CGFloat], array.count >= 2 {
                return
                    "\(msl(type))(\(generateConst(getComponentType(type), array[0])), \(generateConst(getComponentType(type), array[1])))"
            }
            if type == "vec2" { return "float2(\(floatLiteral(CGFloat(truncatingValue: resolved))))" }
            return "\(msl(type))(\(generateConst(getComponentType(type), resolved)))"
        case "vec3", "ivec3", "uvec3", "bvec3", "color":
            if let value = resolved as? Vector3 {
                return "\(msl(type))(\(floatLiteral(value.x)), \(floatLiteral(value.y)), \(floatLiteral(value.z)))"
            }
            if let value = resolved as? Color {
                return "float3(\(floatLiteral(value.r)), \(floatLiteral(value.g)), \(floatLiteral(value.b)))"
            }
            if let array = resolved as? [CGFloat], array.count >= 3 {
                return
                    "\(msl(type))(\(generateConst(getComponentType(type), array[0])), \(generateConst(getComponentType(type), array[1])), \(generateConst(getComponentType(type), array[2])))"
            }
            if type == "color" || type == "vec3" {
                return "float3(\(floatLiteral(CGFloat(truncatingValue: resolved))))"
            }
            return "\(msl(type))(\(generateConst(getComponentType(type), resolved)))"
        case "vec4", "ivec4", "uvec4", "bvec4":
            if let value = resolved as? Vector4 {
                return
                    "\(msl(type))(\(generateConst(getComponentType(type), value.x)), \(generateConst(getComponentType(type), value.y)), \(generateConst(getComponentType(type), value.z)), \(generateConst(getComponentType(type), value.w)))"
            }
            if let value = resolved as? Color {
                return "float4(\(floatLiteral(value.r)), \(floatLiteral(value.g)), \(floatLiteral(value.b)), 1.0f)"
            }
            if let array = resolved as? [CGFloat], array.count >= 4 {
                return
                    "\(msl(type))(\(generateConst(getComponentType(type), array[0])), \(generateConst(getComponentType(type), array[1])), \(generateConst(getComponentType(type), array[2])), \(generateConst(getComponentType(type), array[3])))"
            }
            if type == "vec4" {
                return "float4(\(floatLiteral(CGFloat(truncatingValue: resolved))))"
            }
            return "\(msl(type))(\(generateConst(getComponentType(type), resolved)))"
        case "mat3":
            if let value = resolved as? Matrix3 {
                let e = value.elements
                let columns = (0..<3).map { column in
                    "float3(\(floatLiteral(e[column * 3])), \(floatLiteral(e[column * 3 + 1])), \(floatLiteral(e[column * 3 + 2])))"
                }
                return "float3x3(\(columns.joined(separator: ", ")))"
            }
            return "float3x3(1.0f)"
        case "mat4":
            if let value = resolved as? Matrix4 {
                let e = value.elements
                let columns = (0..<4).map { column in
                    "float4(\(floatLiteral(e[column * 4])), \(floatLiteral(e[column * 4 + 1])), \(floatLiteral(e[column * 4 + 2])), \(floatLiteral(e[column * 4 + 3])))"
                }
                return "float4x4(\(columns.joined(separator: ", ")))"
            }
            return "float4x4(1.0f)"
        case "mat2":
            if let value = resolved as? Matrix2 {
                let e = value.elements
                let columns = (0..<2).map { column in
                    "float2(\(floatLiteral(e[column * 2])), \(floatLiteral(e[column * 2 + 1])))"
                }
                return "float2x2(\(columns.joined(separator: ", ")))"
            }
            return "float2x2(1.0f)"
        default:
            return "0.0f"
        }
    }

    // MARK: - Diagnostics and code emission

    /// Records a compiler diagnostic.
    public func recordError(_ message: String) {
        errors.append(NodeError(message))
    }

    /// Appends a statement line to the current function body.
    public func addLine(_ code: String) {
        lines.append(code)
    }

    /// Returns the current statement lines.
    public var codeLines: [String] { lines }

    // MARK: - Uniforms, attributes, textures

    /// Checks whether the geometry provides a named attribute.
    public func hasGeometryAttribute(_ name: String) -> Bool {
        guard let geometry else { return false }
        return geometry.attributes[name] != nil
    }

    /// Whether the vertex input includes a color attribute.
    public var hasColorAttribute: Bool {
        hasGeometryAttribute("color")
    }

    /// Registers a built-in uniform field and returns its access snippet.
    public func builtinUniform(_ name: String, type: String) -> String {
        if let existing = uniformIndexByBuiltin[name] {
            return "u.\(existing)"
        }
        let fieldName = name
        uniformIndexByBuiltin[name] = fieldName
        uniformEntries.append(UniformEntry(name: fieldName, type: type, node: nil, builtin: name))
        return "u.\(fieldName)"
    }

    /// Registers a uniform node and returns its field name.
    public func registerUniform(_ node: UniformNode) -> String {
        let key = ObjectIdentifier(node)
        if let existing = uniformIndexByNode[key] {
            return existing
        }
        let type = node.getNodeType(self)
        var base = node.name.isEmpty ? "nodeUniform\(uniformEntries.count)" : node.name
        base = sanitizeIdentifier(base)
        var fieldName = base
        var suffix = 1
        while uniformEntries.contains(where: { $0.name == fieldName }) {
            fieldName = "\(base)\(suffix)"
            suffix += 1
        }
        uniformIndexByNode[key] = fieldName
        uniformEntries.append(UniformEntry(name: fieldName, type: type, node: node, builtin: nil))
        return fieldName
    }

    /// Registers a texture node and returns its binding names and index.
    func registerTexture(_ node: TextureNode) -> (texture: String, sampler: String, index: Int) {
        let key = ObjectIdentifier(node)
        if var existing = textureIndexByNode[key] {
            existing.stages.insert(shaderStage)
            if let index = textureEntries.firstIndex(where: { ObjectIdentifier($0.node) == key }) {
                textureEntries[index].stages.insert(shaderStage)
            }
            textureIndexByNode[key] = existing
            return (existing.name, existing.samplerName, existing.index)
        }
        let index = textureEntries.count
        let entry = TextureEntry(
            node: node,
            name: "nodeTexture\(index)",
            samplerName: "nodeSampler\(index)",
            index: index,
            stages: [shaderStage],
        )
        textureEntries.append(entry)
        textureIndexByNode[key] = entry
        return (entry.name, entry.samplerName, entry.index)
    }

    /// Returns the attribute snippet for a named vertex attribute in the current stage.
    public func attributeSnippet(_ name: String, type: String) -> String {
        if shaderStage == .vertex {
            switch name {
            case "position":
                return format("in.position", from: "vec3", to: type)
            case "normal":
                return format("in.normal", from: "vec3", to: type)
            case "uv":
                return format("in.uv", from: "vec2", to: type)
            case "color":
                if hasColorAttribute {
                    return format("in.color", from: "vec4", to: type)
                }
                recordError("AttributeNode: vertex attribute \"color\" is not available on the geometry.")
                return generateConst(type)
            default:
                recordError("AttributeNode: vertex attribute \"\(name)\" is not supported.")
                return generateConst(type)
            }
        }
        switch name {
        case "position":
            return format("in.vLocalPosition", from: "vec3", to: type)
        case "normal":
            return format("in.vNormalLocal", from: "vec3", to: type)
        case "uv":
            return format("in.vUv", from: "vec2", to: type)
        case "color":
            return format("in.vColor", from: "vec4", to: type)
        default:
            recordError("AttributeNode: vertex attribute \"\(name)\" is not supported in the fragment stage.")
            return generateConst(type)
        }
    }

    /// Returns a sanitized identifier.
    public func sanitizeIdentifier(_ name: String) -> String {
        var result = ""
        for (index, scalar) in name.unicodeScalars.enumerated() {
            let valid =
                (scalar.value >= 48 && scalar.value <= 57)
                || (scalar.value >= 65 && scalar.value <= 90)
                || (scalar.value >= 97 && scalar.value <= 122)
                || scalar == "_"
            if valid {
                if index == 0 && scalar.value >= 48 && scalar.value <= 57 {
                    result.append("_")
                }
                result.append(Character(scalar))
            } else {
                result.append("_")
            }
        }
        let trimmed = result.trimmingCharacters(in: CharacterSet(charactersIn: "_"))
        return trimmed.isEmpty ? "nodeValue" : result
    }

    // MARK: - Variables

    /// Declares a variable once per generated scope and returns its name.
    public func declareVariable(
        key: ObjectIdentifier,
        suggestedName: String?,
        type: String,
        readOnly: Bool,
        initial: String,
    ) -> String {
        if let existing = variableNames[key] {
            return existing
        }
        var name = suggestedName.map(sanitizeIdentifier) ?? "nodeVar\(variableCounter)"
        if suggestedName == nil || usedVariableNames.contains(name) {
            name = "nodeVar\(variableCounter)"
            variableCounter += 1
        }
        while usedVariableNames.contains(name) {
            name = "nodeVar\(variableCounter)"
            variableCounter += 1
        }
        usedVariableNames.insert(name)
        variableNames[key] = name
        let prefix = readOnly ? "const " : ""
        lines.append("\(prefix)\(msl(type)) \(name) = \(initial);")
        return name
    }

    /// Declares a temporary variable whose identity outlives the caller.
    ///
    /// The builder retains an internal key object so transient nodes cannot reuse an
    /// object identifier and collide with an earlier declaration.
    public func declareTransientVariable(
        suggestedName: String?,
        type: String,
        readOnly: Bool,
        initial: String,
    ) -> String {
        let owner = VariableRetentionKey()
        retainedVariableKeys.append(owner)
        return declareVariable(
            key: ObjectIdentifier(owner),
            suggestedName: suggestedName,
            type: type,
            readOnly: readOnly,
            initial: initial,
        )
    }

    /// Returns a stable property name for a named property.
    public func propertyName(_ name: String, type: String) -> String {
        if let existing = propertyNames[name] { return existing }
        var identifier = sanitizeIdentifier(name)
        if usedVariableNames.contains(identifier) {
            identifier = "\(identifier)Var"
        }
        usedVariableNames.insert(identifier)
        propertyNames[name] = identifier
        propertyTypes[name] = type
        lines.append("\(msl(type)) \(identifier) = \(generateConst(type));")
        return identifier
    }

    // MARK: - Varyings

    /// Reserves a custom varying for interpolation between stages.
    func reserveVarying(_ node: VaryingNode) {
        let type = node.getNodeType(self)
        var name = node.name.isEmpty ? "nodeVarying\(varyingEntries.count)" : node.name
        name = sanitizeIdentifier(name)
        if let index = varyingIndexByName[name], ObjectIdentifier(varyingEntries[index].node) == ObjectIdentifier(node)
        {
            return
        }
        if varyingIndexByName[name] == nil {
            varyingIndexByName[name] = varyingEntries.count
            varyingEntries.append(VaryingEntry(node: node, name: name, type: type, vertexSnippet: nil))
        }
    }

    /// Records a vertex-stage varying value.
    func setVaryingSnippet(for node: VaryingNode, snippet: String) {
        reserveVarying(node)
        let name = varyingName(for: node)
        if let index = varyingIndexByName[name] {
            varyingEntries[index].vertexSnippet = snippet
        }
    }

    /// Returns the varying name for a node.
    func varyingName(for node: VaryingNode) -> String {
        for entry in varyingEntries where ObjectIdentifier(entry.node) == ObjectIdentifier(node) {
            return entry.name
        }
        reserveVarying(node)
        for entry in varyingEntries where ObjectIdentifier(entry.node) == ObjectIdentifier(node) {
            return entry.name
        }
        return node.name.isEmpty ? "nodeVarying\(varyingEntries.count)" : sanitizeIdentifier(node.name)
    }

    /// Returns the type for a custom varying.
    func varyingType(for node: VaryingNode) -> String {
        reserveVarying(node)
        for entry in varyingEntries where ObjectIdentifier(entry.node) == ObjectIdentifier(node) {
            return entry.type
        }
        return node.getNodeType(self)
    }

    // MARK: - Programs

    /// Builds the shader program for a node material.
    func buildProgram(for material: NodeMaterial) -> NodeShaderProgram {
        if self.material == nil {
            self.material = material
        }
        registerBuiltins()

        // Reset per-program state.
        functionSources.removeAll()
        emittedFunctions.removeAll()
        emittedFunctionContext.removeAll()
        helperFunctions.removeAll()
        structSources.removeAll()
        structNamesByNode.removeAll()
        structCounter = 0
        textureEntries.removeAll()
        textureIndexByNode.removeAll()
        varyingEntries.removeAll()
        varyingIndexByName.removeAll()
        propertyNames.removeAll()
        propertyTypes.removeAll()
        usedVariableNames.removeAll()
        variableCounter = 0
        errors.removeAll()

        let builtins: [(String, String)] = [
            ("modelMatrix", "mat4"),
            ("modelViewMatrix", "mat4"),
            ("projectionMatrix", "mat4"),
            ("viewMatrix", "mat4"),
            ("normalMatrix", "mat3"),
            ("cameraPosition", "vec3"),
        ]
        for (name, type) in builtins {
            _ = builtinUniform(name, type: type)
        }

        // Discover custom varyings needed by the fragment graph.
        var roots: [Node] = []
        if let vertexNode = material.vertexNode { roots.append(vertexNode) }
        if let positionNode = material.positionNode { roots.append(positionNode) }
        if let colorNode = material.colorNode { roots.append(colorNode) }
        if let opacityNode = material.opacityNode { roots.append(opacityNode) }
        if let fragmentNode = material.fragmentNode { roots.append(fragmentNode) }
        if let normalNode = material.normalNode { roots.append(normalNode) }
        for root in roots {
            root.traverse { node in
                if let varying = node as? VaryingNode {
                    self.reserveVarying(varying)
                }
            }
        }

        // Vertex stage.
        shaderStage = .vertex
        var vertexLines: [String] = []
        lines = []
        variableNames.removeAll()
        snippetCache.removeAll()

        var clipSnippet = "(u.projectionMatrix * u.modelViewMatrix * float4(nPositionLocal, 1.0f))"
        if let vertexNode = material.vertexNode {
            clipSnippet = build(vertexNode, "vec4")
        } else if let positionNode = material.positionNode {
            let positionSnippet = build(positionNode, "vec3")
            if positionSnippet != "nPositionLocal" {
                lines.append("nPositionLocal = \(positionSnippet);")
                lines.append("nWorldPosition4 = u.modelMatrix * float4(nPositionLocal, 1.0f);")
                lines.append("nWorldPosition = nWorldPosition4.xyz;")
                lines.append("nViewPosition = (u.viewMatrix * nWorldPosition4).xyz;")
                lines.append("nNormalView = normalize(u.normalMatrix * nNormalLocal);")
                lines.append("nNormalWorld = normalize(transpose(nViewRotation) * nNormalView);")
            }
        }

        // Ensure every reserved varying has a vertex-stage value.
        for entry in varyingEntries where entry.vertexSnippet == nil {
            let snippet = build(entry.node.node, entry.type)
            setVaryingSnippet(for: entry.node, snippet: snippet)
        }

        let vertexEpilogue = vertexEpilogueLines()
        vertexLines = lines
        lines = []
        variableNames.removeAll()
        snippetCache.removeAll()

        // Fragment stage.
        shaderStage = .fragment
        let fragmentSnippet = material.generateFragment(builder: self)
        let fragmentLines = lines
        lines = []

        let uniformLayout = NodeUniformLayout(types: uniformEntries.map { ($0.name, $0.type) })
        let bindings: [NodeUniformBinding] = uniformEntries.enumerated().map { index, entry in
            let field = uniformLayout.fields[index]
            return NodeUniformBinding(
                name: entry.name,
                type: entry.type,
                offset: field.offset,
                size: field.size,
                node: entry.node,
                builtinName: entry.builtin,
            )
        }
        let textureBindings: [NodeTextureBinding] = textureEntries.map { entry in
            NodeTextureBinding(
                name: entry.name,
                samplerName: entry.samplerName,
                index: entry.index,
                node: entry.node,
                stages: entry.stages,
            )
        }

        let vertexFunction = "nodeMaterialVertex"
        let fragmentFunction = "nodeMaterialFragment"
        let vertexParamTextures =
            textureEntries
            .filter { $0.stages.contains(.vertex) }
            .map {
                ",\n        texture2d<float> \($0.name) [[texture(\($0.index))]],\n        sampler \($0.samplerName) [[sampler(\($0.index))]]"
            }
            .joined()
        let fragmentParamTextures =
            textureEntries
            .filter { $0.stages.contains(.fragment) }
            .map {
                ",\n        texture2d<float> \($0.name) [[texture(\($0.index))]],\n        sampler \($0.samplerName) [[sampler(\($0.index))]]"
            }
            .joined()

        var source = ""
        source += "using namespace metal;\n\n"
        source += uniformStructSource(layout: uniformLayout)
        if !structSources.isEmpty {
            source += "\n" + structSources.joined(separator: "\n")
        }
        if !functionSources.isEmpty {
            source += "\n" + functionSources.joined(separator: "\n")
        }
        source += "\n" + vertexInputStructSource()
        source += "\n" + varyingStructSource()
        source += "\n"
        source += "vertex NodeMaterialVaryings \(vertexFunction)(\n"
        source += "    NodeVertexInput in [[stage_in]],\n"
        source += "    constant NodeUniforms &u [[buffer(0)]]"
        source += vertexParamTextures
        source += "\n) {\n"
        source += vertexPrologue()
        for line in vertexLines {
            source += "    \(line)\n"
        }
        for line in vertexEpilogue {
            source += "    \(line)\n"
        }
        source += "    out.position = \(clipSnippet);\n"
        source += "    return out;\n"
        source += "}\n\n"
        source += "fragment float4 \(fragmentFunction)(\n"
        source += "    NodeMaterialVaryings in [[stage_in]],\n"
        source += "    constant NodeUniforms &u [[buffer(0)]],\n"
        source += "    bool frontFacing [[front_facing]]"
        source += fragmentParamTextures
        source += "\n) {\n"
        source += fragmentPrologue()
        for line in fragmentLines {
            source += "    \(line)\n"
        }
        source += "    return \(fragmentSnippet);\n"
        source += "}\n"

        return NodeShaderProgram(
            source: source,
            vertexFunction: vertexFunction,
            fragmentFunction: fragmentFunction,
            uniforms: bindings,
            uniformLayout: uniformLayout,
            textures: textureBindings,
            usesColorAttribute: hasColorAttribute,
            errors: errors,
        )
    }

    private func registerBuiltins() {
        // Built-ins are registered at the start of each program build.
    }

    /// Registers a generated struct definition and returns its type name.
    func registerStruct(
        key: ObjectIdentifier?,
        suggestedName: String?,
        fields: [(name: String, type: String)],
    ) -> String {
        if let key, let existing = structNamesByNode[key] {
            return existing
        }
        var name = suggestedName.map(sanitizeIdentifier) ?? "NodeStruct\(structCounter)"
        if suggestedName == nil
            || structSources.contains(where: { $0.hasPrefix("struct \(name) ") || $0.hasPrefix("struct \(name) {") })
        {
            name = "NodeStruct\(structCounter)"
            structCounter += 1
        }
        while structSources.contains(where: { $0.hasPrefix("struct \(name) {") }) {
            name = "NodeStruct\(structCounter)"
            structCounter += 1
        }
        var source = "struct \(name) {\n"
        for field in fields {
            source += "    \(msl(field.type)) \(field.name);\n"
        }
        source += "};"
        structSources.append(source)
        if let key {
            structNamesByNode[key] = name
        }
        return name
    }

    private func uniformStructSource(layout: NodeUniformLayout) -> String {
        var text = "struct NodeUniforms {\n"
        for field in layout.fields {
            let type = field.type == "bool" ? "int" : msl(field.type)
            text += "    \(type) \(field.name);\n"
        }
        text += "};\n"
        return text
    }

    private func vertexInputStructSource() -> String {
        var text = "struct NodeVertexInput {\n"
        text += "    float3 position [[attribute(0)]];\n"
        text += "    float2 uv [[attribute(1)]];\n"
        text += "    float3 normal [[attribute(3)]];\n"
        if hasColorAttribute {
            text += "    float4 color [[attribute(2)]];\n"
        }
        text += "};\n"
        return text
    }

    private func varyingStructSource() -> String {
        var text = "struct NodeMaterialVaryings {\n"
        text += "    float4 position [[position]];\n"
        text += "    float3 vLocalPosition;\n"
        text += "    float2 vUv;\n"
        text += "    float3 vNormalLocal;\n"
        text += "    float4 vColor;\n"
        text += "    float3 vWorldPosition;\n"
        text += "    float3 vViewPosition;\n"
        text += "    float3 vNormalView;\n"
        text += "    float3 vNormalWorld;\n"
        for entry in varyingEntries {
            text += "    \(msl(entry.type)) \(entry.name);\n"
        }
        text += "};\n"
        return text
    }

    private func vertexPrologue() -> String {
        var text = "    float3 nPositionLocal = in.position;\n"
        text += "    float2 nUv = in.uv;\n"
        text += "    float3 nNormalLocal = normalize(in.normal);\n"
        text +=
            hasColorAttribute
            ? "    float4 nColor = in.color;\n"
            : "    float4 nColor = float4(1.0f);\n"
        text += "    float4 nWorldPosition4 = u.modelMatrix * float4(nPositionLocal, 1.0f);\n"
        text += "    float3 nWorldPosition = nWorldPosition4.xyz;\n"
        text += "    float3 nViewPosition = (u.viewMatrix * nWorldPosition4).xyz;\n"
        text += "    float3 nNormalView = normalize(u.normalMatrix * nNormalLocal);\n"
        text +=
            "    float3x3 nViewRotation = float3x3(u.viewMatrix[0].xyz, u.viewMatrix[1].xyz, u.viewMatrix[2].xyz);\n"
        text += "    float3 nNormalWorld = normalize(transpose(nViewRotation) * nNormalView);\n"
        return text
    }

    private func fragmentPrologue() -> String {
        var text = "    float3 nPositionLocal = in.vLocalPosition;\n"
        text += "    float2 nUv = in.vUv;\n"
        text += "    float3 nNormalLocal = in.vNormalLocal;\n"
        text += "    float4 nColor = in.vColor;\n"
        text += "    float3 nWorldPosition = in.vWorldPosition;\n"
        text += "    float3 nViewPosition = in.vViewPosition;\n"
        text += "    float3 nNormalView = in.vNormalView;\n"
        text += "    float3 nNormalWorld = in.vNormalWorld;\n"
        return text
    }

    private func vertexEpilogueLines() -> [String] {
        var result: [String] = []
        result.append("nWorldPosition4 = u.modelMatrix * float4(nPositionLocal, 1.0f);")
        result.append("nWorldPosition = nWorldPosition4.xyz;")
        result.append("nViewPosition = (u.viewMatrix * nWorldPosition4).xyz;")
        result.append("nNormalView = normalize(u.normalMatrix * nNormalLocal);")
        result.append("nNormalWorld = normalize(transpose(nViewRotation) * nNormalView);")
        result.append("NodeMaterialVaryings out;")
        result.append("out.vLocalPosition = nPositionLocal;")
        result.append("out.vUv = nUv;")
        result.append("out.vNormalLocal = nNormalLocal;")
        result.append("out.vColor = nColor;")
        result.append("out.vWorldPosition = nWorldPosition;")
        result.append("out.vViewPosition = nViewPosition;")
        result.append("out.vNormalView = nNormalView;")
        result.append("out.vNormalWorld = nNormalWorld;")
        for entry in varyingEntries {
            if let snippet = entry.vertexSnippet {
                result.append("out.\(entry.name) = \(snippet);")
            }
        }
        return result
    }

    /// Builds a node snippet for the current stage.
    public func build(_ node: Node, _ outputType: String? = nil) -> String {
        if let captureHandler, let handled = captureHandler(node, outputType, self) {
            return handled
        }
        return node.build(self, outputType)
    }

    /// Registers a storage buffer node and returns its binding name and index.
    func registerStorageBuffer(_ node: StorageBufferNode) -> (name: String, index: Int) {
        let key = ObjectIdentifier(node.value)
        if let index = storageBufferIndexByAttribute[key] {
            return (storageBufferEntries[index].name, index)
        }
        let index = storageBufferEntries.count
        let name = "nodeStorage\(index)"
        storageBufferEntries.append(ComputeStorageBufferEntry(node: node, name: name, index: index))
        storageBufferIndexByAttribute[key] = index
        return (name, index)
    }

    /// Registers a storage texture node and returns its binding name and index.
    func registerStorageTexture(_ node: StorageTextureNode) -> (name: String, index: Int, access: String) {
        let key = node.texture.map { ObjectIdentifier($0) } ?? ObjectIdentifier(node)
        if let index = storageTextureIndexByKey[key] {
            let merged = Self.mergeAccess(storageTextureEntries[index].access, node.access)
            storageTextureEntries[index].access = merged
            return (
                storageTextureEntries[index].name,
                index,
                Self.mslAccess(merged),
            )
        }
        let index = storageTextureEntries.count
        let name = "nodeStorageTexture\(index)"
        storageTextureEntries.append(
            ComputeStorageTextureEntry(node: node, name: name, index: index, access: node.access)
        )
        storageTextureIndexByKey[key] = index
        return (name, index, Self.mslAccess(node.access))
    }

    private static func mergeAccess(_ a: NodeAccess, _ b: NodeAccess) -> NodeAccess {
        if a == .readWrite || b == .readWrite { return .readWrite }
        if a != b { return .readWrite }
        return a
    }

    private static func mslAccess(_ access: NodeAccess) -> String {
        switch access {
        case .readOnly: return "read"
        case .writeOnly: return "write"
        case .readWrite: return "read_write"
        }
    }

    /// Registers a workgroup-scoped array and returns its name.
    func getScopedArray(
        name: String,
        scope: String,
        bufferType: String,
        bufferCount: Int,
        isAtomic: Bool,
    ) -> String {
        if !scopedArrayEntries.contains(where: { $0.name == name }) {
            scopedArrayEntries.append(
                ComputeScopedArrayEntry(
                    name: name,
                    type: bufferType,
                    count: max(1, bufferCount),
                    isAtomic: isAtomic,
                )
            )
        }
        return name
    }

    /// Marks the compute program as using subgroup operations.
    func markSubgroupsUsed() {
        computeUsesSubgroups = true
    }

    /// Builds a Metal compute program for a compute node.
    func buildComputeProgram(for computeNode: ComputeNode) -> NodeComputeProgram {
        storageBufferEntries.removeAll()
        storageBufferIndexByAttribute.removeAll()
        storageTextureEntries.removeAll()
        storageTextureIndexByKey.removeAll()
        scopedArrayEntries.removeAll()
        computeUsesSubgroups = false
        errors.removeAll()
        lines = []
        snippetCache.removeAll()
        variableNames.removeAll()
        usedVariableNames.removeAll()
        variableCounter = 0
        uniformEntries.removeAll()
        uniformIndexByNode.removeAll()
        uniformIndexByBuiltin.removeAll()
        textureEntries.removeAll()
        textureIndexByNode.removeAll()
        functionSources.removeAll()
        emittedFunctions.removeAll()
        emittedFunctionContext.removeAll()
        helperFunctions.removeAll()
        structSources.removeAll()
        structNamesByNode.removeAll()
        structCounter = 0
        functionCounter = 0
        shaderStage = .compute

        let root = computeNode.computeNode
        if let call = root as? FunctionCallNode {
            let function = call.functionNode
            if function.inputs.isEmpty, call.arguments.isEmpty, let body = function.bodyBuilder {
                let result = body([], self)
                if result.getNodeType(self) != "void" {
                    _ = build(result, "void")
                }
            } else {
                let snippet = build(call, "void")
                if !snippet.isEmpty {
                    lines.append("\(snippet);")
                }
            }
        } else if let function = root as? FunctionNode {
            if function.inputs.isEmpty, let body = function.bodyBuilder {
                let result = body([], self)
                if result.getNodeType(self) != "void" {
                    _ = build(result, "void")
                }
            } else {
                let snippet = build(function, "void")
                if !snippet.isEmpty {
                    lines.append("\(snippet);")
                }
            }
        } else {
            let snippet = build(root, "void")
            if !snippet.isEmpty, lines.isEmpty {
                lines.append("\(snippet);")
            }
        }

        let uniformLayout = NodeUniformLayout(types: uniformEntries.map { ($0.name, $0.type) })
        let uniformBindings: [NodeUniformBinding] = uniformEntries.enumerated().map { index, entry in
            let field = uniformLayout.fields[index]
            return NodeUniformBinding(
                name: entry.name,
                type: entry.type,
                offset: field.offset,
                size: field.size,
                node: entry.node,
                builtinName: entry.builtin,
            )
        }
        let storageBuffers: [NodeComputeStorageBufferBinding] = storageBufferEntries.map { entry in
            NodeComputeStorageBufferBinding(
                name: entry.name,
                index: entry.index,
                node: entry.node,
                elementType: entry.node.bufferType,
                isAtomic: entry.node.isAtomic,
            )
        }
        let storageTextures: [NodeComputeStorageTextureBinding] = storageTextureEntries.map { entry in
            NodeComputeStorageTextureBinding(
                name: entry.name,
                index: entry.index,
                node: entry.node,
                access: Self.mslAccess(entry.access),
            )
        }

        var source = ""
        source += "#include <metal_stdlib>\n"
        source += "using namespace metal;\n\n"
        if !uniformEntries.isEmpty {
            source += uniformStructSource(layout: uniformLayout)
            source += "\n"
        }
        if !structSources.isEmpty {
            source += structSources.joined(separator: "\n")
            source += "\n"
        }
        if !functionSources.isEmpty {
            source += functionSources.joined(separator: "\n")
            source += "\n"
        }

        let functionName = "nodeComputeKernel"
        var parameters: [String] = []
        parameters.append("uint3 nodeGlobalId [[thread_position_in_grid]]")
        parameters.append("uint3 nodeLocalId [[thread_position_in_threadgroup]]")
        parameters.append("uint3 nodeWorkgroupId [[threadgroup_position_in_grid]]")
        parameters.append("uint3 nodeNumWorkgroups [[threadgroups_per_grid]]")
        parameters.append("uint nodeInvocationLocalIndex [[thread_index_in_threadgroup]]")
        parameters.append("uint nodeSubgroupSize [[threads_per_simdgroup]]")
        parameters.append("uint nodeInvocationSubgroupIndex [[thread_index_in_simdgroup]]")
        parameters.append("uint nodeSubgroupIndex [[simdgroup_index_in_threadgroup]]")
        for entry in storageBufferEntries {
            let baseType = msl(entry.node.bufferType)
            let elementType: String
            if entry.node.isAtomic {
                if entry.node.bufferType == "int" {
                    elementType = "atomic_int"
                } else if entry.node.bufferType == "uint" {
                    elementType = "atomic_uint"
                } else {
                    elementType = baseType
                    recordError("StorageBufferNode: atomic buffers support int and uint only.")
                }
            } else {
                elementType = baseType
            }
            parameters.append("device \(elementType) *\(entry.name) [[buffer(\(entry.index))]]")
        }
        for entry in storageTextureEntries {
            parameters.append(
                "texture2d<float, access::\(Self.mslAccess(entry.access))> \(entry.name) [[texture(\(entry.index))]]"
            )
        }
        if !uniformEntries.isEmpty {
            parameters.append("constant NodeUniforms &u [[buffer(\(storageBufferEntries.count))]]")
        }

        source += "kernel void \(functionName)(\n"
        source += parameters.map { "    \($0)" }.joined(separator: ",\n")
        source += "\n) {\n"

        let wg = computeNode.workgroupSize
        let localCount = wg[0] * wg[1] * wg[2]
        source += "    uint nodeInstanceIndex = nodeGlobalId.x\n"
        source += "        + nodeGlobalId.y * (\(wg[0])u * nodeNumWorkgroups.x)\n"
        source += "        + nodeGlobalId.z * (\(wg[0])u * nodeNumWorkgroups.x) * (\(wg[1])u * nodeNumWorkgroups.y);\n"
        if let count = computeNode.count {
            source += "    if (nodeInstanceIndex >= \(max(0, count))u) { return; }\n"
        }
        if !scopedArrayEntries.isEmpty {
            for entry in scopedArrayEntries {
                let elementType = entry.isAtomic ? "atomic_\(msl(entry.type))" : msl(entry.type)
                source += "    threadgroup \(elementType) \(entry.name)[\(entry.count)];\n"
            }
            for (index, entry) in scopedArrayEntries.enumerated() {
                let zero = entry.isAtomic ? (entry.type == "int" ? "0" : "0u") : generateConst(entry.type)
                source +=
                    "    for (uint nodeInit\(index) = nodeInvocationLocalIndex; nodeInit\(index) < \(entry.count)u; nodeInit\(index) += \(localCount)u) {\n"
                if entry.isAtomic {
                    source +=
                        "        atomic_store_explicit(&\(entry.name)[nodeInit\(index)], \(zero), memory_order_relaxed);\n"
                } else {
                    source += "        \(entry.name)[nodeInit\(index)] = \(zero);\n"
                }
                source += "    }\n"
            }
            source += "    threadgroup_barrier(mem_flags::mem_threadgroup);\n"
        }
        for line in lines {
            source += "    \(line)\n"
        }
        source += "}\n"

        return NodeComputeProgram(
            source: source,
            functionName: functionName,
            workgroupSize: wg,
            dispatchSize: computeNode.dispatchWorkgroups,
            count: computeNode.count,
            storageBuffers: storageBuffers,
            storageTextures: storageTextures,
            uniforms: uniformBindings,
            uniformLayout: uniformLayout,
            errors: errors,
            usesSubgroups: computeUsesSubgroups,
        )
    }

    func cachedSnippet(_ node: Node, output: String?) -> String? {
        snippetCache[SnippetCacheKey(node: node.id, output: output ?? "")]
    }

    func cacheSnippet(_ node: Node, output: String?, _ snippet: String) {
        snippetCache[SnippetCacheKey(node: node.id, output: output ?? "")] = snippet
    }

    // MARK: - Functions

    /// Registers and returns the MSL helper name for a matrix inverse type.
    func inverseFunction(for type: String) -> String? {
        let name: String
        let source: String
        switch type {
        case "mat2":
            name = "nodeInverseMat2"
            source = """
                float2x2 nodeInverseMat2(float2x2 m) {
                    float det = m[0][0] * m[1][1] - m[0][1] * m[1][0];
                    return float2x2(m[1][1], -m[0][1], -m[1][0], m[0][0]) * (1.0f / det);
                }
                """
        case "mat3":
            name = "nodeInverseMat3"
            source = """
                float3x3 nodeInverseMat3(float3x3 m) {
                    float a00 = m[0][0]; float a01 = m[0][1]; float a02 = m[0][2];
                    float a10 = m[1][0]; float a11 = m[1][1]; float a12 = m[1][2];
                    float a20 = m[2][0]; float a21 = m[2][1]; float a22 = m[2][2];
                    float b01 = a22 * a11 - a12 * a21;
                    float b11 = -a22 * a10 + a12 * a20;
                    float b21 = a21 * a10 - a11 * a20;
                    float det = a00 * b01 + a01 * b11 + a02 * b21;
                    return float3x3(
                        b01, (-a22 * a01 + a02 * a21), (a12 * a01 - a02 * a11),
                        b11, (a22 * a00 - a02 * a20), (-a12 * a00 + a02 * a10),
                        b21, (-a21 * a00 + a01 * a20), (a11 * a00 - a01 * a10)
                    ) * (1.0f / det);
                }
                """
        case "mat4":
            name = "nodeInverseMat4"
            source = """
                float4x4 nodeInverseMat4(float4x4 m) {
                    float a00 = m[0][0]; float a01 = m[0][1]; float a02 = m[0][2]; float a03 = m[0][3];
                    float a10 = m[1][0]; float a11 = m[1][1]; float a12 = m[1][2]; float a13 = m[1][3];
                    float a20 = m[2][0]; float a21 = m[2][1]; float a22 = m[2][2]; float a23 = m[2][3];
                    float a30 = m[3][0]; float a31 = m[3][1]; float a32 = m[3][2]; float a33 = m[3][3];
                    float b00 = a00 * a11 - a01 * a10;
                    float b01 = a00 * a12 - a02 * a10;
                    float b02 = a00 * a13 - a03 * a10;
                    float b03 = a01 * a12 - a02 * a11;
                    float b04 = a01 * a13 - a03 * a11;
                    float b05 = a02 * a13 - a03 * a12;
                    float b06 = a20 * a31 - a21 * a30;
                    float b07 = a20 * a32 - a22 * a30;
                    float b08 = a20 * a33 - a23 * a30;
                    float b09 = a21 * a32 - a22 * a31;
                    float b10 = a21 * a33 - a23 * a31;
                    float b11 = a22 * a33 - a23 * a32;
                    float det = b00 * b11 - b01 * b10 + b02 * b09 + b03 * b08 - b04 * b07 + b05 * b06;
                    return float4x4(
                        a11 * b11 - a12 * b10 + a13 * b09,
                        a02 * b10 - a01 * b11 - a03 * b09,
                        a31 * b05 - a32 * b04 + a33 * b03,
                        a22 * b04 - a21 * b05 - a23 * b03,
                        a12 * b08 - a10 * b11 - a13 * b07,
                        a00 * b11 - a02 * b08 + a03 * b07,
                        a32 * b02 - a30 * b05 - a33 * b01,
                        a20 * b05 - a22 * b02 + a23 * b01,
                        a10 * b10 - a11 * b08 + a13 * b06,
                        a01 * b08 - a00 * b10 - a03 * b06,
                        a30 * b04 - a31 * b02 + a33 * b00,
                        a21 * b02 - a20 * b04 - a23 * b00,
                        a11 * b07 - a10 * b09 - a12 * b06,
                        a00 * b09 - a01 * b07 + a02 * b06,
                        a31 * b01 - a30 * b03 - a32 * b00,
                        a20 * b03 - a21 * b01 + a22 * b00
                    ) * (1.0f / det);
                }
                """
        default:
            return nil
        }
        if !helperFunctions.contains(name) {
            helperFunctions.insert(name)
            functionSources.append(source)
        }
        return name
    }

    /// Emits a user function once per stage and returns its MSL function name.
    func emitFunction(_ function: FunctionNode) -> String {
        let key = "\(shaderStage.rawValue):\(ObjectIdentifier(function))"
        if let existing = emittedFunctions[key] {
            return existing
        }
        let functionName: String
        if function.name.isEmpty {
            functionName = "nodeFunction\(functionCounter)"
            functionCounter += 1
        } else {
            functionName = sanitizeIdentifier(function.name)
        }
        var uniqueName = functionName
        var suffix = 1
        while emittedFunctions.values.contains(where: { $0 == uniqueName })
            || functionSources.contains(where: { $0.contains("(\(uniqueName))") || $0.contains(" \(uniqueName)(") })
        {
            uniqueName = "\(functionName)\(suffix)"
            suffix += 1
        }
        emittedFunctions[key] = uniqueName

        let inputNodes: [Node] = function.inputs.map { input in
            ParameterNode(type: input.type, name: input.name)
        }
        let savedLines = lines
        let savedVariables = variableNames
        let savedSnippetCache = snippetCache
        lines = []
        variableNames = [:]
        snippetCache.removeAll()
        let bodyNode: Node
        if let builderClosure = function.bodyBuilder {
            bodyNode = builderClosure(inputNodes, self)
        } else if let nativeCode = function.nativeCode {
            lines = savedLines
            variableNames = savedVariables
            let code = nativeCode.replacingOccurrences(of: "{name}", with: uniqueName)
            functionSources.append(code)
            return uniqueName
        } else {
            bodyNode = ConstNode(0, nodeType: function.returnType)
        }
        let returnSnippet = build(bodyNode, function.returnType)
        let bodyLines = lines
        lines = savedLines
        variableNames = savedVariables
        snippetCache = savedSnippetCache

        let bodyText = (bodyLines + [returnSnippet]).joined(separator: "\n")
        var context = FunctionContext(needsUniform: false, locals: [], textures: [])
        if bodyText.contains("u.") {
            context.needsUniform = true
        }
        for name in Self.functionLocalNames where bodyText.contains(name) {
            context.locals.append(name)
        }
        for entry in textureEntries where bodyText.contains(entry.name) || bodyText.contains(entry.samplerName) {
            context.textures.append((entry.name, entry.samplerName))
        }
        emittedFunctionContext[key] = context

        let parameters = function.inputs.map { input in
            "\(msl(input.type)) \(sanitizeIdentifier(input.name))"
        }.joined(separator: ", ")
        let functionParameters: String
        if parameters.isEmpty {
            let suffix = context.parameterSuffix
            functionParameters = suffix.hasPrefix(", ") ? String(suffix.dropFirst(2)) : suffix
        } else {
            functionParameters = parameters + context.parameterSuffix
        }
        var source = "\(msl(function.returnType)) \(uniqueName)(\(functionParameters)) {\n"
        for line in bodyLines {
            source += "    \(line)\n"
        }
        if function.returnType == "void" {
            source += "    return;\n"
        } else {
            source += "    return \(returnSnippet);\n"
        }
        source += "}\n"
        functionSources.append(source)
        return uniqueName
    }

    /// Builds a function call expression and returns its snippet.
    func buildFunctionCall(_ function: FunctionNode, arguments: [Node]) -> String {
        let name = emitFunction(function)
        var argumentSnippets: [String] = []
        if arguments.count == function.inputs.count {
            for (index, input) in function.inputs.enumerated() {
                let snippet = build(arguments[index], input.type)
                argumentSnippets.append(builderArgument(snippet, type: input.type))
            }
        } else {
            for argument in arguments {
                let snippet = build(argument)
                argumentSnippets.append(snippet)
            }
        }
        let key = "\(shaderStage.rawValue):\(ObjectIdentifier(function))"
        let rawSuffix = emittedFunctionContext[key]?.argumentSuffix ?? ""
        let arguments = argumentSnippets.joined(separator: ", ")
        let suffix: String
        if arguments.isEmpty {
            suffix = rawSuffix.hasPrefix(", ") ? String(rawSuffix.dropFirst(2)) : rawSuffix
        } else {
            suffix = rawSuffix
        }
        return "\(name)(\(arguments)\(suffix))"
    }

    private func builderArgument(_ snippet: String, type: String) -> String {
        if type == "bool" { return "(\(snippet))" }
        return snippet
    }

    /// Sets the active shader stage.
    func setShaderStage(_ stage: NodeShaderStage) {
        shaderStage = stage
    }

    /// Marks the current stage so nodes can branch when building.
    func withStage(_ stage: NodeShaderStage, _ body: () -> Void) {
        let previous = shaderStage
        shaderStage = stage
        body()
        shaderStage = previous
    }
}

private func componentTypeOf(_ type: String) -> String {
    getComponentType(type)
}

private final class VariableRetentionKey {}
