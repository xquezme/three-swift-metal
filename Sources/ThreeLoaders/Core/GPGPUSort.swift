import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath
import ThreeNodes
import ThreeRenderMetal

@MainActor
private func gpgpuSharedAttribute(_ attribute: BufferAttribute) -> BufferAttribute {
    let view = TypedArray(
        buffer: attribute.array.buffer,
        kind: attribute.array.kind,
        byteOffset: attribute.array.byteOffset,
        length: attribute.array.length,
    )
    return BufferAttribute(view, attribute.itemSize, attribute.normalized)
}

@MainActor
private func gpgpuZeroAttribute(kind: MathUtils.TypedArrayKind, count: Int) -> BufferAttribute {
    BufferAttribute(TypedArray(kind: kind, length: max(0, count)), 1)
}

/// A compute operation executed by the native CPU fallback of a GPGPU sort.
///
/// The operation keeps the name, dispatch size, and workgroup size of a compute
/// node. Calling ``execute()`` runs the operation on the CPU.
@MainActor
public struct GPGPUComputeNode {
    /// The operation name.
    public let name: String
    /// The number of compute invocations.
    public let dispatchSize: Int
    /// The workgroup size, or `nil` for a single invocation.
    public let workgroupSize: Int?
    private let action: @MainActor () -> Void

    init(
        name: String,
        dispatchSize: Int = 1,
        workgroupSize: Int? = nil,
        action: @escaping @MainActor () -> Void,
    ) {
        self.name = name
        self.dispatchSize = dispatchSize
        self.workgroupSize = workgroupSize
        self.action = action
    }

    /// Executes the operation on the CPU.
    public func execute() {
        action()
    }
}

/// A reusable counting sort with a native CPU fallback.
///
/// The sort computes a permutation of `[0, count)`. Keys are quantized into
/// `binCount` bins. Elements in the same bin have an unspecified relative order.
///
/// ```js
/// const sort = new CountingSort( count, { binCount: 4096 } );
/// sort.setBinNode( () => {
///
/// 	return uint( 0 );
///
/// } );
/// sort.compute( renderer );
/// ```
///
/// ```swift
/// let sort = CountingSort(count, binCount: 4096)
/// sort.setBinNode { index in
///     UInt32(index % 4096)
/// }
/// sort.compute(renderer)
/// ```
@MainActor
public final class CountingSort {
    /// Options that modify a counting sort.
    @ThreeMemberwiseInit
    public struct Options: Sendable, Equatable {
        /// The number of bins the key is quantized into.
        @ThreeInit(default: 4096)
        public var binCount: Int
        /// The workgroup size of the compute passes.
        @ThreeInit(default: 256)
        public var workgroupSize: Int
    }

    /// The number of elements to sort.
    public let count: Int

    /// The number of bins the key is quantized into.
    public let binCount: Int

    /// The workgroup size of the compute passes.
    public let workgroupSize: Int

    /// The buffer attribute that holds the sorted permutation.
    public let orderAttribute: BufferAttribute

    /// A shared view of the sorted order buffer for reading.
    public let orderRead: BufferAttribute

    /// A shared view of the sorted order buffer for writing.
    public let orderWrite: BufferAttribute

    /// A shared view of the per-element bin buffer for reading.
    public let binRead: BufferAttribute

    /// A shared view of the per-element bin buffer for writing.
    public let binWrite: BufferAttribute

    /// The per-bin histogram buffer.
    public let histogramAtomic: BufferAttribute

    /// The per-bin offset and scatter cursor buffer.
    public let offsetAtomic: BufferAttribute

    private var cpuBinFunction: ((Int) -> UInt32)?
    private var webGLBuffersEnabled = false

    /// Creates a counting sort.
    ///
    /// ```js
    /// const sort = new CountingSort( count, { binCount: 4096, workgroupSize: 256 } );
    /// ```
    ///
    /// ```swift
    /// let sort = CountingSort(count, binCount: 4096, workgroupSize: 256)
    /// ```
    public init(_ count: Int, binCount: Int = 4096, workgroupSize: Int = 256) {
        precondition(count >= 0, "CountingSort count must not be negative.")
        precondition(binCount >= 0, "CountingSort binCount must not be negative.")
        self.count = count
        self.binCount = binCount
        self.workgroupSize = workgroupSize

        let orderData = (0..<count).map { UInt32($0) }
        let order = BufferAttribute(TypedArray.uint32(orderData), 1)
        orderAttribute = order
        orderRead = gpgpuSharedAttribute(order)
        orderWrite = gpgpuSharedAttribute(order)

        let bins = BufferAttribute(TypedArray(kind: .uint32, length: count), 1)
        binRead = gpgpuSharedAttribute(bins)
        binWrite = gpgpuSharedAttribute(bins)

        let histogram = BufferAttribute(TypedArray(kind: .uint32, length: binCount), 1)
        histogramAtomic = gpgpuSharedAttribute(histogram)

        let offsets = BufferAttribute(TypedArray(kind: .uint32, length: binCount), 1)
        offsetAtomic = gpgpuSharedAttribute(offsets)
    }

    /// Creates a counting sort with an options value.
    public convenience init(_ count: Int, options: Options) {
        self.init(count, binCount: options.binCount, workgroupSize: options.workgroupSize)
    }

    /// Creates a counting sort with a labeled element count.
    public convenience init(count: Int, binCount: Int = 4096, workgroupSize: Int = 256) {
        self.init(count, binCount: binCount, workgroupSize: workgroupSize)
    }

    /// Creates a counting sort with a labeled element count and options.
    public convenience init(count: Int, options: Options) {
        self.init(count, binCount: options.binCount, workgroupSize: options.workgroupSize)
    }

    /// Stores the bin function used by ``compute(_:)``.
    ///
    /// The function maps an element index to a bin in `[0, binCount)`.
    ///
    /// ```js
    /// sort.setBinNode( () => uint( 0 ) );
    /// ```
    ///
    /// ```swift
    /// sort.setBinNode { index in UInt32(index % 4096) }
    /// ```
    public func setBinNode<B: BinaryInteger>(_ binNode: @escaping (Int) -> B) {
        cpuBinFunction = normalizedBinFunction(binNode)
    }

    /// Stores a constant bin function used by ``compute(_:)``.
    public func setBinNode<B: BinaryInteger>(_ binNode: @escaping () -> B) {
        cpuBinFunction = normalizedBinFunction { _ in binNode() }
    }

    /// Stores a constant node function used by ``compute(_:)``.
    ///
    /// The CPU fallback reads constant input nodes. Use an indexed closure when
    /// the bin changes for each element.
    ///
    /// ```js
    /// sort.setBinNode( () => uint( 0 ) );
    /// ```
    ///
    /// ```swift
    /// sort.setBinNode { uint(0) }
    /// ```
    public func setBinNode(_ binNode: @escaping () -> Node) {
        let value = constantNodeValue(binNode())
        precondition(value != nil, "CountingSort.setBinNode requires a constant node.")
        let bin = Int(clamping: value ?? 0)
        precondition(bin >= 0 && bin < binCount, "CountingSort bin is out of range.")
        cpuBinFunction = { _ in UInt32(bin) }
    }

    /// Executes a complete counting sort and updates ``orderRead``.
    ///
    /// This native fallback uses the bin function registered by ``setBinNode``
    /// or ``computeCPU(_:)``. When no bin function is registered, all elements
    /// use bin zero.
    ///
    /// ```js
    /// sort.compute( renderer );
    /// ```
    ///
    /// ```swift
    /// sort.compute(renderer)
    /// ```
    public func compute(_ renderer: MetalRenderer? = nil) {
        let binFunction = cpuBinFunction ?? { _ in UInt32(0) }
        runCPUSort(binFunction: binFunction, updateAuxiliaryBuffers: true)
    }

    /// Executes a complete counting sort and updates ``orderRead``.
    public func compute(renderer: MetalRenderer?) {
        compute(renderer as MetalRenderer?)
    }

    /// Executes a complete counting sort on the CPU and updates ``orderAttribute``.
    ///
    /// ```js
    /// sort.computeCPU( ( i ) => i % binCount );
    /// ```
    ///
    /// ```swift
    /// sort.computeCPU { index in UInt32(index % sort.binCount) }
    /// ```
    public func computeCPU<B: BinaryInteger>(_ binFn: @escaping (Int) -> B) {
        let binFunction = normalizedBinFunction(binFn)
        cpuBinFunction = binFunction
        runCPUSort(binFunction: binFunction, updateAuxiliaryBuffers: false)
    }

    /// Executes a complete counting sort on the CPU with a constant bin function.
    public func computeCPU<B: BinaryInteger>(_ binFn: @escaping () -> B) {
        let binFunction = normalizedBinFunction { _ in binFn() }
        cpuBinFunction = binFunction
        runCPUSort(binFunction: binFunction, updateAuxiliaryBuffers: false)
    }

    /// Enables the WebGL storage buffer path for the order buffer.
    ///
    /// ```js
    /// sort.enableWebGLBuffers();
    /// ```
    ///
    /// ```swift
    /// sort.enableWebGLBuffers()
    /// ```
    public func enableWebGLBuffers() {
        if webGLBuffersEnabled { return }
        orderAttribute.setUsage(DynamicDrawUsage)
        webGLBuffersEnabled = true
    }

    private func constantNodeValue(_ node: Node) -> UInt32? {
        if let convert = node as? ConvertNode {
            return constantNodeValue(convert.node)
        }
        guard let input = node as? InputNode else { return nil }
        switch input.value {
        case let value as UInt:
            return UInt32(clamping: value)
        case let value as UInt32:
            return value
        case let value as Int:
            return value >= 0 ? UInt32(clamping: value) : nil
        case let value as Int32:
            return value >= 0 ? UInt32(clamping: value) : nil
        case let value as CGFloat:
            return value >= 0 && value.isFinite ? UInt32(clamping: Int(value.rounded(.towardZero))) : nil
        case let value as Double:
            return value >= 0 && value.isFinite ? UInt32(clamping: Int(value.rounded(.towardZero))) : nil
        case let value as NSNumber:
            return value.uint32Value
        default:
            return nil
        }
    }

    private func normalizedBinFunction<B: BinaryInteger>(
        _ binFn: @escaping (Int) -> B
    ) -> (Int) -> UInt32 {
        let binCount = self.binCount
        return { index in
            let bin = Int(clamping: binFn(index))
            precondition(bin >= 0 && bin < binCount, "CountingSort bin is out of range.")
            return UInt32(bin)
        }
    }

    private func runCPUSort(
        binFunction: (Int) -> UInt32,
        updateAuxiliaryBuffers: Bool,
    ) {
        let count = self.count
        let binCount = self.binCount
        var bins = [Int](repeating: 0, count: count)
        var counts = [Int](repeating: 0, count: binCount)

        for index in 0..<count {
            let bin = Int(binFunction(index))
            precondition(bin >= 0 && bin < binCount, "CountingSort bin is out of range.")
            bins[index] = bin
            counts[bin] += 1
            if updateAuxiliaryBuffers {
                binWrite.array[index] = CGFloat(bin)
            }
        }

        var offsets = [Int](repeating: 0, count: binCount)
        var sum = 0
        for bin in 0..<binCount {
            offsets[bin] = sum
            if updateAuxiliaryBuffers {
                histogramAtomic.array[bin] = CGFloat(counts[bin])
                offsetAtomic.array[bin] = CGFloat(sum)
            }
            sum += counts[bin]
        }

        var cursors = offsets
        for index in 0..<count {
            let bin = bins[index]
            let target = cursors[bin]
            orderAttribute.array[target] = CGFloat(index)
            cursors[bin] += 1
            if updateAuxiliaryBuffers {
                offsetAtomic.array[bin] = CGFloat(cursors[bin])
            }
        }

        orderAttribute.needsUpdate = true
        orderRead.needsUpdate = true
    }
}

/// A bitonic sorter with a native CPU fallback.
///
/// The sorter orders elements in a data buffer in ascending order. The count
/// must be a power of two for the bitonic network to cover the whole buffer.
///
/// ```js
/// const sort = new BitonicSort( renderer, dataBuffer, { workgroupSize: 64 } );
/// sort.compute( renderer );
/// ```
///
/// ```swift
/// let sort = BitonicSort(renderer: renderer, dataBuffer: buffer)
/// sort.compute(renderer)
/// ```
@MainActor
public final class BitonicSort {
    /// Options that modify a bitonic sort.
    @ThreeMemberwiseInit
    public struct Options: Sendable, Equatable {
        /// The preferred workgroup size. The sort limits it to `dispatchSize`.
        @ThreeInit(default: 64)
        public var workgroupSize: Int
    }

    private enum StepType {
        static let none = 0
        static let swapLocal = 1
        static let disperseLocal = 2
        static let flipGlobal = 3
        static let disperseGlobal = 4
    }

    /// The renderer used by the GPU path, when one is available.
    public var renderer: MetalRenderer?

    /// The buffer that holds the data to sort.
    public var dataBuffer: BufferAttribute

    /// The number of elements in the data buffer.
    public let count: Int

    /// The number of invocations in each compute dispatch.
    public let dispatchSize: Int

    /// The workgroup size used by the sort.
    public let workgroupSize: Int

    /// A workgroup-scoped buffer for local swaps.
    public let localStorage: BufferAttribute

    /// A temporary buffer used for global swaps.
    public let tempBuffer: BufferAttribute

    /// The buffer that holds the current algorithm state.
    public let infoStorage: BufferAttribute

    /// The number of distinct swaps in a complete sort.
    public let swapOpCount: Int

    /// The number of steps in a complete sort.
    public let stepCount: Int

    /// The name of the buffer that the next step reads.
    public var readBufferName: String = "Data"

    /// Compute nodes for global flip swaps.
    public lazy var flipGlobalNodes: [String: GPGPUComputeNode] = [
        "Data": GPGPUComputeNode(
            name: "BitonicSortFlipGlobalData",
            dispatchSize: self.dispatchSize,
            workgroupSize: self.workgroupSize,
        ) { [weak self] in
            guard let self else { return }
            self.performGlobalSwap(
                read: self.dataBuffer,
                write: self.tempBuffer,
                flip: true,
            )
        },
        "Temp": GPGPUComputeNode(
            name: "BitonicSortFlipGlobalTemp",
            dispatchSize: self.dispatchSize,
            workgroupSize: self.workgroupSize,
        ) { [weak self] in
            guard let self else { return }
            self.performGlobalSwap(
                read: self.tempBuffer,
                write: self.dataBuffer,
                flip: true,
            )
        },
    ]

    /// Compute nodes for global disperse swaps.
    public lazy var disperseGlobalNodes: [String: GPGPUComputeNode] = [
        "Data": GPGPUComputeNode(
            name: "BitonicSortDisperseGlobalData",
            dispatchSize: self.dispatchSize,
            workgroupSize: self.workgroupSize,
        ) { [weak self] in
            guard let self else { return }
            self.performGlobalSwap(
                read: self.dataBuffer,
                write: self.tempBuffer,
                flip: false,
            )
        },
        "Temp": GPGPUComputeNode(
            name: "BitonicSortDisperseGlobalTemp",
            dispatchSize: self.dispatchSize,
            workgroupSize: self.workgroupSize,
        ) { [weak self] in
            guard let self else { return }
            self.performGlobalSwap(
                read: self.tempBuffer,
                write: self.dataBuffer,
                flip: false,
            )
        },
    ]

    /// The node that runs the initial local sort.
    public lazy var swapLocalFn: GPGPUComputeNode = {
        GPGPUComputeNode(
            name: "BitonicSortSwapLocal",
            dispatchSize: self.dispatchSize,
            workgroupSize: self.workgroupSize,
        ) { [weak self] in
            self?.performLocalSwap()
        }
    }()

    /// Compute nodes for local disperse swaps.
    public lazy var disperseLocalNodes: [String: GPGPUComputeNode] = [
        "Data": GPGPUComputeNode(
            name: "BitonicSortDisperseLocalData",
            dispatchSize: self.dispatchSize,
            workgroupSize: self.workgroupSize,
        ) { [weak self] in
            guard let self else { return }
            self.performLocalDisperse(on: self.dataBuffer)
        },
        "Temp": GPGPUComputeNode(
            name: "BitonicSortDisperseLocalTemp",
            dispatchSize: self.dispatchSize,
            workgroupSize: self.workgroupSize,
        ) { [weak self] in
            guard let self else { return }
            self.performLocalDisperse(on: self.tempBuffer)
        },
    ]

    /// The node that advances the algorithm state.
    public lazy var setAlgoFn: GPGPUComputeNode = {
        GPGPUComputeNode(name: "BitonicSortSetAlgo") { [weak self] in
            self?.setNextAlgorithm()
        }
    }()

    /// The node that copies the temporary result back to the data buffer.
    public lazy var alignFn: GPGPUComputeNode = {
        GPGPUComputeNode(
            name: "BitonicSortAlign",
            dispatchSize: self.count,
            workgroupSize: nil,
        ) { [weak self] in
            self?.alignBuffers()
        }
    }()

    /// The node that resets the algorithm state.
    public lazy var resetFn: GPGPUComputeNode = {
        GPGPUComputeNode(name: "BitonicSortReset") { [weak self] in
            self?.resetInfo()
        }
    }()

    /// The current step index in a complete sort.
    public var currentDispatch: Int = 0

    /// The number of global swaps remaining in the current span.
    public var globalOpsRemaining: Int = 0

    /// The number of global swaps in the current span.
    public var globalOpsInSpan: Int = 0

    /// Creates a bitonic sort.
    ///
    /// ```js
    /// const sort = new BitonicSort( renderer, dataBuffer, { workgroupSize: 64 } );
    /// ```
    ///
    /// ```swift
    /// let sort = BitonicSort(renderer: renderer, dataBuffer: buffer, options: .init(workgroupSize: 64))
    /// ```
    public init(
        renderer: MetalRenderer? = nil,
        dataBuffer: BufferAttribute,
        options: Options = Options(),
    ) {
        self.renderer = renderer
        self.dataBuffer = dataBuffer

        let count = max(0, dataBuffer.count)
        self.count = count
        dispatchSize = count / 2

        let requested = options.workgroupSize > 0 ? options.workgroupSize : 64
        let workgroupSize = min(dispatchSize, requested)
        self.workgroupSize = workgroupSize

        let kind = dataBuffer.array.kind
        localStorage = gpgpuZeroAttribute(kind: kind, count: workgroupSize * 2)
        tempBuffer = gpgpuZeroAttribute(kind: kind, count: count)
        infoStorage = BufferAttribute(TypedArray.uint32([1, 2, 2]), 1)

        swapOpCount = Self.swapOpCount(for: count)
        stepCount = Self.stepCount(for: count, workgroupSize: workgroupSize)
    }

    /// Creates a bitonic sort with positional renderer and buffer arguments.
    public convenience init(
        _ renderer: MetalRenderer?,
        _ dataBuffer: BufferAttribute,
        options: Options = Options(),
    ) {
        self.init(renderer: renderer, dataBuffer: dataBuffer, options: options)
    }

    /// Creates a bitonic sort without a renderer.
    public convenience init(dataBuffer: BufferAttribute, options: Options = Options()) {
        self.init(renderer: nil, dataBuffer: dataBuffer, options: options)
    }

    /// Executes the next step of the sort and updates the buffers.
    ///
    /// ```js
    /// sort.computeStep( renderer );
    /// ```
    ///
    /// ```swift
    /// sort.computeStep(renderer)
    /// ```
    public func computeStep(_ renderer: MetalRenderer? = nil) {
        let nodes = stepNodes()
        for node in nodes {
            node.execute()
        }
    }

    /// Executes the next step of the sort.
    public func computeStep(renderer: MetalRenderer?) {
        computeStep(renderer as MetalRenderer?)
    }

    /// Executes a complete bitonic sort on the data buffer.
    ///
    /// ```js
    /// sort.compute( renderer );
    /// ```
    ///
    /// ```swift
    /// sort.compute(renderer)
    /// ```
    public func compute(_ renderer: MetalRenderer? = nil) {
        globalOpsRemaining = 0
        globalOpsInSpan = 0
        currentDispatch = 0

        var nodes: [GPGPUComputeNode] = []
        for _ in 0..<stepCount {
            nodes.append(contentsOf: stepNodes())
        }
        for node in nodes {
            node.execute()
        }
    }

    /// Executes a complete bitonic sort on the data buffer.
    public func compute(renderer: MetalRenderer?) {
        compute(renderer as MetalRenderer?)
    }

    private static func swapOpCount(for count: Int) -> Int {
        guard count > 1 else { return 0 }
        let n = Foundation.log2(Double(count))
        return Int((n * (n + 1)) / 2)
    }

    private static func stepCount(for count: Int, workgroupSize: Int) -> Int {
        guard count > 1, workgroupSize > 0 else { return 1 }
        let logElements = Foundation.log2(Double(count))
        let logSwapSpan = Foundation.log2(Double(workgroupSize * 2))
        let numGlobalFlips = logElements - logSwapSpan

        var numSteps = 1
        var numGlobalDisperses = 0
        var index = 1.0
        while index <= numGlobalFlips {
            numSteps += 1
            numSteps += numGlobalDisperses
            numSteps += 1
            numGlobalDisperses += 1
            index += 1
        }
        return numSteps
    }

    private func stepNodes() -> [GPGPUComputeNode] {
        var nodes: [GPGPUComputeNode] = []

        if currentDispatch == 0 {
            nodes.append(swapLocalFn)
            globalOpsRemaining = 1
            globalOpsInSpan = 1
        } else if globalOpsRemaining > 0 {
            let isFlip = globalOpsRemaining == globalOpsInSpan
            if isFlip {
                if let node = flipGlobalNodes[readBufferName] {
                    nodes.append(node)
                }
            } else if let node = disperseGlobalNodes[readBufferName] {
                nodes.append(node)
            }

            readBufferName = readBufferName == "Data" ? "Temp" : "Data"
            globalOpsRemaining -= 1
        } else {
            if let node = disperseLocalNodes[readBufferName] {
                nodes.append(node)
            }
            let nextSpanGlobalOps = globalOpsInSpan + 1
            globalOpsInSpan = nextSpanGlobalOps
            globalOpsRemaining = nextSpanGlobalOps
        }

        currentDispatch += 1

        if currentDispatch == stepCount {
            if readBufferName == "Temp" {
                nodes.append(alignFn)
                readBufferName = "Data"
            }
            nodes.append(resetFn)
            currentDispatch = 0
            globalOpsRemaining = 0
            globalOpsInSpan = 0
        } else {
            nodes.append(setAlgoFn)
        }

        return nodes
    }

    private func bitonicFlipIndices(index: Int, blockHeight: Int) -> (Int, Int) {
        let blockOffset = (index * 2 / blockHeight) * blockHeight
        let halfHeight = blockHeight / 2
        let offset = index % halfHeight
        return (offset + blockOffset, blockHeight - offset - 1 + blockOffset)
    }

    private func bitonicDisperseIndices(index: Int, swapSpan: Int) -> (Int, Int) {
        let blockOffset = (index * 2 / swapSpan) * swapSpan
        let halfHeight = swapSpan / 2
        let offset = index % halfHeight
        return (offset + blockOffset, offset + halfHeight + blockOffset)
    }

    private func compareAndSwap(_ values: inout [CGFloat], _ before: Int, _ after: Int) {
        guard before >= 0, before < values.count, after >= 0, after < values.count else {
            return
        }
        let first = values[before]
        let second = values[after]
        values[before] = min(first, second)
        values[after] = max(first, second)
    }

    private func performLocalSwap() {
        let localSize = workgroupSize * 2
        guard localSize > 1, count >= localSize else { return }
        let blockCount = count / localSize

        for block in 0..<blockCount {
            let blockOffset = block * localSize
            var values = [CGFloat](repeating: 0, count: localSize)
            for index in 0..<localSize {
                values[index] = dataBuffer.array[blockOffset + index]
            }

            var flipBlockHeight = 2
            while flipBlockHeight <= localSize {
                for index in 0..<workgroupSize {
                    let pair = bitonicFlipIndices(index: index, blockHeight: flipBlockHeight)
                    compareAndSwap(&values, pair.0, pair.1)
                }
                var localBlockHeight = flipBlockHeight / 2
                while localBlockHeight > 1 {
                    for index in 0..<workgroupSize {
                        let pair = bitonicDisperseIndices(index: index, swapSpan: localBlockHeight)
                        compareAndSwap(&values, pair.0, pair.1)
                    }
                    localBlockHeight /= 2
                }
                flipBlockHeight *= 2
            }

            for index in 0..<localSize {
                dataBuffer.array[blockOffset + index] = values[index]
                localStorage.array[index] = values[index]
            }
        }
    }

    private func performLocalDisperse(on buffer: BufferAttribute) {
        let localSize = workgroupSize * 2
        guard localSize > 1, count >= localSize else { return }
        let blockCount = count / localSize

        for block in 0..<blockCount {
            let blockOffset = block * localSize
            var values = [CGFloat](repeating: 0, count: localSize)
            for index in 0..<localSize {
                values[index] = buffer.array[blockOffset + index]
            }

            var localBlockHeight = localSize
            while localBlockHeight > 1 {
                for index in 0..<workgroupSize {
                    let pair = bitonicDisperseIndices(index: index, swapSpan: localBlockHeight)
                    compareAndSwap(&values, pair.0, pair.1)
                }
                localBlockHeight /= 2
            }

            for index in 0..<localSize {
                buffer.array[blockOffset + index] = values[index]
                localStorage.array[index] = values[index]
            }
        }
    }

    private func currentSwapSpan() -> Int {
        Int(infoStorage.array[1])
    }

    private func performGlobalSwap(
        read: BufferAttribute,
        write: BufferAttribute,
        flip: Bool,
    ) {
        let span = currentSwapSpan()
        guard span > 1 else { return }

        for index in 0..<dispatchSize {
            let pair =
                flip
                ? bitonicFlipIndices(index: index, blockHeight: span)
                : bitonicDisperseIndices(index: index, swapSpan: span)
            guard pair.0 >= 0, pair.0 < count, pair.1 >= 0, pair.1 < count else {
                continue
            }
            let first = read.array[pair.0]
            let second = read.array[pair.1]
            write.array[pair.0] = min(first, second)
            write.array[pair.1] = max(first, second)
        }
    }

    private func setNextAlgorithm() {
        let currentAlgo = Int(infoStorage.array[0])
        let currentSpan = Int(infoStorage.array[1])
        let maxSpan = Int(infoStorage.array[2])

        if currentAlgo == StepType.swapLocal {
            let nextSpan = workgroupSize * 4
            infoStorage.array[0] = CGFloat(StepType.flipGlobal)
            infoStorage.array[1] = CGFloat(nextSpan)
            infoStorage.array[2] = CGFloat(nextSpan)
        } else if currentAlgo == StepType.disperseLocal {
            let nextSpan = maxSpan * 2
            infoStorage.array[0] = CGFloat(StepType.flipGlobal)
            infoStorage.array[1] = CGFloat(nextSpan)
            infoStorage.array[2] = CGFloat(nextSpan)
        } else {
            let nextSpan = currentSpan / 2
            let nextAlgo =
                nextSpan <= workgroupSize * 2
                ? StepType.disperseLocal
                : StepType.disperseGlobal
            infoStorage.array[0] = CGFloat(nextAlgo)
            infoStorage.array[1] = CGFloat(nextSpan)
        }
    }

    private func alignBuffers() {
        for index in 0..<count {
            dataBuffer.array[index] = tempBuffer.array[index]
        }
    }

    private func resetInfo() {
        infoStorage.array[0] = CGFloat(StepType.swapLocal)
        infoStorage.array[1] = 2
        infoStorage.array[2] = 2
    }
}
