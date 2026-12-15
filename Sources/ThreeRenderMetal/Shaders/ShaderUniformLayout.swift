import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeShaderTranspiler

struct ShaderUniformFieldLayout: Equatable, Sendable {
    let name: String
    let type: ShaderValueType
    let offset: Int
    let size: Int
    let alignment: Int
}

struct ShaderUniformLayout: Equatable, Sendable {
    let fields: [ShaderUniformFieldLayout]
    let size: Int

    init(uniforms: [ShaderUniform]) {
        var fields: [ShaderUniformFieldLayout] = []
        var offset = 0
        var maximumAlignment = 1
        for uniform in uniforms where !uniform.type.isSampler {
            var metrics = Self.metrics(for: uniform.type)
            metrics.size *= uniform.arrayCount
            offset = Self.align(offset, to: metrics.alignment)
            fields.append(
                ShaderUniformFieldLayout(
                    name: uniform.name,
                    type: uniform.type,
                    offset: offset,
                    size: metrics.size,
                    alignment: metrics.alignment,
                )
            )
            offset += metrics.size
            maximumAlignment = max(maximumAlignment, metrics.alignment)
        }
        self.fields = fields
        self.size = fields.isEmpty ? 0 : Self.align(offset, to: maximumAlignment)
    }

    private static func metrics(for type: ShaderValueType) -> (size: Int, alignment: Int) {
        switch type {
        case .float, .int, .uint:
            return (4, 4)
        case .bool:
            return (1, 1)
        case .vec2:
            return (8, 8)
        case .vec3, .vec4:
            return (16, 16)
        case .ivec2, .uvec2:
            return (8, 8)
        case .ivec3, .ivec4, .uvec3, .uvec4:
            return (16, 16)
        case .bvec2:
            return (2, 1)
        case .bvec3:
            return (3, 1)
        case .bvec4:
            return (4, 1)
        case .mat2:
            return (16, 8)
        case .mat2x3, .mat2x4:
            return (32, 16)
        case .mat3x2:
            return (24, 8)
        case .mat3:
            return (48, 16)
        case .mat3x4:
            return (48, 16)
        case .mat4x2:
            return (32, 8)
        case .mat4x3, .mat4:
            return (64, 16)
        case .sampler2D, .samplerCube, .sampler3D, .sampler2DArray:
            return (0, 1)
        }
    }

    private static func align(_ value: Int, to alignment: Int) -> Int {
        let remainder = value % alignment
        return remainder == 0 ? value : value + (alignment - remainder)
    }
}

@ThreeMemberwiseInit
struct ShaderBuiltinUniformValues: Sendable {
    let modelMatrix: Matrix4
    let modelViewMatrix: Matrix4
    let projectionMatrix: Matrix4
    let viewMatrix: Matrix4
    let normalMatrix: Matrix3
    let cameraPosition: Vector3
    let isOrthographic: Bool
    @ThreeInit(default: 1)
    let toneMappingExposure: CGFloat
}

@MainActor
enum ShaderUniformPacker {
    static func pack(
        shader: TranspiledShader,
        material: ShaderMaterial,
        builtins: ShaderBuiltinUniformValues,
        stage: ShaderStage,
        label: String,
    ) throws -> [UInt8]? {
        let layout = ShaderUniformLayout(uniforms: shader.uniforms)
        guard !layout.fields.isEmpty else { return nil }
        var bytes = [UInt8](repeating: 0, count: max(layout.size, 4))
        for field in layout.fields {
            let encoded: [UInt8]
            if let builtin = builtinValue(named: field.name, from: builtins) {
                guard field.type == builtin.type else {
                    throw ShaderMaterialDiagnostics.error(
                        label: label,
                        stage: stage,
                        message:
                            "built-in uniform '\(field.name)' must be declared as \(builtin.type.rawValue), found \(field.type.rawValue)",
                    )
                }
                encoded = try encode(builtin.value, as: field.type, uniform: field.name, stage: stage, label: label)
            } else if let uniform = material.uniforms[field.name] {
                encoded = try encode(uniform.value, as: field.type, uniform: field.name, stage: stage, label: label)
            } else {
                continue
            }
            bytes.replaceSubrange(field.offset..<(field.offset + field.size), with: encoded)
        }
        return bytes
    }

    private static func builtinValue(
        named name: String,
        from values: ShaderBuiltinUniformValues,
    ) -> (type: ShaderValueType, value: Any)? {
        switch name {
        case "modelMatrix":
            return (.mat4, values.modelMatrix)
        case "modelViewMatrix":
            return (.mat4, values.modelViewMatrix)
        case "projectionMatrix":
            return (.mat4, values.projectionMatrix)
        case "viewMatrix":
            return (.mat4, values.viewMatrix)
        case "normalMatrix":
            return (.mat3, values.normalMatrix)
        case "cameraPosition":
            return (.vec3, values.cameraPosition)
        case "isOrthographic":
            return (.bool, values.isOrthographic)
        case "toneMappingExposure":
            return (.float, values.toneMappingExposure)
        default:
            return nil
        }
    }

    private static func encode(
        _ value: Any,
        as type: ShaderValueType,
        uniform name: String,
        stage: ShaderStage,
        label: String,
    ) throws -> [UInt8] {
        switch type {
        case .float:
            if let value = value as? CGFloat { return floatBytes(value) }
            if let value = value as? Double { return floatBytes(CGFloat(value)) }
            if let value = value as? Int { return floatBytes(CGFloat(value)) }
        case .int:
            if let value = value as? Int { return intBytes(Int32(clamping: value)) }
        case .bool:
            if let value = value as? Bool { return [value ? 1 : 0] }
        case .vec2:
            if let value = value as? Vector2 {
                return floatBytes(value.x) + floatBytes(value.y)
            }
            if let values = floatArray(value, count: 2) {
                return floatBytes(values[0]) + floatBytes(values[1])
            }
        case .vec3:
            if let value = value as? Vector3 {
                return vec3Bytes(value.x, value.y, value.z)
            }
            if let value = value as? Color {
                return vec3Bytes(value.r, value.g, value.b)
            }
            if let values = floatArray(value, count: 3) {
                return vec3Bytes(values[0], values[1], values[2])
            }
        case .vec4:
            if let value = value as? Vector4 {
                return vec4Bytes(value.x, value.y, value.z, value.w)
            }
            if let value = value as? Color {
                return vec4Bytes(value.r, value.g, value.b, 1)
            }
            if let values = floatArray(value, count: 4) {
                return vec4Bytes(values[0], values[1], values[2], values[3])
            }
        case .mat3:
            if let value = value as? Matrix3, value.elements.count == 9 {
                return mat3Bytes(value.elements)
            }
            if let values = floatArray(value, count: 9) {
                return mat3Bytes(values)
            }
        case .mat4:
            if let value = value as? Matrix4, value.elements.count == 16 {
                return mat4Bytes(value.elements)
            }
            if let values = floatArray(value, count: 16) {
                return mat4Bytes(values)
            }
        case .sampler2D, .samplerCube, .sampler3D, .sampler2DArray:
            throw ShaderMaterialDiagnostics.error(
                label: label,
                stage: stage,
                message: "sampler2D uniform '\(name)' cannot be packed into a constant buffer",
            )
        case .uint, .ivec2, .ivec3, .ivec4, .uvec2, .uvec3, .uvec4,
            .bvec2, .bvec3, .bvec4, .mat2, .mat2x3, .mat2x4, .mat3x2,
            .mat3x4, .mat4x2, .mat4x3:
            throw ShaderMaterialDiagnostics.error(
                label: label,
                stage: stage,
                message: "uniform '\(name)' of type \(type.rawValue) cannot be packed into a constant buffer",
            )
        }
        throw ShaderMaterialDiagnostics.error(
            label: label,
            stage: stage,
            message: "uniform '\(name)' expects a \(type.rawValue) value, found \(Swift.type(of: value))",
        )
    }

    private static func floatArray(_ value: Any, count: Int) -> [CGFloat]? {
        if let array = value as? [CGFloat], array.count == count {
            return array
        }
        if let array = value as? [Double], array.count == count {
            return array.map { CGFloat($0) }
        }
        return nil
    }

    private static func floatBytes(_ value: CGFloat) -> [UInt8] {
        let bits = Float(value).bitPattern.littleEndian
        return withUnsafeBytes(of: bits) { Array($0) }
    }

    private static func intBytes(_ value: Int32) -> [UInt8] {
        let bits = UInt32(bitPattern: value).littleEndian
        return withUnsafeBytes(of: bits) { Array($0) }
    }

    private static func vec3Bytes(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> [UInt8] {
        floatBytes(x) + floatBytes(y) + floatBytes(z) + [0, 0, 0, 0]
    }

    private static func vec4Bytes(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat) -> [UInt8] {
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
