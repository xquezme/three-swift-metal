import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath

/// A scalar or vector value used by the CPU compute reference executor.
struct ComputeValue: Sendable, Equatable {
    var type: String
    var bits: [UInt32]
    var fields: [String: ComputeValue]? = nil

    var length: Int { bits.count }

    var isMatrix: Bool { Self.isMatrixType(type) }

    static func isMatrixType(_ type: String) -> Bool {
        type == "mat2" || type == "mat3" || type == "mat4"
    }

    static func matrixSize(_ type: String) -> Int? {
        switch type {
        case "mat2": return 2
        case "mat3": return 3
        case "mat4": return 4
        default: return nil
        }
    }

    static func isBuiltinType(_ type: String) -> Bool {
        if type == "color" || type == "float" || type == "int" || type == "uint" || type == "bool" {
            return true
        }
        if isMatrixType(type) { return true }
        return type.hasSuffix("vec2") || type.hasSuffix("vec3") || type.hasSuffix("vec4")
    }

    static func zero(_ type: String) -> ComputeValue {
        let normalized = type == "color" ? "vec3" : type
        if isMatrixType(normalized), let size = matrixSize(normalized) {
            var bits = [UInt32](repeating: CGFloat(0).floatBitPattern, count: size * size)
            for index in 0..<size {
                bits[index * size + index] = CGFloat(1).floatBitPattern
            }
            return ComputeValue(type: normalized, bits: bits)
        }
        let count = getLengthFromType(normalized)
        return ComputeValue(type: normalized, bits: [UInt32](repeating: 0, count: max(1, count)))
    }

    static func float(_ value: CGFloat) -> ComputeValue {
        ComputeValue(type: "float", bits: [value.floatBitPattern])
    }

    static func uint(_ value: UInt32) -> ComputeValue {
        ComputeValue(type: "uint", bits: [value])
    }

    static func int(_ value: Int32) -> ComputeValue {
        ComputeValue(type: "int", bits: [UInt32(bitPattern: value)])
    }

    static func bool(_ value: Bool) -> ComputeValue {
        ComputeValue(type: "bool", bits: [value ? 1 : 0])
    }

    static let componentKinds = ["float", "int", "uint", "bool"]

    static func componentKind(_ type: String) -> String {
        let normalized = type == "color" ? "vec3" : type
        if normalized == "float" || normalized == "int" || normalized == "uint" || normalized == "bool" {
            return normalized
        }
        if normalized.hasPrefix("ivec") { return "int" }
        if normalized.hasPrefix("uvec") { return "uint" }
        if normalized.hasPrefix("bvec") { return "bool" }
        return "float"
    }

    static func vectorType(length: Int, kind: String) -> String {
        if length <= 1 { return kind }
        let base: String
        switch length {
        case 2: base = "vec2"
        case 3: base = "vec3"
        default: base = "vec4"
        }
        switch kind {
        case "int": return "i" + base
        case "uint": return "u" + base
        case "bool": return "b" + base
        default: return base
        }
    }

    func floatValue(at index: Int) -> CGFloat {
        let bit = bits[min(index, bits.count - 1)]
        switch Self.componentKind(type) {
        case "int": return CGFloat(Int32(bitPattern: bit))
        case "uint": return CGFloat(bit)
        case "bool": return bit == 0 ? 0 : 1
        default: return CGFloat(floatBits: bit)
        }
    }

    func intValue(at index: Int) -> Int32 {
        let bit = bits[min(index, bits.count - 1)]
        switch Self.componentKind(type) {
        case "float":
            let value = CGFloat(floatBits: bit)
            guard value.isFinite else { return 0 }
            let rounded = value.rounded(.towardZero)
            if rounded >= CGFloat(Int32.max) { return Int32.max }
            if rounded <= CGFloat(Int32.min) { return Int32.min }
            return Int32(rounded)
        case "uint":
            return Int32(bitPattern: bit)
        case "bool":
            return bit == 0 ? 0 : 1
        default:
            return Int32(bitPattern: bit)
        }
    }

    func uintValue(at index: Int) -> UInt32 {
        let bit = bits[min(index, bits.count - 1)]
        switch Self.componentKind(type) {
        case "float":
            return Self.floatToUInt(CGFloat(floatBits: bit))
        case "int":
            return bit
        case "bool":
            return bit == 0 ? 0 : 1
        default:
            return bit
        }
    }

    func boolValue(at index: Int) -> Bool {
        let bit = bits[min(index, bits.count - 1)]
        switch Self.componentKind(type) {
        case "float":
            return CGFloat(floatBits: bit) != 0
        default:
            return bit != 0
        }
    }

    static func floatToInt(_ value: CGFloat) -> Int32 {
        guard value.isFinite else { return 0 }
        let rounded = value.rounded(.towardZero)
        if rounded >= CGFloat(Int32.max) { return Int32.max }
        if rounded <= CGFloat(Int32.min) { return Int32.min }
        return Int32(rounded)
    }

    static func floatToUInt(_ value: CGFloat) -> UInt32 {
        guard value.isFinite else { return 0 }
        let rounded = value.rounded(.towardZero)
        let modulus = 4294967296.0
        var remainder = rounded.truncatingRemainder(dividingBy: CGFloat(modulus))
        if remainder < 0 { remainder += CGFloat(modulus) }
        if remainder >= CGFloat(modulus) { remainder = 0 }
        return UInt32(remainder)
    }

    static func scalarBits(_ value: CGFloat, kind: String) -> UInt32 {
        switch kind {
        case "int": return UInt32(bitPattern: floatToInt(value))
        case "uint": return floatToUInt(value)
        case "bool": return value != 0 && !value.isNaN ? 1 : 0
        default: return value.floatBitPattern
        }
    }

    func componentBits(at index: Int, kind targetKind: String) -> UInt32 {
        let sourceBit = bits[min(max(index, 0), bits.count - 1)]
        let sourceKind = Self.componentKind(type)
        if sourceKind == targetKind { return sourceBit }
        if (sourceKind == "int" && targetKind == "uint") || (sourceKind == "uint" && targetKind == "int") {
            return sourceBit
        }
        let sourceFloat: CGFloat
        switch sourceKind {
        case "int": sourceFloat = CGFloat(Int32(bitPattern: sourceBit))
        case "uint": sourceFloat = CGFloat(sourceBit)
        case "bool": sourceFloat = sourceBit == 0 ? 0 : 1
        default: sourceFloat = CGFloat(floatBits: sourceBit)
        }
        switch targetKind {
        case "bool":
            if sourceKind == "float" { return sourceFloat == 0 || sourceFloat.isNaN ? 0 : 1 }
            return sourceBit == 0 ? 0 : 1
        default:
            return Self.scalarBits(sourceFloat, kind: targetKind)
        }
    }

    func converted(to targetType: String) -> ComputeValue {
        let target = targetType == "color" ? "vec3" : targetType
        if let fields {
            if target == type || !Self.isBuiltinType(target) {
                return ComputeValue(type: target, bits: [], fields: fields)
            }
        }
        if Self.isMatrixType(type) {
            if target == type { return self }
            if Self.isMatrixType(target), let sourceSize = Self.matrixSize(type),
                let targetSize = Self.matrixSize(target)
            {
                var result = [UInt32](repeating: CGFloat(0).floatBitPattern, count: targetSize * targetSize)
                let limit = Swift.min(sourceSize, targetSize)
                for column in 0..<limit {
                    for row in 0..<limit {
                        result[column * targetSize + row] = bits[column * sourceSize + row]
                    }
                }
                return ComputeValue(type: target, bits: result)
            }
        }
        if Self.isMatrixType(target), let targetSize = Self.matrixSize(target) {
            let total = targetSize * targetSize
            if bits.count == total {
                return ComputeValue(type: target, bits: bits)
            }
            var result = [UInt32](repeating: Self.scalarBits(0, kind: "float"), count: total)
            if bits.count == 1 {
                let bit = componentBits(at: 0, kind: "float")
                for index in 0..<targetSize {
                    result[index * targetSize + index] = bit
                }
            } else {
                for index in 0..<targetSize {
                    let sourceIndex = Swift.min(index, bits.count - 1)
                    result[index * targetSize + index] = componentBits(at: sourceIndex, kind: "float")
                }
            }
            return ComputeValue(type: target, bits: result)
        }
        let targetLength = max(1, getLengthFromType(target))
        let targetKind = Self.componentKind(target)
        let sourceKind = Self.componentKind(type)
        if sourceKind == targetKind && bits.count == targetLength {
            return ComputeValue(type: target, bits: bits)
        }
        var resultBits: [UInt32] = []
        resultBits.reserveCapacity(targetLength)
        for index in 0..<targetLength {
            let sourceIndex = bits.count == 1 ? 0 : min(index, bits.count - 1)
            resultBits.append(componentBits(at: sourceIndex, kind: targetKind))
        }
        return ComputeValue(type: target, bits: resultBits)
    }

    static func fromAny(_ value: Any?, type: String) -> ComputeValue {
        let normalized = type == "color" ? "vec3" : type
        let kind = componentKind(normalized)
        if let vector = value as? Vector2 {
            return ComputeValue(
                type: normalized,
                bits: [scalarBits(vector.x, kind: kind), scalarBits(vector.y, kind: kind)],
            )
        }
        if let vector = value as? Vector3 {
            return ComputeValue(
                type: normalized,
                bits: [
                    scalarBits(vector.x, kind: kind),
                    scalarBits(vector.y, kind: kind),
                    scalarBits(vector.z, kind: kind),
                ],
            )
        }
        if let vector = value as? Vector4 {
            return ComputeValue(
                type: normalized,
                bits: [
                    scalarBits(vector.x, kind: kind),
                    scalarBits(vector.y, kind: kind),
                    scalarBits(vector.z, kind: kind),
                    scalarBits(vector.w, kind: kind),
                ],
            )
        }
        if let color = value as? Color {
            return ComputeValue(
                type: normalized,
                bits: [
                    scalarBits(color.r, kind: kind),
                    scalarBits(color.g, kind: kind),
                    scalarBits(color.b, kind: kind),
                ],
            )
        }
        if let matrix = value as? Matrix2 {
            return ComputeValue(type: "mat2", bits: matrix.elements.map { $0.floatBitPattern })
        }
        if let matrix = value as? Matrix3 {
            return ComputeValue(type: "mat3", bits: matrix.elements.map { $0.floatBitPattern })
        }
        if let matrix = value as? Matrix4 {
            return ComputeValue(type: "mat4", bits: matrix.elements.map { $0.floatBitPattern })
        }
        let float: CGFloat
        switch value {
        case let value as CGFloat: float = value
        case let value as Double: float = CGFloat(value)
        case let value as Int: float = CGFloat(value)
        case let value as UInt: float = CGFloat(value)
        case let value as Bool: float = value ? 1 : 0
        default: float = 0
        }
        let bit: UInt32
        switch kind {
        case "uint":
            if let value = value as? UInt {
                bit = UInt32(truncatingIfNeeded: value)
            } else if let value = value as? Int {
                bit = UInt32(truncatingIfNeeded: value)
            } else {
                bit = scalarBits(float, kind: kind)
            }
        case "int":
            if let value = value as? Int {
                bit = UInt32(bitPattern: Int32(truncatingIfNeeded: value))
            } else if let value = value as? UInt {
                bit = UInt32(truncatingIfNeeded: value)
            } else {
                bit = scalarBits(float, kind: kind)
            }
        case "bool":
            if let value = value as? Bool {
                bit = value ? 1 : 0
            } else {
                bit = scalarBits(float, kind: kind)
            }
        default:
            bit = scalarBits(float, kind: kind)
        }
        let length = max(1, getLengthFromType(normalized))
        return ComputeValue(type: normalized, bits: [UInt32](repeating: bit, count: length))
    }
}

private struct CPULoop {
    let indexNode: ParameterNode
    let startNode: Node?
    let endNode: Node?
    let condition: String
    let whileCondition: Node?
    let body: [CPUStatement]
}

private struct CPULoopRuntime {
    let loop: CPULoop
    var index: Int32
    var iterations: Int
}

private enum CPUStatement {
    case assign(AssignNode)
    case atomic(AtomicFunctionNode)
    case barrier(String)
    case call(FunctionCallNode)
    case textureStore(StorageTextureNode)
    case ifStatement(IfNode, [CPUStatement], [CPUStatement])
    case loop(CPULoop)
    case declareVar(VarNode)
}

private struct CPUFrame {
    var statements: [CPUStatement]
    var index: Int
    var loop: CPULoopRuntime? = nil
}

private struct CPUCapturedFunction {
    let function: FunctionNode
    let parameters: [ParameterNode]
    let statements: [CPUStatement]
    let returnNode: Node
}

private enum LaneState {
    case running
    case barrier(String)
    case subgroup(CPUStatement, ObjectIdentifier)
    case done
}

@MainActor
private final class SharedArrayState {
    let node: WorkgroupInfoNode
    var bits: [UInt32]

    init(node: WorkgroupInfoNode) {
        self.node = node
        let components = max(1, getLengthFromType(node.bufferType))
        bits = [UInt32](repeating: 0, count: max(1, node.bufferCount) * components)
    }
}

@MainActor
private final class CPUWorkgroupState {
    var arrays: [ObjectIdentifier: SharedArrayState] = [:]

    func array(for node: WorkgroupInfoNode) -> SharedArrayState {
        let key = ObjectIdentifier(node)
        if let existing = arrays[key] { return existing }
        let created = SharedArrayState(node: node)
        arrays[key] = created
        return created
    }
}

@MainActor
private final class CPULaneState {
    let workgroupState: CPUWorkgroupState
    let localIndex: Int
    let localId: (UInt32, UInt32, UInt32)
    let workgroupId: (UInt32, UInt32, UInt32)
    let globalId: (UInt32, UInt32, UInt32)
    let instanceIndex: UInt32
    let numWorkgroups: (UInt32, UInt32, UInt32)
    let workgroupSize: (UInt32, UInt32, UInt32)
    let subgroupSize: UInt32
    let subgroupIndex: UInt32
    let invocationSubgroupIndex: UInt32
    var variables: [ObjectIdentifier: ComputeValue] = [:]
    var scopes: [[ObjectIdentifier: ComputeValue]] = []
    var frames: [CPUFrame]
    var state: LaneState = .running

    init(
        workgroupState: CPUWorkgroupState,
        localIndex: Int,
        localId: (UInt32, UInt32, UInt32),
        workgroupId: (UInt32, UInt32, UInt32),
        globalId: (UInt32, UInt32, UInt32),
        instanceIndex: UInt32,
        numWorkgroups: (UInt32, UInt32, UInt32),
        workgroupSize: (UInt32, UInt32, UInt32),
        subgroupSize: UInt32,
        subgroupIndex: UInt32,
        invocationSubgroupIndex: UInt32,
        statements: [CPUStatement],
    ) {
        self.workgroupState = workgroupState
        self.localIndex = localIndex
        self.localId = localId
        self.workgroupId = workgroupId
        self.globalId = globalId
        self.instanceIndex = instanceIndex
        self.numWorkgroups = numWorkgroups
        self.workgroupSize = workgroupSize
        self.subgroupSize = subgroupSize
        self.subgroupIndex = subgroupIndex
        self.invocationSubgroupIndex = invocationSubgroupIndex
        frames = [CPUFrame(statements: statements, index: 0)]
    }

    var invocationLocalIndex: UInt32 {
        UInt32(localIndex)
    }

    func lookupVariable(_ key: ObjectIdentifier) -> ComputeValue? {
        for scope in scopes.reversed() {
            if let value = scope[key] { return value }
        }
        return variables[key]
    }

    func declareVariable(_ value: ComputeValue, forKey key: ObjectIdentifier) {
        if scopes.isEmpty {
            variables[key] = value
        } else {
            scopes[scopes.count - 1][key] = value
        }
    }

    func setVariable(_ value: ComputeValue, forKey key: ObjectIdentifier) {
        for index in scopes.indices.reversed() where scopes[index][key] != nil {
            scopes[index][key] = value
            return
        }
        if variables[key] != nil {
            variables[key] = value
            return
        }
        declareVariable(value, forKey: key)
    }

    func pushScope() {
        scopes.append([:])
    }

    func popScope() {
        if !scopes.isEmpty {
            scopes.removeLast()
        }
    }
}

/// CPU reference interpreter for compute node graphs.
///
/// The interpreter executes each workgroup in lockstep around barriers and subgroup operations.
/// It updates the storage buffers and storage textures attached to the graph.
@MainActor
public enum ComputeCPUExecutor {
    /// Executes a compute node on the CPU reference interpreter.
    public static func execute(_ compute: ComputeNode) throws {
        let statements = try capture(compute)
        let executor = Executor(compute: compute, statements: statements)
        try executor.run()
    }

    @MainActor
    private final class CaptureState {
        var stack: [[CPUStatement]] = [[]]

        var current: [CPUStatement] {
            get { stack[stack.count - 1] }
            set { stack[stack.count - 1] = newValue }
        }

        func append(_ statement: CPUStatement) {
            stack[stack.count - 1].append(statement)
        }
    }

    private static func installCaptureHandler(on builder: NodeBuilder, state: CaptureState) {
        builder.captureHandler = { node, _, builder in
            if let assign = node as? AssignNode {
                state.append(.assign(assign))
                return ""
            }
            if let atomic = node as? AtomicFunctionNode {
                state.append(.atomic(atomic))
                return ""
            }
            if let barrier = node as? BarrierNode {
                state.append(.barrier(barrier.scope))
                return ""
            }
            if let store = node as? StorageTextureNode, store.storeNode != nil {
                state.append(.textureStore(store))
                return ""
            }
            if let variable = node as? VarNode {
                state.append(.declareVar(variable))
                return ""
            }
            if let ifNode = node as? IfNode {
                var body: [CPUStatement] = []
                state.stack.append(body)
                ifNode.bodyBlock(builder)
                body = state.stack.removeLast()
                var elseBody: [CPUStatement] = []
                if let elseBlock = ifNode.elseBlock {
                    state.stack.append(elseBody)
                    elseBlock(builder)
                    elseBody = state.stack.removeLast()
                }
                state.append(.ifStatement(ifNode, body, elseBody))
                return ""
            }
            if let loopNode = node as? LoopNode {
                let indexNode = ParameterNode(type: "int", name: loopNode.indexName)
                var body: [CPUStatement] = []
                state.stack.append(body)
                loopNode.body(indexNode, builder)
                body = state.stack.removeLast()
                state.append(
                    .loop(
                        CPULoop(
                            indexNode: indexNode,
                            startNode: loopNode.startNode,
                            endNode: loopNode.endNode,
                            condition: loopNode.condition,
                            whileCondition: loopNode.whileCondition,
                            body: body,
                        )
                    )
                )
                return ""
            }
            if let call = node as? FunctionCallNode {
                state.append(.call(call))
                return ""
            }
            return nil
        }
    }

    private static func capture(_ compute: ComputeNode) throws -> [CPUStatement] {
        let builder = NodeBuilder()
        let state = CaptureState()
        builder.setShaderStage(.compute)
        installCaptureHandler(on: builder, state: state)

        let root = compute.computeNode
        if let call = root as? FunctionCallNode {
            let function = call.functionNode
            guard function.inputs.isEmpty, call.arguments.isEmpty, let body = function.bodyBuilder else {
                throw ComputeNodeError.unsupported(
                    "The CPU compute interpreter supports zero-argument Fn bodies only."
                )
            }
            let result = body([], builder)
            if result.getNodeType(builder) != "void" {
                _ = builder.build(result, "void")
            }
        } else if let function = root as? FunctionNode {
            guard function.inputs.isEmpty, let body = function.bodyBuilder else {
                throw ComputeNodeError.unsupported(
                    "The CPU compute interpreter supports zero-argument Fn bodies only."
                )
            }
            let result = body([], builder)
            if result.getNodeType(builder) != "void" {
                _ = builder.build(result, "void")
            }
        } else {
            let snippet = builder.build(root, "void")
            if !snippet.isEmpty, state.current.isEmpty {
                // Direct expression roots have no effect in the CPU reference path.
            }
        }
        return state.current
    }

    private static func captureFunction(_ function: FunctionNode) throws -> CPUCapturedFunction {
        guard function.nativeCode == nil else {
            throw ComputeNodeError.unsupported(
                "The CPU compute interpreter cannot execute native function \(function.name)."
            )
        }
        guard let body = function.bodyBuilder else {
            throw ComputeNodeError.unsupported(
                "The CPU compute interpreter cannot execute function \(function.name) without a node body."
            )
        }
        let builder = NodeBuilder()
        let state = CaptureState()
        builder.setShaderStage(.compute)
        installCaptureHandler(on: builder, state: state)
        let parameters = function.inputs.map { ParameterNode(type: $0.type, name: $0.name) }
        let returnNode = body(parameters, builder)
        return CPUCapturedFunction(
            function: function,
            parameters: parameters,
            statements: state.current,
            returnNode: returnNode,
        )
    }

    @MainActor
    private final class Executor {
        let compute: ComputeNode
        let statements: [CPUStatement]
        let typeBuilder = NodeBuilder()
        var capturedFunctions: [ObjectIdentifier: CPUCapturedFunction] = [:]
        var callDepth = 0

        init(compute: ComputeNode, statements: [CPUStatement]) {
            self.compute = compute
            self.statements = statements
        }

        func run() throws {
            let wg = compute.workgroupSize
            let dispatch = compute.dispatchWorkgroups
            let numWorkgroups = (
                UInt32(dispatch[0]),
                UInt32(dispatch[1]),
                UInt32(dispatch[2]),
            )
            let workgroupSize = (
                UInt32(wg[0]),
                UInt32(wg[1]),
                UInt32(wg[2]),
            )
            let localCount = wg[0] * wg[1] * wg[2]
            let cpuSubgroupSize = max(1, min(32, localCount))

            for wz in 0..<dispatch[2] {
                for wy in 0..<dispatch[1] {
                    for wx in 0..<dispatch[0] {
                        let workgroupState = CPUWorkgroupState()
                        var lanes: [CPULaneState] = []
                        lanes.reserveCapacity(localCount)
                        for localIndex in 0..<localCount {
                            let lx = UInt32(localIndex % wg[0])
                            let ly = UInt32((localIndex / wg[0]) % wg[1])
                            let lz = UInt32(localIndex / (wg[0] * wg[1]))
                            let gx = UInt32(wx) * UInt32(wg[0]) + lx
                            let gy = UInt32(wy) * UInt32(wg[1]) + ly
                            let gz = UInt32(wz) * UInt32(wg[2]) + lz
                            let instanceIndex =
                                gx
                                + gy * (UInt32(wg[0]) * numWorkgroups.0)
                                + gz * (UInt32(wg[0]) * numWorkgroups.0) * (UInt32(wg[1]) * numWorkgroups.1)
                            let lane = CPULaneState(
                                workgroupState: workgroupState,
                                localIndex: localIndex,
                                localId: (lx, ly, lz),
                                workgroupId: (UInt32(wx), UInt32(wy), UInt32(wz)),
                                globalId: (gx, gy, gz),
                                instanceIndex: instanceIndex,
                                numWorkgroups: numWorkgroups,
                                workgroupSize: workgroupSize,
                                subgroupSize: UInt32(cpuSubgroupSize),
                                subgroupIndex: UInt32(localIndex / cpuSubgroupSize),
                                invocationSubgroupIndex: UInt32(localIndex % cpuSubgroupSize),
                                statements: statements,
                            )
                            if let count = compute.count, instanceIndex >= UInt32(max(0, count)) {
                                lane.state = .done
                            }
                            lanes.append(lane)
                        }
                        try runWorkgroup(lanes: lanes)
                    }
                }
            }
        }

        private func runWorkgroup(lanes: [CPULaneState]) throws {
            while true {
                for lane in lanes where isRunning(lane.state) {
                    try advance(lane)
                }
                let active = lanes.filter { !isDone($0.state) }
                if active.isEmpty { return }

                let barrierLanes = active.filter {
                    if case .barrier = $0.state { return true }
                    return false
                }
                let subgroupLanes = active.filter {
                    if case .subgroup = $0.state { return true }
                    return false
                }

                if !subgroupLanes.isEmpty {
                    let groups = Dictionary(
                        grouping: subgroupLanes,
                        by: { lane -> SubgroupTaskKey in
                            switch lane.state {
                            case .subgroup(_, let key):
                                return SubgroupTaskKey(subgroupIndex: lane.subgroupIndex, statement: key)
                            default:
                                return SubgroupTaskKey(
                                    subgroupIndex: lane.subgroupIndex,
                                    statement: ObjectIdentifier(lane),
                                )
                            }
                        },
                    )
                    let orderedKeys = groups.keys.sorted { a, b in
                        if a.subgroupIndex != b.subgroupIndex { return a.subgroupIndex < b.subgroupIndex }
                        return a.statement.hashValue < b.statement.hashValue
                    }
                    for key in orderedKeys {
                        guard let group = groups[key], let first = group.first else { continue }
                        guard case .subgroup(let statement, _) = first.state else { continue }
                        let ordered = group.sorted {
                            $0.invocationSubgroupIndex < $1.invocationSubgroupIndex
                        }
                        try executeStatementsWithSubgroup(statement, lanes: ordered)
                        for lane in group {
                            resumePastSync(lane)
                            lane.state = .running
                        }
                    }
                    continue
                }

                if !barrierLanes.isEmpty {
                    guard barrierLanes.count == active.count else {
                        throw ComputeNodeError.unsupported(
                            "The compute kernel reached an unschedulable synchronization state."
                        )
                    }
                    let scopes = Set(
                        barrierLanes.map { lane -> String in
                            if case .barrier(let scope) = lane.state { return scope }
                            return ""
                        }
                    )
                    guard scopes.count == 1 else {
                        throw ComputeNodeError.unsupported(
                            "Divergent barrier scopes in the same workgroup are not supported."
                        )
                    }
                    for lane in barrierLanes {
                        resumePastSync(lane)
                        lane.state = .running
                    }
                    continue
                }

                throw ComputeNodeError.unsupported(
                    "The compute kernel reached an unschedulable synchronization state."
                )
            }
        }

        private struct SubgroupTaskKey: Hashable {
            let subgroupIndex: UInt32
            let statement: ObjectIdentifier
        }

        private func isRunning(_ state: LaneState) -> Bool {
            if case .running = state { return true }
            return false
        }

        private func isDone(_ state: LaneState) -> Bool {
            if case .done = state { return true }
            return false
        }

        private func resumePastSync(_ lane: CPULaneState) {
            guard !lane.frames.isEmpty else { return }
            lane.frames[lane.frames.count - 1].index += 1
        }

        private func advance(_ lane: CPULaneState) throws {
            while true {
                guard !lane.frames.isEmpty else {
                    lane.state = .done
                    return
                }
                let frameIndex = lane.frames.count - 1
                if lane.frames[frameIndex].index >= lane.frames[frameIndex].statements.count {
                    if var runtime = lane.frames[frameIndex].loop {
                        if try advanceLoopRuntime(&runtime, lane: lane) {
                            lane.frames[frameIndex].loop = runtime
                            lane.frames[frameIndex].index = 0
                            continue
                        }
                    }
                    lane.frames.removeLast()
                    continue
                }
                let statement = lane.frames[frameIndex].statements[lane.frames[frameIndex].index]
                switch statement {
                case .ifStatement(let ifNode, let body, let elseBody):
                    lane.frames[frameIndex].index += 1
                    if containsSubgroup(ifNode.conditionNode) {
                        throw ComputeNodeError.unsupported(
                            "Subgroup operations in an if condition are not supported by the CPU interpreter."
                        )
                    }
                    let condition = try eval(ifNode.conditionNode, lane: lane)
                    if condition.boolValue(at: 0) {
                        if !body.isEmpty {
                            lane.frames.append(CPUFrame(statements: body, index: 0))
                        }
                    } else if !elseBody.isEmpty {
                        lane.frames.append(CPUFrame(statements: elseBody, index: 0))
                    }
                    continue
                case .loop(let loop):
                    lane.frames[frameIndex].index += 1
                    if let runtime = try enterLoop(loop, lane: lane) {
                        lane.frames.append(CPUFrame(statements: loop.body, index: 0, loop: runtime))
                    }
                    continue
                case .barrier(let scope):
                    lane.state = .barrier(scope)
                    return
                case .call(let call):
                    if containsSubgroup(call) {
                        lane.state = .subgroup(statement, ObjectIdentifier(call))
                        return
                    }
                    _ = try evalFunctionCall(call, lane: lane, subgroup: nil)
                    lane.frames[frameIndex].index += 1
                case .assign(let assign):
                    if containsSubgroup(assign) {
                        lane.state = .subgroup(statement, ObjectIdentifier(assign))
                        return
                    }
                    try executeAssign(assign, lane: lane)
                    lane.frames[frameIndex].index += 1
                case .atomic(let atomic):
                    if containsSubgroup(atomic) {
                        lane.state = .subgroup(statement, ObjectIdentifier(atomic))
                        return
                    }
                    _ = try executeAtomic(atomic, lane: lane)
                    lane.frames[frameIndex].index += 1
                case .textureStore(let store):
                    if containsSubgroup(store) {
                        lane.state = .subgroup(statement, ObjectIdentifier(store))
                        return
                    }
                    try executeTextureStore(store, lane: lane)
                    lane.frames[frameIndex].index += 1
                case .declareVar(let variable):
                    if containsSubgroup(variable) {
                        lane.state = .subgroup(statement, ObjectIdentifier(variable))
                        return
                    }
                    let value = try eval(variable.node, lane: lane)
                    lane.declareVariable(
                        value.converted(to: variable.getNodeType(typeBuilder)),
                        forKey: ObjectIdentifier(variable),
                    )
                    lane.frames[frameIndex].index += 1
                }
            }
        }

        // MARK: Loops

        private func enterLoop(_ loop: CPULoop, lane: CPULaneState) throws -> CPULoopRuntime? {
            if let whileCondition = loop.whileCondition {
                let condition = try eval(whileCondition, lane: lane)
                guard condition.boolValue(at: 0) else { return nil }
                bindLoopIndex(loop, index: 0, lane: lane)
                return CPULoopRuntime(loop: loop, index: 0, iterations: 1)
            }
            let start = try loop.startNode.map { try eval($0, lane: lane).intValue(at: 0) } ?? 0
            let end = try loop.endNode.map { try eval($0, lane: lane).intValue(at: 0) } ?? 0
            let op = loop.condition.isEmpty ? "<" : loop.condition
            guard compareInt(start, end, op: op) else { return nil }
            bindLoopIndex(loop, index: start, lane: lane)
            return CPULoopRuntime(loop: loop, index: start, iterations: 1)
        }

        private func advanceLoopRuntime(_ runtime: inout CPULoopRuntime, lane: CPULaneState) throws -> Bool {
            if let whileCondition = runtime.loop.whileCondition {
                let condition = try eval(whileCondition, lane: lane)
                guard condition.boolValue(at: 0) else { return false }
                runtime.iterations += 1
                guard runtime.iterations <= 1_000_000 else {
                    throw ComputeNodeError.unsupported(
                        "A compute loop exceeded the CPU interpreter iteration limit."
                    )
                }
                bindLoopIndex(runtime.loop, index: runtime.index, lane: lane)
                return true
            }
            let op = runtime.loop.condition.isEmpty ? "<" : runtime.loop.condition
            let delta: Int32 = op.contains("<") ? 1 : -1
            runtime.index = runtime.index &+ delta
            let end = try runtime.loop.endNode.map { try eval($0, lane: lane).intValue(at: 0) } ?? 0
            guard compareInt(runtime.index, end, op: op) else { return false }
            runtime.iterations += 1
            guard runtime.iterations <= 1_000_000 else {
                throw ComputeNodeError.unsupported(
                    "A compute loop exceeded the CPU interpreter iteration limit."
                )
            }
            bindLoopIndex(runtime.loop, index: runtime.index, lane: lane)
            return true
        }

        private func bindLoopIndex(_ loop: CPULoop, index: Int32, lane: CPULaneState) {
            lane.setVariable(ComputeValue.int(index), forKey: ObjectIdentifier(loop.indexNode))
        }

        private func compareInt(_ a: Int32, _ b: Int32, op: String) -> Bool {
            switch op {
            case "<=": return a <= b
            case ">=": return a >= b
            case ">": return a > b
            case "==": return a == b
            case "!=": return a != b
            default: return a < b
            }
        }

        // MARK: Synchronous blocks

        private func executeSyncStatements(_ statements: [CPUStatement], lane: CPULaneState) throws {
            var frames: [CPUFrame] = [CPUFrame(statements: statements, index: 0)]
            while !frames.isEmpty {
                let frameIndex = frames.count - 1
                if frames[frameIndex].index >= frames[frameIndex].statements.count {
                    if var runtime = frames[frameIndex].loop {
                        if try advanceLoopRuntime(&runtime, lane: lane) {
                            frames[frameIndex].loop = runtime
                            frames[frameIndex].index = 0
                            continue
                        }
                    }
                    frames.removeLast()
                    continue
                }
                let statement = frames[frameIndex].statements[frames[frameIndex].index]
                switch statement {
                case .ifStatement(let ifNode, let body, let elseBody):
                    frames[frameIndex].index += 1
                    if containsSubgroup(ifNode.conditionNode) {
                        throw ComputeNodeError.unsupported(
                            "Subgroup operations inside nested function calls are not supported by the CPU interpreter."
                        )
                    }
                    let condition = try eval(ifNode.conditionNode, lane: lane)
                    if condition.boolValue(at: 0) {
                        if !body.isEmpty {
                            frames.append(CPUFrame(statements: body, index: 0))
                        }
                    } else if !elseBody.isEmpty {
                        frames.append(CPUFrame(statements: elseBody, index: 0))
                    }
                    continue
                case .loop(let loop):
                    frames[frameIndex].index += 1
                    if let runtime = try enterLoop(loop, lane: lane) {
                        frames.append(CPUFrame(statements: loop.body, index: 0, loop: runtime))
                    }
                    continue
                case .barrier:
                    throw ComputeNodeError.unsupported(
                        "Barriers inside nested function calls are not supported by the CPU interpreter."
                    )
                case .call(let call):
                    if containsSubgroup(call) {
                        throw ComputeNodeError.unsupported(
                            "Subgroup operations inside nested function calls are not supported by the CPU interpreter."
                        )
                    }
                    _ = try evalFunctionCall(call, lane: lane, subgroup: nil)
                    frames[frameIndex].index += 1
                case .assign(let assign):
                    if containsSubgroup(assign) {
                        throw ComputeNodeError.unsupported(
                            "Subgroup operations inside nested function calls are not supported by the CPU interpreter."
                        )
                    }
                    try executeAssign(assign, lane: lane)
                    frames[frameIndex].index += 1
                case .atomic(let atomic):
                    if containsSubgroup(atomic) {
                        throw ComputeNodeError.unsupported(
                            "Subgroup operations inside nested function calls are not supported by the CPU interpreter."
                        )
                    }
                    _ = try executeAtomic(atomic, lane: lane)
                    frames[frameIndex].index += 1
                case .textureStore(let store):
                    if containsSubgroup(store) {
                        throw ComputeNodeError.unsupported(
                            "Subgroup operations inside nested function calls are not supported by the CPU interpreter."
                        )
                    }
                    try executeTextureStore(store, lane: lane)
                    frames[frameIndex].index += 1
                case .declareVar(let variable):
                    if containsSubgroup(variable) {
                        throw ComputeNodeError.unsupported(
                            "Subgroup operations inside nested function calls are not supported by the CPU interpreter."
                        )
                    }
                    let value = try eval(variable.node, lane: lane)
                    lane.declareVariable(
                        value.converted(to: variable.getNodeType(typeBuilder)),
                        forKey: ObjectIdentifier(variable),
                    )
                    frames[frameIndex].index += 1
                }
            }
        }

        private func evalFunctionCall(
            _ call: FunctionCallNode,
            lane: CPULaneState,
            subgroup: [CPULaneState]?,
        ) throws -> ComputeValue {
            let function = call.functionNode
            let captured = try capturedFunction(function)
            guard callDepth < 64 else {
                throw ComputeNodeError.unsupported(
                    "Nested function calls exceeded the CPU interpreter call depth limit."
                )
            }
            let argumentNodes: [Node]
            if call.arguments.isEmpty && !call.parameters.isEmpty {
                argumentNodes = function.inputs.compactMap { call.parameters[$0.name] }
            } else {
                argumentNodes = call.arguments
            }
            var arguments: [ComputeValue] = []
            arguments.reserveCapacity(function.inputs.count)
            for (index, input) in function.inputs.enumerated() {
                if index < argumentNodes.count {
                    let value = try eval(argumentNodes[index], lane: lane, subgroup: subgroup)
                    arguments.append(value.converted(to: input.type))
                } else {
                    arguments.append(ComputeValue.zero(input.type))
                }
            }
            callDepth += 1
            defer { callDepth -= 1 }
            lane.pushScope()
            defer { lane.popScope() }
            for (index, parameter) in captured.parameters.enumerated() where index < arguments.count {
                lane.declareVariable(arguments[index], forKey: ObjectIdentifier(parameter))
            }
            try executeSyncStatements(captured.statements, lane: lane)
            if function.returnType == "void" {
                return ComputeValue.zero("void")
            }
            let result = try eval(captured.returnNode, lane: lane, subgroup: nil)
            return result.converted(to: function.returnType)
        }

        private func capturedFunction(_ function: FunctionNode) throws -> CPUCapturedFunction {
            let key = ObjectIdentifier(function)
            if let existing = capturedFunctions[key] { return existing }
            let captured = try ComputeCPUExecutor.captureFunction(function)
            capturedFunctions[key] = captured
            return captured
        }

        private func executeStatementsWithSubgroup(_ statement: CPUStatement, lanes: [CPULaneState]) throws {
            switch statement {
            case .assign(let assign):
                var values: [ObjectIdentifier: ComputeValue] = [:]
                for lane in lanes {
                    values[ObjectIdentifier(lane)] = try eval(assign.sourceNode, lane: lane, subgroup: lanes)
                }
                for lane in lanes {
                    if let value = values[ObjectIdentifier(lane)] {
                        try assignValue(to: assign.targetNode, value: value, lane: lane)
                    }
                }
            case .atomic(let atomic):
                for lane in lanes {
                    _ = try executeAtomic(atomic, lane: lane, subgroup: lanes)
                }
            case .textureStore(let store):
                for lane in lanes {
                    try executeTextureStore(store, lane: lane, subgroup: lanes)
                }
            case .declareVar(let variable):
                for lane in lanes {
                    let value = try eval(variable.node, lane: lane, subgroup: lanes)
                    lane.declareVariable(
                        value.converted(to: variable.getNodeType(typeBuilder)),
                        forKey: ObjectIdentifier(variable),
                    )
                }
            case .call(let call):
                for lane in lanes {
                    _ = try evalFunctionCall(call, lane: lane, subgroup: lanes)
                }
            default:
                throw ComputeNodeError.unsupported(
                    "This statement cannot contain a subgroup operation in the CPU interpreter."
                )
            }
        }

        private func containsSubgroup(_ node: Node) -> Bool {
            var found = false
            node.traverse { candidate in
                if candidate is SubgroupFunctionNode { found = true }
            }
            return found
        }

        // MARK: Statement execution

        private func executeAssign(_ assign: AssignNode, lane: CPULaneState) throws {
            let value = try eval(assign.sourceNode, lane: lane)
            try assignValue(to: assign.targetNode, value: value, lane: lane)
        }

        private func assignValue(to target: Node, value: ComputeValue, lane: CPULaneState) throws {
            if let element = target as? StorageArrayElementNode {
                let index = Int(try eval(element.indexNode, lane: lane).uintValue(at: 0))
                let type = element.getNodeType(typeBuilder)
                let converted = value.converted(to: type)
                writeStorage(element.storageBufferNode, elementIndex: index, value: converted)
                return
            }
            if let element = target as? WorkgroupInfoElementNode {
                let index = Int(try eval(element.indexNode, lane: lane).uintValue(at: 0))
                let type = element.getNodeType(typeBuilder)
                let converted = value.converted(to: type)
                writeShared(element.workgroupInfoNode, elementIndex: index, value: converted, lane: lane)
                return
            }
            if let member = target as? MemberNode {
                guard let variable = member.node as? VarNode else {
                    throw ComputeNodeError.unsupported(
                        "The CPU compute interpreter can assign struct members only on variable nodes."
                    )
                }
                var source = try eval(member.node, lane: lane)
                guard var fields = source.fields else {
                    throw ComputeNodeError.unsupported(
                        "The CPU compute interpreter cannot assign to \(member.memberName) on a non-struct value."
                    )
                }
                let memberType = member.getNodeType(typeBuilder)
                fields[member.memberName] = value.converted(to: memberType == "void" ? "float" : memberType)
                source.fields = fields
                lane.setVariable(source, forKey: ObjectIdentifier(variable))
                return
            }
            if let variable = target as? VarNode {
                let type = variable.getNodeType(typeBuilder)
                lane.setVariable(value.converted(to: type), forKey: ObjectIdentifier(variable))
                return
            }
            throw ComputeNodeError.unsupported(
                "The CPU compute interpreter cannot assign to \(target.type)."
            )
        }

        private func executeAtomic(
            _ atomic: AtomicFunctionNode,
            lane: CPULaneState,
            subgroup: [CPULaneState]? = nil,
        ) throws -> ComputeValue {
            let pointerType = atomic.getInputType(typeBuilder)
            let current = try readPointer(atomic.pointerNode, lane: lane, subgroup: subgroup)
            let operand = try atomic.valueNode.map {
                try eval($0, lane: lane, subgroup: subgroup)
            }
            var result = current
            switch atomic.method {
            case AtomicFunctionNode.atomicLoad:
                return current.converted(to: pointerType)
            case AtomicFunctionNode.atomicStore:
                if let operand {
                    try writePointer(atomic.pointerNode, value: operand.converted(to: pointerType), lane: lane)
                }
                return current
            case AtomicFunctionNode.atomicAdd:
                result = binaryScalar(current, operand, pointerType, op: "+")
            case AtomicFunctionNode.atomicSub:
                result = binaryScalar(current, operand, pointerType, op: "-")
            case AtomicFunctionNode.atomicMax:
                result = binaryScalar(current, operand, pointerType, op: "max")
            case AtomicFunctionNode.atomicMin:
                result = binaryScalar(current, operand, pointerType, op: "min")
            case AtomicFunctionNode.atomicAnd:
                result = binaryScalar(current, operand, pointerType, op: "&")
            case AtomicFunctionNode.atomicOr:
                result = binaryScalar(current, operand, pointerType, op: "|")
            case AtomicFunctionNode.atomicXor:
                result = binaryScalar(current, operand, pointerType, op: "^")
            default:
                throw ComputeNodeError.unsupported("Unknown atomic method \(atomic.method).")
            }
            try writePointer(atomic.pointerNode, value: result, lane: lane)
            return current.converted(to: pointerType)
        }

        private func executeTextureStore(
            _ node: StorageTextureNode,
            lane: CPULaneState,
            subgroup: [CPULaneState]? = nil,
        ) throws {
            guard let storeNode = node.storeNode else { return }
            guard let texture = node.storageTexture else {
                throw ComputeNodeError.invalidBinding("StorageTextureNode has no storage texture.")
            }
            let uv = try eval(node.uvNode, lane: lane, subgroup: subgroup)
            let x = Int(uv.uintValue(at: 0))
            let y = uv.length > 1 ? Int(uv.uintValue(at: 1)) : 0
            let width = texture.storageWidth
            let height = texture.storageHeight
            guard x >= 0, x < width, y >= 0, y < height else { return }
            let value = try eval(storeNode, lane: lane, subgroup: subgroup).converted(to: "vec4")
            let base = (y * width + x) * 4
            for component in 0..<4 {
                texture.texels[base + component] = value.floatValue(at: component)
            }
        }

        // MARK: Storage and shared memory

        private func readPointer(
            _ pointer: Node,
            lane: CPULaneState,
            subgroup: [CPULaneState]? = nil,
        ) throws -> ComputeValue {
            if let element = pointer as? StorageArrayElementNode {
                let index = Int(try eval(element.indexNode, lane: lane, subgroup: subgroup).uintValue(at: 0))
                return readStorage(element.storageBufferNode, elementIndex: index)
            }
            if let element = pointer as? WorkgroupInfoElementNode {
                let index = Int(try eval(element.indexNode, lane: lane, subgroup: subgroup).uintValue(at: 0))
                return readShared(element.workgroupInfoNode, elementIndex: index, lane: lane)
            }
            throw ComputeNodeError.unsupported("Atomic pointer must be a buffer or workgroup element.")
        }

        private func writePointer(_ pointer: Node, value: ComputeValue, lane: CPULaneState) throws {
            if let element = pointer as? StorageArrayElementNode {
                let index = Int(try eval(element.indexNode, lane: lane).uintValue(at: 0))
                writeStorage(element.storageBufferNode, elementIndex: index, value: value)
                return
            }
            if let element = pointer as? WorkgroupInfoElementNode {
                let index = Int(try eval(element.indexNode, lane: lane).uintValue(at: 0))
                writeShared(element.workgroupInfoNode, elementIndex: index, value: value, lane: lane)
                return
            }
            throw ComputeNodeError.unsupported("Atomic pointer must be a buffer or workgroup element.")
        }

        private func readStorage(_ node: StorageBufferNode, elementIndex: Int) -> ComputeValue {
            let type = node.bufferType
            let length = max(1, getLengthFromType(type))
            let stride = node.value.byteStride
            let base = elementIndex * stride
            var words: [UInt32] = []
            for component in 0..<length {
                let offset = base + component * 4
                guard offset >= 0, offset + 4 <= node.value.bytes.count else {
                    words.append(0)
                    continue
                }
                let b0 = UInt32(node.value.bytes[offset])
                let b1 = UInt32(node.value.bytes[offset + 1]) << 8
                let b2 = UInt32(node.value.bytes[offset + 2]) << 16
                let b3 = UInt32(node.value.bytes[offset + 3]) << 24
                words.append(b0 | b1 | b2 | b3)
            }
            return ComputeValue(type: type, bits: words)
        }

        private func writeStorage(_ node: StorageBufferNode, elementIndex: Int, value: ComputeValue) {
            let type = node.bufferType
            let length = max(1, getLengthFromType(type))
            let stride = node.value.byteStride
            let base = elementIndex * stride
            let converted = value.converted(to: type)
            for component in 0..<length {
                let offset = base + component * 4
                guard offset >= 0, offset + 4 <= node.value.bytes.count else { continue }
                let word = converted.bits[min(component, converted.bits.count - 1)].littleEndian
                withUnsafeBytes(of: word) { source in
                    for index in 0..<4 {
                        node.value.bytes[offset + index] = source[index]
                    }
                }
            }
            node.value.version += 1
        }

        private func readShared(_ node: WorkgroupInfoNode, elementIndex: Int, lane: CPULaneState) -> ComputeValue {
            let state = lane.workgroupState.array(for: node)
            let length = max(1, getLengthFromType(node.bufferType))
            let base = elementIndex * length
            var words: [UInt32] = []
            for component in 0..<length {
                let index = base + component
                words.append(index >= 0 && index < state.bits.count ? state.bits[index] : 0)
            }
            return ComputeValue(type: node.bufferType, bits: words)
        }

        private func writeShared(
            _ node: WorkgroupInfoNode,
            elementIndex: Int,
            value: ComputeValue,
            lane: CPULaneState,
        ) {
            let state = lane.workgroupState.array(for: node)
            let length = max(1, getLengthFromType(node.bufferType))
            let base = elementIndex * length
            let converted = value.converted(to: node.bufferType)
            for component in 0..<length {
                let index = base + component
                guard index >= 0, index < state.bits.count else { continue }
                state.bits[index] = converted.bits[min(component, converted.bits.count - 1)]
            }
        }

        // MARK: Expression evaluation

        private func eval(
            _ node: Node,
            lane: CPULaneState,
            subgroup: [CPULaneState]? = nil,
        ) throws -> ComputeValue {
            if let const = node as? ConstNode {
                let type = const.getNodeType(typeBuilder)
                return ComputeValue.fromAny(const.value, type: type)
            }
            if let parameter = node as? ParameterNode {
                let key = ObjectIdentifier(parameter)
                if let value = lane.lookupVariable(key) { return value }
                return ComputeValue.zero(parameter.getNodeType(typeBuilder))
            }
            if let structNode = node as? StructNode {
                let typeName = structNode.getNodeType(typeBuilder)
                var fields: [String: ComputeValue] = [:]
                for member in structNode.structTypeNode.membersLayout {
                    if let valueNode = structNode.values[member.name] {
                        fields[member.name] = try eval(valueNode, lane: lane, subgroup: subgroup)
                            .converted(to: member.type)
                    } else {
                        fields[member.name] = ComputeValue.zero(member.type)
                    }
                }
                return ComputeValue(type: typeName, bits: [], fields: fields)
            }
            if let member = node as? MemberNode {
                let source = try eval(member.node, lane: lane, subgroup: subgroup)
                if let fields = source.fields, let value = fields[member.memberName] {
                    return value
                }
                let memberType = member.getNodeType(typeBuilder)
                return ComputeValue.zero(memberType)
            }
            if let matrixConstructor = node as? MatrixConstructorNode {
                let type = matrixConstructor.valueType == "color" ? "vec3" : matrixConstructor.valueType
                guard ComputeValue.isMatrixType(type), let size = ComputeValue.matrixSize(type) else {
                    throw ComputeNodeError.unsupported(
                        "The CPU compute interpreter cannot construct matrix type \(type)."
                    )
                }
                let columnType = ComputeValue.vectorType(length: size, kind: "float")
                var bits: [UInt32] = []
                bits.reserveCapacity(size * size)
                for column in matrixConstructor.columns {
                    let value = try eval(column, lane: lane, subgroup: subgroup).converted(to: columnType)
                    for index in 0..<size {
                        bits.append(value.bits[min(index, value.bits.count - 1)])
                    }
                }
                let expected = size * size
                while bits.count < expected { bits.append(CGFloat(0).floatBitPattern) }
                if bits.count > expected { bits = Array(bits.prefix(expected)) }
                return ComputeValue(type: type, bits: bits)
            }
            if let node2 = node as? Vector2Node {
                if let value = node2.value {
                    return ComputeValue.fromAny(value, type: "vec2")
                }
                return try evalConstructor("vec2", components: node2.components, lane: lane, subgroup: subgroup)
            }
            if let node3 = node as? Vector3Node {
                if let value = node3.value {
                    return ComputeValue.fromAny(value, type: "vec3")
                }
                return try evalConstructor("vec3", components: node3.components, lane: lane, subgroup: subgroup)
            }
            if let node4 = node as? Vector4Node {
                if let value = node4.value {
                    return ComputeValue.fromAny(value, type: "vec4")
                }
                return try evalConstructor("vec4", components: node4.components, lane: lane, subgroup: subgroup)
            }
            if let typed = node as? TypedVectorNode {
                return try evalConstructor(
                    typed.valueType,
                    components: typed.components,
                    lane: lane,
                    subgroup: subgroup,
                )
            }
            if let split = node as? SplitNode {
                let source = try eval(split.node, lane: lane, subgroup: subgroup)
                let indices = split.components.map { character -> Int in
                    switch character {
                    case "x": return 0
                    case "y": return 1
                    case "z": return 2
                    case "w": return 3
                    default: return 0
                    }
                }
                let kind = ComputeValue.componentKind(source.type)
                let bits = indices.map { source.bits[min($0, source.bits.count - 1)] }
                let type = bits.count <= 1 ? kind : ComputeValue.vectorType(length: bits.count, kind: kind)
                return ComputeValue(type: type, bits: bits)
            }
            if let op = node as? OperatorNode {
                return try evalOperator(op, lane: lane, subgroup: subgroup)
            }
            if let math = node as? MathNode {
                return try evalMath(math, lane: lane, subgroup: subgroup)
            }
            if let convert = node as? ConvertNode {
                let value = try eval(convert.node, lane: lane, subgroup: subgroup)
                return value.converted(to: convert.getNodeType(typeBuilder))
            }
            if let conditional = node as? ConditionalNode {
                return try evalConditional(conditional, lane: lane, subgroup: subgroup)
            }
            if let atom = node as? AtomicFunctionNode {
                return try executeAtomic(atom, lane: lane, subgroup: subgroup)
            }
            if let variable = node as? VarNode {
                let key = ObjectIdentifier(variable)
                if let existing = lane.lookupVariable(key) { return existing }
                let value = try eval(variable.node, lane: lane, subgroup: subgroup)
                    .converted(to: variable.getNodeType(typeBuilder))
                lane.declareVariable(value, forKey: key)
                return value
            }
            if let element = node as? StorageArrayElementNode {
                let index = Int(try eval(element.indexNode, lane: lane, subgroup: subgroup).uintValue(at: 0))
                return readStorage(element.storageBufferNode, elementIndex: index)
            }
            if let element = node as? WorkgroupInfoElementNode {
                let index = Int(try eval(element.indexNode, lane: lane, subgroup: subgroup).uintValue(at: 0))
                return readShared(element.workgroupInfoNode, elementIndex: index, lane: lane)
            }
            if let element = node as? ArrayElementNode {
                let source = try eval(element.node, lane: lane, subgroup: subgroup)
                let index = Int(try eval(element.indexNode, lane: lane, subgroup: subgroup).intValue(at: 0))
                if source.isMatrix, let size = ComputeValue.matrixSize(source.type) {
                    guard index >= 0, index < size else {
                        return ComputeValue.zero(ComputeValue.vectorType(length: size, kind: "float"))
                    }
                    let columnType = ComputeValue.vectorType(length: size, kind: "float")
                    let bits = (0..<size).map { source.bits[min(index * size + $0, source.bits.count - 1)] }
                    return ComputeValue(type: columnType, bits: bits)
                }
                throw ComputeNodeError.unsupported(
                    "The CPU compute interpreter does not support indexing \(element.node.type)."
                )
            }
            if let textureNode = node as? StorageTextureNode {
                guard textureNode.storeNode == nil, let texture = textureNode.storageTexture else {
                    throw ComputeNodeError.unsupported(
                        "A storage texture store must be built as a statement."
                    )
                }
                let uv = try eval(textureNode.uvNode, lane: lane, subgroup: subgroup)
                let x = Int(uv.uintValue(at: 0))
                let y = uv.length > 1 ? Int(uv.uintValue(at: 1)) : 0
                let width = texture.storageWidth
                let height = texture.storageHeight
                guard x >= 0, x < width, y >= 0, y < height else {
                    return ComputeValue.zero("vec4")
                }
                let base = (y * width + x) * 4
                let bits = (0..<4).map { texture.texels[base + $0].floatBitPattern }
                return ComputeValue(type: "vec4", bits: bits)
            }
            if let builtin = node as? ComputeBuiltinNode {
                return evalBuiltin(builtin, lane: lane)
            }
            if let indexNode = node as? IndexNode {
                return evalIndex(indexNode, lane: lane)
            }
            if let subgroupNode = node as? SubgroupFunctionNode {
                guard let subgroup else {
                    throw ComputeNodeError.unsupported(
                        "Subgroup function \(subgroupNode.method) is outside a uniform subgroup statement."
                    )
                }
                return try evalSubgroup(subgroupNode, lane: lane, subgroup: subgroup)
            }
            if let functionCall = node as? FunctionCallNode {
                return try evalFunctionCall(functionCall, lane: lane, subgroup: subgroup)
            }
            throw ComputeNodeError.unsupported(
                "The CPU compute interpreter does not support \(node.type)."
            )
        }

        private func evalConstructor(
            _ type: String,
            components: [Node],
            lane: CPULaneState,
            subgroup: [CPULaneState]?,
        ) throws -> ComputeValue {
            let targetType = type == "color" ? "vec3" : type
            let kind = ComputeValue.componentKind(targetType)
            let expected = max(1, getLengthFromType(targetType))
            if components.count == 1 {
                let value = try eval(components[0], lane: lane, subgroup: subgroup)
                if value.length == expected {
                    return value.converted(to: targetType)
                }
                if value.length == 1 {
                    let bit = ComputeValue.scalarBits(value.floatValue(at: 0), kind: kind)
                    return ComputeValue(type: targetType, bits: [UInt32](repeating: bit, count: expected))
                }
            }
            var bits: [UInt32] = []
            for component in components {
                let value = try eval(component, lane: lane, subgroup: subgroup)
                for index in 0..<value.length {
                    bits.append(value.componentBits(at: index, kind: kind))
                }
            }
            while bits.count < expected {
                bits.append(ComputeValue.scalarBits(0, kind: kind))
            }
            if bits.count > expected {
                bits = Array(bits.prefix(expected))
            }
            return ComputeValue(type: targetType, bits: bits)
        }

        private func promotedOperandType(_ operands: [Node]) -> String {
            var length = 1
            var kind = "bool"
            var hasAny = false
            var hasFloat = false
            var hasUInt = false
            var hasInt = false
            for node in operands {
                let type = node.getNodeType(typeBuilder)
                let component = ComputeValue.componentKind(type)
                length = max(length, getLengthFromType(type))
                hasAny = true
                if component == "float" { hasFloat = true }
                if component == "uint" { hasUInt = true }
                if component == "int" { hasInt = true }
            }
            if !hasAny { return "float" }
            if hasFloat {
                kind = "float"
            } else if hasUInt {
                kind = "uint"
            } else if hasInt {
                kind = "int"
            } else {
                kind = "bool"
            }
            return ComputeValue.vectorType(length: length, kind: kind)
        }

        private func componentValue(_ value: ComputeValue, at index: Int, type: String) -> UInt32 {
            let kind = ComputeValue.componentKind(type)
            let sourceIndex = value.length == 1 ? 0 : min(index, value.length - 1)
            return value.componentBits(at: sourceIndex, kind: kind)
        }

        private func evalOperator(
            _ node: OperatorNode,
            lane: CPULaneState,
            subgroup: [CPULaneState]?,
        ) throws -> ComputeValue {
            let operatorSymbol = node.op
            let operands = node.operands
            guard let first = operands.first else { return ComputeValue.zero("float") }
            if operatorSymbol == "!" {
                let value = try eval(first, lane: lane, subgroup: subgroup)
                let bits = (0..<value.length).map { value.boolValue(at: $0) ? UInt32(0) : UInt32(1) }
                let type = value.length > 1 ? ComputeValue.vectorType(length: value.length, kind: "bool") : "bool"
                return ComputeValue(type: type, bits: bits)
            }
            if operatorSymbol == "~" {
                let value = try eval(first, lane: lane, subgroup: subgroup)
                let kind = ComputeValue.componentKind(value.type)
                let resultKind = kind == "uint" ? "uint" : "int"
                let bits = value.bits.map { ~$0 }
                let type =
                    value.length > 1 ? ComputeValue.vectorType(length: value.length, kind: resultKind) : resultKind
                return ComputeValue(type: type, bits: bits)
            }
            if operatorSymbol == "&&" || operatorSymbol == "||" || operatorSymbol == "^^" {
                let a = try eval(first, lane: lane, subgroup: subgroup)
                guard operands.count > 1 else { return ComputeValue.bool(a.boolValue(at: 0)) }
                let b = try eval(operands[1], lane: lane, subgroup: subgroup)
                let length = max(a.length, b.length)
                var bits: [UInt32] = []
                for index in 0..<length {
                    let av = a.boolValue(at: min(index, a.length - 1))
                    let bv = b.boolValue(at: min(index, b.length - 1))
                    let result: Bool
                    switch operatorSymbol {
                    case "&&": result = av && bv
                    case "||": result = av || bv
                    default: result = av != bv
                    }
                    bits.append(result ? 1 : 0)
                }
                let type = length > 1 ? ComputeValue.vectorType(length: length, kind: "bool") : "bool"
                return ComputeValue(type: type, bits: bits)
            }
            if operatorSymbol == "==" || operatorSymbol == "!=" || operatorSymbol == "<"
                || operatorSymbol == ">" || operatorSymbol == "<=" || operatorSymbol == ">="
            {
                let operandType = promotedOperandType(operands)
                let a = try eval(first, lane: lane, subgroup: subgroup)
                let b = try eval(operands[1], lane: lane, subgroup: subgroup)
                let length = max(1, getLengthFromType(operandType))
                let kind = ComputeValue.componentKind(operandType)
                var bits: [UInt32] = []
                for index in 0..<length {
                    let aBits = componentValue(a, at: index, type: operandType)
                    let bBits = componentValue(b, at: index, type: operandType)
                    let result: Bool
                    switch kind {
                    case "float":
                        let av = CGFloat(floatBits: aBits)
                        let bv = CGFloat(floatBits: bBits)
                        switch operatorSymbol {
                        case "==": result = av == bv
                        case "!=": result = av != bv
                        case "<": result = av < bv
                        case ">": result = av > bv
                        case "<=": result = av <= bv
                        default: result = av >= bv
                        }
                    case "bool":
                        let av = aBits != 0
                        let bv = bBits != 0
                        switch operatorSymbol {
                        case "==": result = av == bv
                        case "!=": result = av != bv
                        case "<": result = !av && bv
                        case ">": result = av && !bv
                        case "<=": result = !av || bv
                        default: result = av || !bv
                        }
                    case "int":
                        let av = Int32(bitPattern: aBits)
                        let bv = Int32(bitPattern: bBits)
                        switch operatorSymbol {
                        case "==": result = av == bv
                        case "!=": result = av != bv
                        case "<": result = av < bv
                        case ">": result = av > bv
                        case "<=": result = av <= bv
                        default: result = av >= bv
                        }
                    default:
                        let av = aBits
                        let bv = bBits
                        switch operatorSymbol {
                        case "==": result = av == bv
                        case "!=": result = av != bv
                        case "<": result = av < bv
                        case ">": result = av > bv
                        case "<=": result = av <= bv
                        default: result = av >= bv
                        }
                    }
                    bits.append(result ? 1 : 0)
                }
                let type = length > 1 ? ComputeValue.vectorType(length: length, kind: "bool") : "bool"
                return ComputeValue(type: type, bits: bits)
            }

            var values: [ComputeValue] = []
            for operand in operands {
                values.append(try eval(operand, lane: lane, subgroup: subgroup))
            }
            let naturalType = node.getNodeType(typeBuilder)
            let normalizedNatural = naturalType == "color" ? "vec3" : naturalType
            if let matrixResult = try evalMatrixOperator(
                operatorSymbol,
                values: values,
                naturalType: normalizedNatural,
            ) {
                return matrixResult
            }
            let kind: String
            if operatorSymbol == "<<" || operatorSymbol == ">>" || operatorSymbol == "&"
                || operatorSymbol == "|" || operatorSymbol == "^"
            {
                kind = ComputeValue.componentKind(first.getNodeType(typeBuilder)) == "uint" ? "uint" : "int"
            } else {
                kind = ComputeValue.componentKind(normalizedNatural)
            }
            let length = max(1, getLengthFromType(normalizedNatural))
            let operandType = promotedOperandType(operands)
            var bits: [UInt32] = []
            for index in 0..<length {
                if values.count == 1 {
                    let aBits = componentValue(values[0], at: index, type: operandType)
                    switch operatorSymbol {
                    case "-": bits.append(negateBits(aBits, kind: kind))
                    case "+": bits.append(aBits)
                    default: bits.append(aBits)
                    }
                    continue
                }
                var current = componentValue(values[0], at: index, type: operandType)
                for valueIndex in 1..<values.count {
                    let nextType: String
                    if operatorSymbol == "<<" || operatorSymbol == ">>" {
                        nextType = "uint"
                    } else if operatorSymbol == "%" {
                        nextType = operandType
                    } else {
                        nextType = operandType
                    }
                    let next = componentValue(values[valueIndex], at: index, type: nextType)
                    switch operatorSymbol {
                    case "+": current = addBits(current, next, kind: kind)
                    case "-": current = subBits(current, next, kind: kind)
                    case "*": current = mulBits(current, next, kind: kind)
                    case "/": current = divBits(current, next, kind: kind)
                    case "%": current = modBits(current, next, kind: kind, operatorType: normalizedNatural)
                    case "<<": current = shiftLeft(current, next, kind: kind)
                    case ">>": current = shiftRight(current, next, kind: kind)
                    case "&": current = current & next
                    case "|": current = current | next
                    case "^": current = current ^ next
                    default: break
                    }
                }
                bits.append(bitsForResult(current, kind: kind))
            }
            let resultType = length > 1 ? ComputeValue.vectorType(length: length, kind: kind) : kind
            return ComputeValue(type: resultType, bits: bits)
        }

        private func evalMatrixOperator(
            _ op: String,
            values: [ComputeValue],
            naturalType: String,
        ) throws -> ComputeValue? {
            let hasMatrix = values.contains { $0.isMatrix } || ComputeValue.isMatrixType(naturalType)
            guard hasMatrix, let first = values.first else { return nil }
            if values.count == 1 {
                if first.isMatrix {
                    if op == "-" {
                        let bits = first.bits.map { (-CGFloat(floatBits: $0)).floatBitPattern }
                        return ComputeValue(type: first.type, bits: bits)
                    }
                    return first
                }
                return first.converted(to: naturalType)
            }
            var result = first
            for next in values.dropFirst() {
                guard let combined = try applyMatrixBinary(op, result, next) else {
                    throw ComputeNodeError.unsupported(
                        "Matrix operator \(op) with \(result.type) and \(next.type) is not supported by the CPU compute interpreter."
                    )
                }
                result = combined
            }
            if result.type != naturalType && !result.isMatrix {
                return result.converted(to: naturalType)
            }
            return result
        }

        private func applyMatrixBinary(
            _ op: String,
            _ a: ComputeValue,
            _ b: ComputeValue,
        ) throws -> ComputeValue? {
            if let size = ComputeValue.matrixSize(a.type), a.isMatrix {
                if let bSize = ComputeValue.matrixSize(b.type), b.isMatrix {
                    guard size == bSize else { return nil }
                    switch op {
                    case "*":
                        let ae = matrixElements(a, size: size)
                        let be = matrixElements(b, size: size)
                        var ce = [CGFloat](repeating: 0, count: size * size)
                        for column in 0..<size {
                            for row in 0..<size {
                                var sum: CGFloat = 0
                                for k in 0..<size {
                                    sum += ae[k * size + row] * be[column * size + k]
                                }
                                ce[column * size + row] = sum
                            }
                        }
                        return matrixValue(ce, type: a.type, size: size)
                    case "+", "-", "/":
                        let ae = matrixElements(a, size: size)
                        let be = matrixElements(b, size: size)
                        var ce = [CGFloat](repeating: 0, count: size * size)
                        for index in 0..<(size * size) {
                            switch op {
                            case "+": ce[index] = ae[index] + be[index]
                            case "-": ce[index] = ae[index] - be[index]
                            default: ce[index] = ae[index] / be[index]
                            }
                        }
                        return matrixValue(ce, type: a.type, size: size)
                    default:
                        return nil
                    }
                }
                if b.length == 1 {
                    let scalar = b.floatValue(at: 0)
                    let ae = matrixElements(a, size: size)
                    var ce = [CGFloat](repeating: 0, count: size * size)
                    for index in 0..<(size * size) {
                        switch op {
                        case "*": ce[index] = ae[index] * scalar
                        case "+": ce[index] = ae[index] + scalar
                        case "-": ce[index] = ae[index] - scalar
                        case "/": ce[index] = ae[index] / scalar
                        default: return nil
                        }
                    }
                    return matrixValue(ce, type: a.type, size: size)
                }
                if b.length == size && op == "*" {
                    var vector = [CGFloat](repeating: 0, count: size)
                    for index in 0..<size { vector[index] = b.floatValue(at: index) }
                    let ae = matrixElements(a, size: size)
                    var result = [CGFloat](repeating: 0, count: size)
                    for row in 0..<size {
                        var sum: CGFloat = 0
                        for column in 0..<size {
                            sum += ae[column * size + row] * vector[column]
                        }
                        result[row] = sum
                    }
                    let type = ComputeValue.vectorType(length: size, kind: "float")
                    return ComputeValue(type: type, bits: result.map { $0.floatBitPattern })
                }
                return nil
            }
            if let size = ComputeValue.matrixSize(b.type), b.isMatrix {
                if a.length == 1 {
                    let scalar = a.floatValue(at: 0)
                    let be = matrixElements(b, size: size)
                    var ce = [CGFloat](repeating: 0, count: size * size)
                    for index in 0..<(size * size) {
                        switch op {
                        case "*": ce[index] = scalar * be[index]
                        case "+": ce[index] = scalar + be[index]
                        case "-": ce[index] = scalar - be[index]
                        case "/": ce[index] = scalar / be[index]
                        default: return nil
                        }
                    }
                    return matrixValue(ce, type: b.type, size: size)
                }
                if a.length == size && op == "*" {
                    var vector = [CGFloat](repeating: 0, count: size)
                    for index in 0..<size { vector[index] = a.floatValue(at: index) }
                    let be = matrixElements(b, size: size)
                    var result = [CGFloat](repeating: 0, count: size)
                    for column in 0..<size {
                        var sum: CGFloat = 0
                        for row in 0..<size {
                            sum += vector[row] * be[column * size + row]
                        }
                        result[column] = sum
                    }
                    let type = ComputeValue.vectorType(length: size, kind: "float")
                    return ComputeValue(type: type, bits: result.map { $0.floatBitPattern })
                }
                return nil
            }
            return nil
        }

        private func matrixElements(_ value: ComputeValue, size: Int) -> [CGFloat] {
            (0..<(size * size)).map { index in
                let bit = index < value.bits.count ? value.bits[index] : CGFloat(0).floatBitPattern
                return CGFloat(floatBits: bit)
            }
        }

        private func matrixValue(_ elements: [CGFloat], type: String, size: Int) -> ComputeValue {
            var bits = [UInt32](repeating: CGFloat(0).floatBitPattern, count: size * size)
            for index in 0..<min(elements.count, size * size) {
                bits[index] = elements[index].floatBitPattern
            }
            return ComputeValue(type: type, bits: bits)
        }

        private func matrixTranspose(_ value: ComputeValue, size: Int) -> ComputeValue {
            let elements = matrixElements(value, size: size)
            var transposed = [CGFloat](repeating: 0, count: size * size)
            for column in 0..<size {
                for row in 0..<size {
                    transposed[column * size + row] = elements[row * size + column]
                }
            }
            return matrixValue(transposed, type: value.type, size: size)
        }

        private func matrixDeterminant(_ value: ComputeValue, size: Int) -> CGFloat {
            let elements = matrixElements(value, size: size)
            if size == 2 {
                return elements[0] * elements[3] - elements[2] * elements[1]
            }
            if size == 3 {
                var matrix = Matrix3()
                matrix.elements = elements
                return matrix.determinant()
            }
            if size == 4 {
                var matrix = Matrix4()
                matrix.elements = elements
                return matrix.determinant()
            }
            return 0
        }

        private func matrixInverse(_ value: ComputeValue, size: Int) -> ComputeValue {
            let elements = matrixElements(value, size: size)
            if size == 2 {
                let determinant = elements[0] * elements[3] - elements[2] * elements[1]
                if determinant == 0 { return value }
                let inverse = [
                    elements[3] / determinant,
                    -elements[1] / determinant,
                    -elements[2] / determinant,
                    elements[0] / determinant,
                ]
                return matrixValue(inverse, type: value.type, size: size)
            }
            if size == 3 {
                var matrix = Matrix3()
                matrix.elements = elements
                _ = matrix.invert()
                return matrixValue(matrix.elements, type: value.type, size: size)
            }
            if size == 4 {
                var matrix = Matrix4()
                matrix.elements = elements
                _ = matrix.invert()
                return matrixValue(matrix.elements, type: value.type, size: size)
            }
            return value
        }

        private func negateBits(_ value: UInt32, kind: String) -> UInt32 {
            switch kind {
            case "float": return (-CGFloat(floatBits: value)).floatBitPattern
            case "uint": return 0 &- value
            case "int": return UInt32(bitPattern: 0 &- Int32(bitPattern: value))
            default: return value
            }
        }

        private func bitsForResult(_ value: UInt32, kind: String) -> UInt32 {
            value
        }

        private func addBits(_ a: UInt32, _ b: UInt32, kind: String) -> UInt32 {
            switch kind {
            case "float": return (CGFloat(floatBits: a) + CGFloat(floatBits: b)).floatBitPattern
            case "uint": return a &+ b
            case "int": return UInt32(bitPattern: Int32(bitPattern: a) &+ Int32(bitPattern: b))
            default: return a
            }
        }

        private func subBits(_ a: UInt32, _ b: UInt32, kind: String) -> UInt32 {
            switch kind {
            case "float": return (CGFloat(floatBits: a) - CGFloat(floatBits: b)).floatBitPattern
            case "uint": return a &- b
            case "int": return UInt32(bitPattern: Int32(bitPattern: a) &- Int32(bitPattern: b))
            default: return a
            }
        }

        private func mulBits(_ a: UInt32, _ b: UInt32, kind: String) -> UInt32 {
            switch kind {
            case "float": return (CGFloat(floatBits: a) * CGFloat(floatBits: b)).floatBitPattern
            case "uint": return a &* b
            case "int": return UInt32(bitPattern: Int32(bitPattern: a) &* Int32(bitPattern: b))
            default: return a
            }
        }

        private func divBits(_ a: UInt32, _ b: UInt32, kind: String) -> UInt32 {
            switch kind {
            case "float": return (CGFloat(floatBits: a) / CGFloat(floatBits: b)).floatBitPattern
            case "uint": return b == 0 ? 0 : a / b
            case "int":
                let bv = Int32(bitPattern: b)
                return bv == 0 ? 0 : UInt32(bitPattern: Int32(bitPattern: a) / bv)
            default: return a
            }
        }

        private func modBits(_ a: UInt32, _ b: UInt32, kind: String, operatorType: String) -> UInt32 {
            let resultKind = ComputeValue.componentKind(operatorType)
            switch resultKind {
            case "float":
                let av = CGFloat(floatBits: a)
                let bv = CGFloat(floatBits: b)
                let quotient = (av / bv).rounded(.down)
                return (av - bv * quotient).floatBitPattern
            case "uint":
                return b == 0 ? 0 : a % b
            default:
                let bv = Int32(bitPattern: b)
                return bv == 0 ? 0 : UInt32(bitPattern: Int32(bitPattern: a) % bv)
            }
        }

        private func shiftLeft(_ a: UInt32, _ b: UInt32, kind: String) -> UInt32 {
            let shift = b & 31
            if kind == "uint" { return a << shift }
            return UInt32(bitPattern: Int32(bitPattern: a) << Int32(shift))
        }

        private func shiftRight(_ a: UInt32, _ b: UInt32, kind: String) -> UInt32 {
            let shift = b & 31
            if kind == "uint" { return a >> shift }
            return UInt32(bitPattern: Int32(bitPattern: a) >> Int32(shift))
        }

        private func binaryScalar(
            _ current: ComputeValue,
            _ operand: ComputeValue?,
            _ type: String,
            op: String,
        ) -> ComputeValue {
            guard let operand else { return current.converted(to: type) }
            let kind = ComputeValue.componentKind(type)
            let length = max(1, getLengthFromType(type))
            let a = current.converted(to: type)
            let b = operand.converted(to: type)
            var bits: [UInt32] = []
            for index in 0..<length {
                let av = a.bits[min(index, a.bits.count - 1)]
                let bv = b.bits[min(index, b.bits.count - 1)]
                let result: UInt32
                switch op {
                case "+": result = addBits(av, bv, kind: kind)
                case "-": result = subBits(av, bv, kind: kind)
                case "&": result = av & bv
                case "|": result = av | bv
                case "^": result = av ^ bv
                case "max":
                    if kind == "float" {
                        result = max(CGFloat(floatBits: av), CGFloat(floatBits: bv)).floatBitPattern
                    } else if kind == "int" {
                        result = UInt32(bitPattern: max(Int32(bitPattern: av), Int32(bitPattern: bv)))
                    } else {
                        result = max(av, bv)
                    }
                case "min":
                    if kind == "float" {
                        result = min(CGFloat(floatBits: av), CGFloat(floatBits: bv)).floatBitPattern
                    } else if kind == "int" {
                        result = UInt32(bitPattern: min(Int32(bitPattern: av), Int32(bitPattern: bv)))
                    } else {
                        result = min(av, bv)
                    }
                default:
                    result = av
                }
                bits.append(result)
            }
            return ComputeValue(type: type, bits: bits)
        }

        private func evalMatrixMath(
            _ node: MathNode,
            values: [ComputeValue],
            lane: CPULaneState,
            subgroup: [CPULaneState]?,
        ) throws -> ComputeValue? {
            guard let first = values.first else { return nil }
            let method = node.method
            if method == MathNode.transpose || method == MathNode.determinant || method == MathNode.inverse {
                guard first.isMatrix, let size = ComputeValue.matrixSize(first.type) else { return nil }
                switch method {
                case MathNode.transpose: return matrixTranspose(first, size: size)
                case MathNode.determinant: return ComputeValue.float(matrixDeterminant(first, size: size))
                default: return matrixInverse(first, size: size)
                }
            }
            if method == MathNode.transformDirection {
                guard values.count > 1 else { return nil }
                let matrix = values[1]
                guard matrix.isMatrix, let size = ComputeValue.matrixSize(matrix.type) else { return nil }
                var vector = [CGFloat](repeating: 0, count: size)
                let count = Swift.min(size, first.length)
                if count > 0 {
                    for index in 0..<count {
                        vector[index] = first.floatValue(at: index)
                    }
                }
                if size == 4 { vector[3] = 0 }
                let elements = matrixElements(matrix, size: size)
                var result = [CGFloat](repeating: 0, count: size)
                for row in 0..<size {
                    var sum: CGFloat = 0
                    for column in 0..<size {
                        sum += elements[column * size + row] * vector[column]
                    }
                    result[row] = sum
                }
                let x = result.count > 0 ? result[0] : 0
                let y = result.count > 1 ? result[1] : 0
                let z = result.count > 2 ? result[2] : 0
                let length = sqrt(x * x + y * y + z * z)
                if length == 0 || !length.isFinite {
                    return ComputeValue(type: "vec3", bits: [0, 0, 0])
                }
                return ComputeValue(
                    type: "vec3",
                    bits: [(x / length).floatBitPattern, (y / length).floatBitPattern, (z / length).floatBitPattern],
                )
            }
            return nil
        }

        private func evalMath(
            _ node: MathNode,
            lane: CPULaneState,
            subgroup: [CPULaneState]?,
        ) throws -> ComputeValue {
            let method = node.method
            let values = try node.operands.map { try eval($0, lane: lane, subgroup: subgroup) }
            guard let first = values.first else { return ComputeValue.float(0) }
            if let matrixResult = try evalMatrixMath(node, values: values, lane: lane, subgroup: subgroup) {
                return matrixResult
            }
            if method == MathNode.all || method == MathNode.any {
                var result = method == MathNode.all
                let total = first.length
                for index in 0..<total {
                    let value = first.boolValue(at: index)
                    if method == MathNode.all {
                        result = result && value
                    } else {
                        result = result || value
                    }
                }
                return ComputeValue.bool(result)
            }
            let resultType = node.getNodeType(typeBuilder)
            let kind = ComputeValue.componentKind(resultType)
            let length = max(1, getLengthFromType(resultType))
            func applyUnary(_ transform: (CGFloat) -> CGFloat) -> ComputeValue {
                var bits: [UInt32] = []
                for index in 0..<length {
                    let value = first.floatValue(at: min(index, first.length - 1))
                    bits.append(ComputeValue.scalarBits(transform(value), kind: kind))
                }
                return ComputeValue(type: resultType, bits: bits)
            }
            switch method {
            case MathNode.abs: return applyUnary { Swift.abs($0) }
            case MathNode.floor: return applyUnary { floor($0) }
            case MathNode.ceil: return applyUnary { ceil($0) }
            case MathNode.fract: return applyUnary { $0 - floor($0) }
            case MathNode.round: return applyUnary { round($0) }
            case MathNode.trunc: return applyUnary { trunc($0) }
            case MathNode.sign: return applyUnary { $0 == 0 ? 0 : ($0 > 0 ? 1 : -1) }
            case MathNode.sin: return applyUnary { sin($0) }
            case MathNode.cos: return applyUnary { cos($0) }
            case MathNode.tan: return applyUnary { tan($0) }
            case MathNode.sqrt: return applyUnary { sqrt($0) }
            case MathNode.exp: return applyUnary { exp($0) }
            case MathNode.exp2: return applyUnary { exp2($0) }
            case MathNode.log: return applyUnary { log($0) }
            case MathNode.log2: return applyUnary { log2($0) }
            case MathNode.radians: return applyUnary { $0 * .pi / 180 }
            case MathNode.degrees: return applyUnary { $0 * 180 / .pi }
            case MathNode.negate: return applyUnary { -$0 }
            case MathNode.oneMinus: return applyUnary { 1 - $0 }
            case MathNode.reciprocal: return applyUnary { 1 / $0 }
            case MathNode.min, MathNode.max:
                guard values.count > 1 else { return first.converted(to: resultType) }
                let b = values[1].converted(to: resultType)
                let a = first.converted(to: resultType)
                var bits: [UInt32] = []
                for index in 0..<length {
                    let av = a.bits[min(index, a.bits.count - 1)]
                    let bv = b.bits[min(index, b.bits.count - 1)]
                    if method == MathNode.min {
                        bits.append(
                            binaryScalar(
                                ComputeValue(type: resultType, bits: [av]),
                                ComputeValue(type: resultType, bits: [bv]),
                                resultType,
                                op: "min",
                            ).bits[0]
                        )
                    } else {
                        bits.append(
                            binaryScalar(
                                ComputeValue(type: resultType, bits: [av]),
                                ComputeValue(type: resultType, bits: [bv]),
                                resultType,
                                op: "max",
                            ).bits[0]
                        )
                    }
                }
                return ComputeValue(type: resultType, bits: bits)
            case MathNode.clamp, MathNode.saturate:
                let low: ComputeValue
                let high: ComputeValue
                if method == MathNode.saturate {
                    low = ComputeValue.float(0)
                    high = ComputeValue.float(1)
                } else {
                    low = values.count > 1 ? values[1] : ComputeValue.float(0)
                    high = values.count > 2 ? values[2] : ComputeValue.float(1)
                }
                let a = first.converted(to: resultType)
                let lo = low.converted(to: resultType)
                let hi = high.converted(to: resultType)
                var bits: [UInt32] = []
                for index in 0..<length {
                    let av = a.floatValue(at: min(index, a.length - 1))
                    let lv = lo.floatValue(at: min(index, lo.length - 1))
                    let hv = hi.floatValue(at: min(index, hi.length - 1))
                    bits.append(ComputeValue.scalarBits(Swift.min(Swift.max(av, lv), hv), kind: kind))
                }
                return ComputeValue(type: resultType, bits: bits)
            case MathNode.mix:
                let a = first
                let b = values.count > 1 ? values[1] : first
                let t = values.count > 2 ? values[2] : ComputeValue.float(0)
                var bits: [UInt32] = []
                for index in 0..<length {
                    let av = a.floatValue(at: min(index, a.length - 1))
                    let bv = b.floatValue(at: min(index, b.length - 1))
                    let tv = t.floatValue(at: min(index, t.length - 1))
                    bits.append(ComputeValue.scalarBits(av + (bv - av) * tv, kind: kind))
                }
                return ComputeValue(type: resultType, bits: bits)
            default:
                return first.converted(to: resultType)
            }
        }

        private func evalConditional(
            _ node: ConditionalNode,
            lane: CPULaneState,
            subgroup: [CPULaneState]?,
        ) throws -> ComputeValue {
            let condition = try eval(node.condNode, lane: lane, subgroup: subgroup)
            let resultType = node.getNodeType(typeBuilder)
            let ifValue = try eval(node.ifNode, lane: lane, subgroup: subgroup).converted(to: resultType)
            let elseValue =
                try node.elseNode.map {
                    try eval($0, lane: lane, subgroup: subgroup).converted(to: resultType)
                } ?? ComputeValue.zero(resultType)
            let length = max(1, getLengthFromType(resultType))
            if condition.length == 1 {
                return condition.boolValue(at: 0) ? ifValue : elseValue
            }
            var bits: [UInt32] = []
            for index in 0..<length {
                let chooseIf = condition.boolValue(at: min(index, condition.length - 1))
                bits.append(
                    chooseIf
                        ? ifValue.bits[min(index, ifValue.bits.count - 1)]
                        : elseValue.bits[min(index, elseValue.bits.count - 1)]
                )
            }
            return ComputeValue(type: resultType, bits: bits)
        }

        private func evalBuiltin(_ node: ComputeBuiltinNode, lane: CPULaneState) -> ComputeValue {
            switch node.builtinName {
            case "localId":
                return ComputeValue(
                    type: "uvec3",
                    bits: [lane.localId.0, lane.localId.1, lane.localId.2],
                )
            case "workgroupId":
                return ComputeValue(
                    type: "uvec3",
                    bits: [lane.workgroupId.0, lane.workgroupId.1, lane.workgroupId.2],
                )
            case "globalId":
                return ComputeValue(
                    type: "uvec3",
                    bits: [lane.globalId.0, lane.globalId.1, lane.globalId.2],
                )
            case "numWorkgroups":
                return ComputeValue(
                    type: "uvec3",
                    bits: [lane.numWorkgroups.0, lane.numWorkgroups.1, lane.numWorkgroups.2],
                )
            case "subgroupSize":
                return ComputeValue.uint(lane.subgroupSize)
            default:
                return ComputeValue.uint(0)
            }
        }

        private func evalIndex(_ node: IndexNode, lane: CPULaneState) -> ComputeValue {
            switch node.scope {
            case .instance:
                return ComputeValue.uint(lane.instanceIndex)
            case .invocationLocal:
                return ComputeValue.uint(lane.invocationLocalIndex)
            case .invocationSubgroup:
                return ComputeValue.uint(lane.invocationSubgroupIndex)
            case .subgroup:
                return ComputeValue.uint(lane.subgroupIndex)
            case .vertex, .draw:
                return ComputeValue.uint(0)
            }
        }

        // MARK: Subgroups

        private func evalSubgroup(
            _ node: SubgroupFunctionNode,
            lane: CPULaneState,
            subgroup: [CPULaneState],
        ) throws -> ComputeValue {
            let ordered = subgroup.sorted { $0.invocationSubgroupIndex < $1.invocationSubgroupIndex }
            guard let laneIndex = ordered.firstIndex(where: { $0 === lane }) else {
                throw ComputeNodeError.unsupported("The current lane is not part of its subgroup group.")
            }
            func value(from laneState: CPULaneState, node arg: Node?) throws -> ComputeValue? {
                guard let arg else { return nil }
                return try eval(arg, lane: laneState, subgroup: nil)
            }
            switch node.method {
            case SubgroupFunctionNode.subgroupElect:
                return ComputeValue.bool(laneIndex == 0)
            case SubgroupFunctionNode.subgroupAll, SubgroupFunctionNode.subgroupAny:
                guard let arg = node.aNode else { return ComputeValue.bool(false) }
                var result = node.method == SubgroupFunctionNode.subgroupAll
                for laneState in ordered {
                    let pred = try eval(arg, lane: laneState, subgroup: nil)
                    if node.method == SubgroupFunctionNode.subgroupAll {
                        result = result && pred.boolValue(at: 0)
                    } else {
                        result = result || pred.boolValue(at: 0)
                    }
                }
                return ComputeValue.bool(result)
            case SubgroupFunctionNode.subgroupBallot:
                guard let arg = node.aNode else { return ComputeValue.zero("uvec4") }
                var words = [UInt32](repeating: 0, count: 4)
                for laneState in ordered {
                    let pred = try eval(arg, lane: laneState, subgroup: nil)
                    if pred.boolValue(at: 0) {
                        let laneId = Int(laneState.invocationSubgroupIndex)
                        let word = laneId / 32
                        if word < 4 {
                            words[word] |= UInt32(1) << UInt32(laneId % 32)
                        }
                    }
                }
                return ComputeValue(type: "uvec4", bits: words)
            case SubgroupFunctionNode.subgroupBroadcastFirst:
                let first = ordered[0]
                let value = try value(from: first, node: node.aNode) ?? ComputeValue.zero("float")
                return value.converted(to: node.getNodeType(typeBuilder))
            case SubgroupFunctionNode.subgroupBroadcast:
                guard let arg = node.aNode, let laneArg = node.bNode else {
                    return ComputeValue.zero(node.getNodeType(typeBuilder))
                }
                let requested = try eval(laneArg, lane: lane, subgroup: nil).uintValue(at: 0)
                let target = ordered.first(where: { $0.invocationSubgroupIndex == requested }) ?? ordered[0]
                let value = try eval(arg, lane: target, subgroup: nil)
                return value.converted(to: node.getNodeType(typeBuilder))
            case SubgroupFunctionNode.subgroupShuffle:
                guard let arg = node.aNode, let laneArg = node.bNode else {
                    return ComputeValue.zero(node.getNodeType(typeBuilder))
                }
                let requested = try eval(laneArg, lane: lane, subgroup: nil).uintValue(at: 0)
                let target = ordered.first(where: { $0.invocationSubgroupIndex == requested }) ?? ordered[0]
                let value = try eval(arg, lane: target, subgroup: nil)
                return value.converted(to: node.getNodeType(typeBuilder))
            case SubgroupFunctionNode.subgroupShuffleXor:
                guard let arg = node.aNode, let maskArg = node.bNode else {
                    return ComputeValue.zero(node.getNodeType(typeBuilder))
                }
                let mask = try eval(maskArg, lane: lane, subgroup: nil).uintValue(at: 0)
                let requested = lane.invocationSubgroupIndex ^ mask
                let target = ordered.first(where: { $0.invocationSubgroupIndex == requested }) ?? lane
                return try eval(arg, lane: target, subgroup: nil).converted(to: node.getNodeType(typeBuilder))
            case SubgroupFunctionNode.subgroupShuffleUp:
                guard let arg = node.aNode, let deltaArg = node.bNode else {
                    return ComputeValue.zero(node.getNodeType(typeBuilder))
                }
                let delta = try eval(deltaArg, lane: lane, subgroup: nil).uintValue(at: 0)
                let id = lane.invocationSubgroupIndex
                let requested = id >= delta ? id - delta : id
                let target = ordered.first(where: { $0.invocationSubgroupIndex == requested }) ?? lane
                return try eval(arg, lane: target, subgroup: nil).converted(to: node.getNodeType(typeBuilder))
            case SubgroupFunctionNode.subgroupShuffleDown:
                guard let arg = node.aNode, let deltaArg = node.bNode else {
                    return ComputeValue.zero(node.getNodeType(typeBuilder))
                }
                let delta = try eval(deltaArg, lane: lane, subgroup: nil).uintValue(at: 0)
                let id = lane.invocationSubgroupIndex
                let lastId = ordered.last?.invocationSubgroupIndex ?? id
                let requested = min(lastId, id + delta)
                let target = ordered.first(where: { $0.invocationSubgroupIndex == requested }) ?? lane
                return try eval(arg, lane: target, subgroup: nil).converted(to: node.getNodeType(typeBuilder))
            default:
                let argumentType = node.aNode?.getNodeType(typeBuilder) ?? "uint"
                var laneValues: [ComputeValue] = []
                for laneState in ordered {
                    laneValues.append(
                        try eval(node.aNode!, lane: laneState, subgroup: nil).converted(to: argumentType)
                    )
                }
                let kind = ComputeValue.componentKind(argumentType)
                let length = max(1, getLengthFromType(argumentType))
                var resultBits: [UInt32] = []
                for component in 0..<length {
                    let scalars = laneValues.map { $0.bits[min(component, $0.bits.count - 1)] }
                    switch node.method {
                    case SubgroupFunctionNode.subgroupAdd:
                        resultBits.append(reduceAdd(scalars, kind: kind))
                    case SubgroupFunctionNode.subgroupInclusiveAdd:
                        resultBits.append(prefixAdd(scalars, upTo: laneIndex, inclusive: true, kind: kind))
                    case SubgroupFunctionNode.subgroupExclusiveAdd:
                        resultBits.append(prefixAdd(scalars, upTo: laneIndex, inclusive: false, kind: kind))
                    case SubgroupFunctionNode.subgroupMul, SubgroupFunctionNode.subgroupInclusiveMul,
                        SubgroupFunctionNode.subgroupExclusiveMul:
                        resultBits.append(reduceMul(scalars, kind: kind))
                    case SubgroupFunctionNode.subgroupAnd:
                        resultBits.append(scalars.reduce(UInt32.max, &))
                    case SubgroupFunctionNode.subgroupOr:
                        resultBits.append(scalars.reduce(UInt32(0), |))
                    case SubgroupFunctionNode.subgroupXor:
                        resultBits.append(scalars.reduce(UInt32(0), ^))
                    case SubgroupFunctionNode.subgroupMin:
                        resultBits.append(reduceMinMax(scalars, kind: kind, isMin: true))
                    case SubgroupFunctionNode.subgroupMax:
                        resultBits.append(reduceMinMax(scalars, kind: kind, isMin: false))
                    default:
                        resultBits.append(scalars[min(laneIndex, scalars.count - 1)])
                    }
                }
                return ComputeValue(type: argumentType, bits: resultBits)
            }
        }

        private func reduceAdd(_ values: [UInt32], kind: String) -> UInt32 {
            var result: UInt32 = kind == "float" ? CGFloat(0).floatBitPattern : 0
            for value in values {
                result = addBits(result, value, kind: kind)
            }
            return result
        }

        private func prefixAdd(
            _ values: [UInt32],
            upTo laneIndex: Int,
            inclusive: Bool,
            kind: String,
        ) -> UInt32 {
            var result: UInt32 = kind == "float" ? CGFloat(0).floatBitPattern : 0
            let last = inclusive ? min(laneIndex, values.count - 1) : min(laneIndex - 1, values.count - 1)
            if last < 0 { return result }
            for index in 0...last {
                result = addBits(result, values[index], kind: kind)
            }
            return result
        }

        private func reduceMul(_ values: [UInt32], kind: String) -> UInt32 {
            var result: UInt32 = kind == "float" ? CGFloat(1).floatBitPattern : 1
            for value in values {
                result = mulBits(result, value, kind: kind)
            }
            return result
        }

        private func reduceMinMax(_ values: [UInt32], kind: String, isMin: Bool) -> UInt32 {
            guard var result = values.first else { return 0 }
            for value in values.dropFirst() {
                if kind == "float" {
                    let a = CGFloat(floatBits: result)
                    let b = CGFloat(floatBits: value)
                    result = (isMin ? Swift.min(a, b) : Swift.max(a, b)).floatBitPattern
                } else if kind == "int" {
                    let a = Int32(bitPattern: result)
                    let b = Int32(bitPattern: value)
                    result = UInt32(bitPattern: isMin ? Swift.min(a, b) : Swift.max(a, b))
                } else {
                    result = isMin ? Swift.min(result, value) : Swift.max(result, value)
                }
            }
            return result
        }
    }
}
