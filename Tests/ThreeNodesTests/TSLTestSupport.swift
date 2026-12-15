import CoreGraphics
import Metal
import Testing
import ThreeCore
import ThreeMath
import ThreeNodes

/// Evaluates TSL node expressions on the native Metal GPU.
///
/// Three.js evaluates `three/tsl` expressions through a WebGPU/WebGL compute harness.
/// This helper is the native equivalent: it builds a `NodeMaterial` fragment program,
/// compiles the generated Metal Shading Language, renders one pixel into an RGBA32F
/// texture, and returns the four float lanes.
@MainActor
enum TSLTestGPU {
    struct Evaluation {
        let x: CGFloat
        let y: CGFloat
        let z: CGFloat
        let w: CGFloat

        var vector3: SIMD3<Double> { SIMD3(x, y, z) }
        var vector4: SIMD4<Double> { SIMD4(x, y, z, w) }
    }

    static func evaluate(_ fragmentNode: Node) throws -> Evaluation {
        let material = NodeMaterial()
        material.fragmentNode = fragmentNode
        return try evaluate(program: material.buildShaderProgram())
    }

    static func evaluate(program: NodeShaderProgram) throws -> Evaluation {
        let device = try #require(MTLCreateSystemDefaultDevice(), "Metal device is required")
        let library = try device.makeLibrary(source: program.source, options: nil)
        let vertexFunction = try #require(library.makeFunction(name: program.vertexFunction))
        let fragmentFunction = try #require(library.makeFunction(name: program.fragmentFunction))

        let pipelineDescriptor = MTLRenderPipelineDescriptor()
        pipelineDescriptor.vertexFunction = vertexFunction
        pipelineDescriptor.fragmentFunction = fragmentFunction
        pipelineDescriptor.colorAttachments[0].pixelFormat = .rgba32Float
        pipelineDescriptor.vertexDescriptor = makeVertexDescriptor()
        let pipelineState = try device.makeRenderPipelineState(descriptor: pipelineDescriptor)

        // A fullscreen triangle in clip space. Identity matrices keep it in place.
        let vertices: [Float] = [
            // position (3), uv (2), normal (3)
            -1, -1, 0, 0, 0, 0, 0, 1,
            3, -1, 0, 2, 0, 0, 0, 1,
            -1, 3, 0, 0, 2, 0, 0, 1,
        ]
        let vertexBuffer = try #require(
            device.makeBuffer(
                bytes: vertices,
                length: vertices.count * MemoryLayout<Float>.stride,
                options: .storageModeShared,
            )
        )

        let uniforms = program.packUniformBytes(NodeBuiltinUniforms())
        let uniformBuffer = try #require(
            device.makeBuffer(
                bytes: uniforms,
                length: max(1, uniforms.count),
                options: .storageModeShared,
            )
        )

        let textureDescriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .rgba32Float,
            width: 1,
            height: 1,
            mipmapped: false,
        )
        textureDescriptor.usage = [.renderTarget, .shaderRead]
        textureDescriptor.storageMode = .shared
        let texture = try #require(device.makeTexture(descriptor: textureDescriptor))

        let passDescriptor = MTLRenderPassDescriptor()
        passDescriptor.colorAttachments[0].texture = texture
        passDescriptor.colorAttachments[0].loadAction = .clear
        passDescriptor.colorAttachments[0].storeAction = .store
        passDescriptor.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)

        let queue = try #require(device.makeCommandQueue())
        let commandBuffer = try #require(queue.makeCommandBuffer())
        let encoder = try #require(commandBuffer.makeRenderCommandEncoder(descriptor: passDescriptor))
        encoder.setRenderPipelineState(pipelineState)
        encoder.setViewport(MTLViewport(originX: 0, originY: 0, width: 1, height: 1, znear: 0, zfar: 1))
        encoder.setCullMode(.none)
        encoder.setVertexBuffer(uniformBuffer, offset: 0, index: 0)
        encoder.setVertexBuffer(vertexBuffer, offset: 0, index: 1)
        encoder.setFragmentBuffer(uniformBuffer, offset: 0, index: 0)
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        encoder.endEncoding()
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()

        var values = [Float](repeating: 0, count: 4)
        texture.getBytes(
            &values,
            bytesPerRow: MemoryLayout<Float>.stride * 4,
            from: MTLRegionMake2D(0, 0, 1, 1),
            mipmapLevel: 0,
        )
        return Evaluation(x: CGFloat(values[0]), y: CGFloat(values[1]), z: CGFloat(values[2]), w: CGFloat(values[3]))
    }

    static func float(_ node: Node) throws -> CGFloat {
        let value = ThreeNodes.float(0)
        let one = ThreeNodes.float(1)
        return try evaluate(vec4(node, value, value, one)).x
    }

    static func vector2(_ node: Node) throws -> SIMD2<Double> {
        let zero = ThreeNodes.float(0)
        let one = ThreeNodes.float(1)
        let evaluation = try evaluate(vec4(node.x, node.y, zero, one))
        return SIMD2(evaluation.x, evaluation.y)
    }

    static func vector3(_ node: Node) throws -> SIMD3<Double> {
        try evaluate(vec4(node, ThreeNodes.float(1))).vector3
    }

    static func vector4(_ node: Node) throws -> SIMD4<Double> {
        try evaluate(node).vector4
    }

    private static func makeVertexDescriptor() -> MTLVertexDescriptor {
        let descriptor = MTLVertexDescriptor()
        descriptor.attributes[0].format = .float3
        descriptor.attributes[0].offset = 0
        descriptor.attributes[0].bufferIndex = 1
        descriptor.attributes[1].format = .float2
        descriptor.attributes[1].offset = 12
        descriptor.attributes[1].bufferIndex = 1
        descriptor.attributes[3].format = .float3
        descriptor.attributes[3].offset = 20
        descriptor.attributes[3].bufferIndex = 1
        descriptor.layouts[1].stride = 32
        descriptor.layouts[1].stepFunction = .perVertex
        return descriptor
    }
}

func expectClose(
    _ actual: CGFloat,
    _ expected: CGFloat,
    _ tolerance: CGFloat = 1e-4,
    _ comment: Comment? = nil,
    sourceLocation: SourceLocation = #_sourceLocation,
) {
    let difference = abs(actual - expected)
    #expect(
        difference <= tolerance,
        comment ?? "Expected \(actual) to be within \(tolerance) of \(expected)",
        sourceLocation: sourceLocation,
    )
}

func expectClose(
    _ actual: SIMD3<Double>,
    _ expected: SIMD3<Double>,
    _ tolerance: CGFloat = 1e-4,
    _ comment: Comment? = nil,
    sourceLocation: SourceLocation = #_sourceLocation,
) {
    for index in 0..<3 {
        let difference = abs(actual[index] - expected[index])
        #expect(
            difference <= tolerance,
            comment ?? "Component \(index): expected \(actual[index]) to be within \(tolerance) of \(expected[index])",
            sourceLocation: sourceLocation,
        )
    }
}

func expectClose(
    _ actual: SIMD4<Double>,
    _ expected: SIMD4<Double>,
    _ tolerance: CGFloat = 1e-4,
    _ comment: Comment? = nil,
    sourceLocation: SourceLocation = #_sourceLocation,
) {
    for index in 0..<4 {
        let difference = abs(actual[index] - expected[index])
        #expect(
            difference <= tolerance,
            comment ?? "Component \(index): expected \(actual[index]) to be within \(tolerance) of \(expected[index])",
            sourceLocation: sourceLocation,
        )
    }
}

func expectClose(
    _ actual: SIMD2<Double>,
    _ expected: SIMD2<Double>,
    _ tolerance: CGFloat = 1e-4,
    _ comment: Comment? = nil,
    sourceLocation: SourceLocation = #_sourceLocation,
) {
    for index in 0..<2 {
        let difference = abs(actual[index] - expected[index])
        #expect(
            difference <= tolerance,
            comment ?? "Component \(index): expected \(actual[index]) to be within \(tolerance) of \(expected[index])",
            sourceLocation: sourceLocation,
        )
    }
}
