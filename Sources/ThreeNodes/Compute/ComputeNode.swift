import Foundation
import ThreeCore

/// Errors raised while building or executing a compute node.
public enum ComputeNodeError: Error, LocalizedError, Sendable, Equatable {
    /// The compute graph is not supported by the selected execution path.
    case unsupported(String)
    /// A storage buffer or storage texture binding is invalid.
    case invalidBinding(String)
    /// The dispatch configuration is invalid.
    case invalidDispatch(String)

    /// The localized error description.
    public var errorDescription: String? {
        switch self {
        case .unsupported(let message), .invalidBinding(let message), .invalidDispatch(let message):
            return message
        }
    }
}

/// A storage buffer binding in a generated compute program.
@MainActor
public struct NodeComputeStorageBufferBinding {
    /// The MSL parameter name.
    public let name: String
    /// The buffer binding index.
    public let index: Int
    /// The backing storage buffer node.
    public let node: StorageBufferNode
    /// The element type.
    public let elementType: String
    /// Whether the elements are atomic.
    public let isAtomic: Bool
}

/// A storage texture binding in a generated compute program.
@MainActor
public struct NodeComputeStorageTextureBinding {
    /// The MSL parameter name.
    public let name: String
    /// The texture binding index.
    public let index: Int
    /// The backing storage texture node.
    public let node: StorageTextureNode
    /// The MSL access qualifier.
    public let access: String
}

/// The generated Metal shader program for a compute node.
@MainActor
public struct NodeComputeProgram {
    /// The complete MSL source for the compute kernel.
    public let source: String
    /// The kernel function name.
    public let functionName: String
    /// The normalized three-dimensional workgroup size.
    public let workgroupSize: [Int]
    /// The three-dimensional workgroup dispatch count.
    public let dispatchSize: [Int]
    /// The invocation count used for bounds checking, when set.
    public let count: Int?
    /// The storage buffer bindings in declaration order.
    public let storageBuffers: [NodeComputeStorageBufferBinding]
    /// The storage texture bindings in declaration order.
    public let storageTextures: [NodeComputeStorageTextureBinding]
    /// The uniform bindings in declaration order.
    public let uniforms: [NodeUniformBinding]
    /// The uniform layout.
    public let uniformLayout: NodeUniformLayout
    /// Compiler diagnostics recorded while building.
    public let errors: [NodeError]
    /// Whether the kernel uses subgroup operations.
    public let usesSubgroups: Bool

    /// The total invocation grid dimensions per axis.
    public var gridSize: [Int] {
        [
            dispatchSize[0] * workgroupSize[0],
            dispatchSize[1] * workgroupSize[1],
            dispatchSize[2] * workgroupSize[2],
        ]
    }

    /// Packs the built-in and node uniform values into a constant-buffer byte array.
    public func packUniformBytes(_ builtins: NodeBuiltinUniforms = NodeBuiltinUniforms()) -> [UInt8] {
        let program = NodeShaderProgram(
            source: "",
            vertexFunction: "",
            fragmentFunction: "",
            uniforms: uniforms,
            uniformLayout: uniformLayout,
            textures: [],
            usesColorAttribute: false,
            errors: [],
        )
        return program.packUniformBytes(builtins)
    }
}

/// A renderer that can dispatch a compute node during a render frame.
///
/// `MetalRenderer` conforms to this protocol so `ComputeNode.updateBefore(_:)` can
/// dispatch automatically from the node frame.
@MainActor
package protocol NodeComputeScheduler: AnyObject {
    /// Compiles and runs a compute node.
    func compute(_ computeNode: ComputeNode) throws
}

/// Inlines a compute function call with its arguments for kernel generation.
@MainActor
private final class ComputeInlineFunctionNode: Node {
    private let call: FunctionCallNode

    init(_ call: FunctionCallNode) {
        self.call = call
        super.init("void")
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "void" }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        guard let bodyBuilder = call.functionNode.bodyBuilder else { return "" }
        let arguments = resolveComputeFunctionArguments(call, builder: builder)
        let result = bodyBuilder(arguments, builder)
        if result.getNodeType(builder) != "void" {
            _ = builder.build(result, "void")
        }
        return ""
    }
}

@MainActor
private func resolveComputeFunctionArguments(
    _ call: FunctionCallNode,
    builder: NodeBuilder,
) -> [Node] {
    let function = call.functionNode
    let inputs = function.inputs
    var arguments = call.arguments
    if arguments.isEmpty, !call.parameters.isEmpty {
        arguments = inputs.compactMap { call.parameters[$0.name] }
    }
    if arguments.count > inputs.count {
        builder.recordError(
            "TSL: The number of provided parameters exceeds the expected number of inputs in 'Fn()'."
        )
        arguments = Array(arguments.prefix(inputs.count))
    } else if arguments.count < inputs.count {
        builder.recordError(
            "TSL: The number of provided parameters is less than the expected number of inputs in 'Fn()'."
        )
        for index in arguments.count..<inputs.count {
            arguments.append(ConstNode(0, nodeType: inputs[index].type))
        }
    }
    return arguments
}

@MainActor
private func inlineComputeFunctionCall(
    _ call: FunctionCallNode,
    outputType: String?,
    builder: NodeBuilder,
) -> String? {
    guard let bodyBuilder = call.functionNode.bodyBuilder else { return nil }
    let natural = call.functionNode.returnType
    let arguments = resolveComputeFunctionArguments(call, builder: builder)
    let result = bodyBuilder(arguments, builder)
    if natural == "void" {
        if result.getNodeType(builder) != "void" {
            _ = builder.build(result, "void")
        }
        return ""
    }
    let snippet = builder.build(result, natural)
    return builder.format(snippet, from: natural, to: outputType)
}

/// Represents a compute shader node.
///
/// ```js
/// const computeFn = Fn( () => {
///     storageBuffer.element( instanceIndex ).assign( instanceIndex );
/// } )().compute( 255 );
/// ```
///
/// ```swift
/// let computeFn = Fn("writeIndices", returnType: "void") { _, builder in
///     _ = builder.build(storageBuffer.element(instanceIndex).assign(instanceIndex), "void")
///     return ConstNode(0, nodeType: "void")
/// }.compute(255)
/// ```
@MainActor
public final class ComputeNode: Node {
    /// The node that defines the compute shader body.
    public let computeNode: Node
    /// The three-dimensional workgroup size.
    public var workgroupSize: [Int]
    /// The total invocation count used for a one-dimensional dispatch.
    public var count: Int?
    /// The explicit workgroup dispatch count per axis.
    public var dispatchSize: [Int]?
    /// An optional callback invoked during initialization.
    public var onInitFunction: (() -> Void)?
    /// Whether this object is a compute node.
    public var isComputeNode: Bool { true }

    /// Creates a compute node from a body node and workgroup size.
    public init(_ computeNode: Node, workgroupSize: [Int] = [64]) {
        self.computeNode = computeNode
        var normalized = Array(workgroupSize.prefix(3))
        if normalized.isEmpty {
            normalized = [64]
        }
        while normalized.count < 3 {
            normalized.append(1)
        }
        self.workgroupSize = normalized.map { Swift.max(1, $0) }
        super.init("void")
        updateBeforeType = .frame
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func childNodes() -> [Node] { [computeNode] }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "void" }

    /// Sets the compute node name.
    @discardableResult
    public func setName(_ name: String) -> Self {
        self.name = name
        return self
    }

    /// Sets the callback invoked during initialization.
    @discardableResult
    public func onInit(_ callback: @escaping () -> Void) -> Self {
        onInitFunction = callback
        return self
    }

    /// The actual workgroup dispatch count per axis.
    public var dispatchWorkgroups: [Int] {
        if let dispatchSize {
            var values = Array(dispatchSize.prefix(3))
            while values.count < 3 { values.append(1) }
            return values.map { Swift.max(1, $0) }
        }
        let volume = workgroupSize[0] * workgroupSize[1] * workgroupSize[2]
        let total = count ?? volume
        let groups = Swift.max(1, (total + volume - 1) / volume)
        return [groups, 1, 1]
    }

    /// The total invocation grid dimensions per axis.
    public var gridSize: [Int] {
        get {
            let groups = dispatchWorkgroups
            return [
                groups[0] * workgroupSize[0],
                groups[1] * workgroupSize[1],
                groups[2] * workgroupSize[2],
            ]
        }
        set {
            var grid = Array(newValue.prefix(3))
            while grid.count < 3 { grid.append(1) }
            count = nil
            dispatchSize = (0..<3).map { axis in
                let total = Swift.max(1, grid[axis])
                let size = workgroupSize[axis]
                return Swift.max(1, (total + size - 1) / size)
            }
        }
    }

    /// Builds the Metal compute program for this node.
    public func buildComputeProgram() throws -> NodeComputeProgram {
        let builder = NodeBuilder()
        builder.captureHandler = { node, outputType, activeBuilder in
            guard let call = node as? FunctionCallNode else { return nil }
            return inlineComputeFunctionCall(call, outputType: outputType, builder: activeBuilder)
        }
        let program: NodeComputeProgram
        if let root = inlinedComputeRoot() {
            let temporary = ComputeNode(root, workgroupSize: workgroupSize)
            temporary.count = count
            temporary.dispatchSize = dispatchSize
            temporary.name = name
            program = builder.buildComputeProgram(for: temporary)
        } else {
            program = builder.buildComputeProgram(for: self)
        }
        if let error = program.errors.first {
            throw error
        }
        return program
    }

    /// Dispatches this compute node during a node frame update.
    ///
    /// The node frame renderer dispatches the kernel when it conforms to the compute scheduler
    /// surface, so node graph frame updates can run compute work automatically.
    override public func updateBefore(_ frame: NodeFrame) {
        let scheduler: (any NodeComputeScheduler)?
        if let direct = frame.renderer as? any NodeComputeScheduler {
            scheduler = direct
        } else if let adapter = frame.renderer as? WebGLNodeRendererAdapter,
            let direct = adapter.rendererObject as? any NodeComputeScheduler
        {
            scheduler = direct
        } else {
            scheduler = nil
        }
        try? scheduler?.compute(self)
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        builder.recordError("ComputeNode can only be built as a compute kernel.")
        return ""
    }

    /// Executes this compute node on the CPU reference interpreter.
    ///
    /// The interpreter updates the storage buffers and storage textures attached to the graph.
    /// It models workgroup barriers, workgroup shared arrays, and subgroup operations.
    /// Function arguments are bound to the function inputs before interpretation.
    public func executeCPU() throws {
        if let root = inlinedComputeRoot() {
            let temporary = ComputeNode(root, workgroupSize: workgroupSize)
            temporary.count = count
            temporary.dispatchSize = dispatchSize
            temporary.name = name
            try ComputeCPUExecutor.execute(temporary)
        } else {
            try ComputeCPUExecutor.execute(self)
        }
    }

    private func inlinedComputeRoot() -> Node? {
        guard let call = computeNode as? FunctionCallNode,
            call.functionNode.bodyBuilder != nil
        else {
            return nil
        }
        if call.functionNode.inputs.isEmpty, call.arguments.isEmpty, call.parameters.isEmpty {
            return nil
        }
        return ComputeInlineFunctionNode(call)
    }
}

/// A storage buffer or texture binding used by a compute program.
public struct ComputeBindingDescription: Sendable, Equatable {
    /// The MSL parameter name.
    public let name: String
    /// The binding index.
    public let index: Int
    /// The declared resource kind.
    public let kind: String
}

@MainActor
extension FunctionNode {
    /// Creates a compute node from this function using a one-dimensional invocation count.
    ///
    /// ```js
    /// const kernel = Fn( () => { /* body */ } )().compute( 64, [ 8 ] );
    /// ```
    ///
    /// ```swift
    /// let kernel = Fn("kernel", returnType: "void") { _, builder in
    ///     return ConstNode(0, nodeType: "void")
    /// }.compute(64, [8])
    /// ```
    public func compute(_ count: Int, _ workgroupSize: [Int] = [64]) -> ComputeNode {
        call([]).compute(count, workgroupSize)
    }

    /// Creates a compute node from this function using an explicit workgroup dispatch size.
    ///
    /// ```js
    /// const kernel = Fn( () => { /* body */ } )().compute( [ 4, 1, 1 ], [ 64 ] );
    /// ```
    ///
    /// ```swift
    /// let kernel = Fn("kernel", returnType: "void") { _, builder in
    ///     return ConstNode(0, nodeType: "void")
    /// }.compute(dispatchSize: [4, 1, 1], workgroupSize: [64])
    /// ```
    public func compute(dispatchSize: [Int], workgroupSize: [Int] = [64]) -> ComputeNode {
        call([]).compute(dispatchSize: dispatchSize, workgroupSize: workgroupSize)
    }

    /// Creates a compute node from this function using an explicit workgroup dispatch size.
    public func compute(_ dispatchSize: [Int], _ workgroupSize: [Int] = [64]) -> ComputeNode {
        call([]).compute(dispatchSize: dispatchSize, workgroupSize: workgroupSize)
    }
}

@MainActor
extension FunctionCallNode {
    /// Creates a compute node using a one-dimensional invocation count.
    public func compute(_ count: Int, _ workgroupSize: [Int] = [64]) -> ComputeNode {
        ThreeNodes.computeKernel(self, workgroupSize).setCount(count)
    }

    /// Creates a compute node using an explicit workgroup dispatch size per axis.
    public func compute(dispatchSize: [Int], workgroupSize: [Int] = [64]) -> ComputeNode {
        ThreeNodes.computeKernel(self, workgroupSize).setDispatchSize(dispatchSize)
    }

    /// Creates a compute node using an explicit workgroup dispatch size per axis.
    public func compute(_ dispatchSize: [Int], _ workgroupSize: [Int] = [64]) -> ComputeNode {
        compute(dispatchSize: dispatchSize, workgroupSize: workgroupSize)
    }

    /// Creates a compute node with the default workgroup size.
    public func computeKernel(_ workgroupSize: [Int] = [64]) -> ComputeNode {
        ComputeNode(self, workgroupSize: workgroupSize)
    }
}

@MainActor
extension ComputeNode {
    /// Sets the invocation count for a one-dimensional dispatch.
    @discardableResult
    public func setCount(_ count: Int) -> Self {
        self.count = Swift.max(0, count)
        dispatchSize = nil
        return self
    }

    /// Sets the workgroup dispatch count per axis.
    @discardableResult
    public func setDispatchSize(_ dispatchSize: [Int]) -> Self {
        count = nil
        var values = Array(dispatchSize.prefix(3))
        while values.count < 3 { values.append(1) }
        self.dispatchSize = values.map { Swift.max(1, $0) }
        return self
    }
}

/// Creates a compute kernel node from a body node and workgroup size.
@MainActor
public func computeKernel(_ node: Node, _ workgroupSize: [Int] = [64]) -> ComputeNode {
    ComputeNode(node, workgroupSize: workgroupSize)
}

/// Creates a compute node from a body node, dispatch count, and workgroup size.
@MainActor
public func compute(_ node: Node, _ count: Int, _ workgroupSize: [Int] = [64]) -> ComputeNode {
    computeKernel(node, workgroupSize).setCount(count)
}

/// Creates a compute node from a body node, explicit dispatch size, and workgroup size.
@MainActor
public func compute(_ node: Node, dispatchSize: [Int], _ workgroupSize: [Int] = [64]) -> ComputeNode {
    computeKernel(node, workgroupSize).setDispatchSize(dispatchSize)
}
