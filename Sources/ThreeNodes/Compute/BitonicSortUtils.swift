import Foundation

/// Returns the indices compared in a bitonic flip operation.
///
/// ```js
/// const indices = getBitonicFlipIndices( index, blockHeight );
/// ```
///
/// ```swift
/// let indices = getBitonicFlipIndices(index, blockHeight)
/// ```
@MainActor
public let getBitonicFlipIndices: FunctionNode = Fn(
    "getBitonicFlipIndices",
    inputs: [("index", "uint"), ("blockHeight", "uint")],
    returnType: "uvec2",
) { inputs, _ in
    let index = inputs[0]
    let blockHeight = inputs[1]
    let blockOffset = index.mul(2).div(blockHeight).mul(blockHeight)
    let halfHeight = blockHeight.div(2)
    let offset = index.mod(halfHeight)
    let x = offset.add(blockOffset)
    let y = blockHeight.sub(offset).sub(1).add(blockOffset)
    return uvec2(x, y)
}

/// Returns the indices compared in a bitonic disperse operation.
///
/// ```js
/// const indices = getBitonicDisperseIndices( index, swapSpan );
/// ```
///
/// ```swift
/// let indices = getBitonicDisperseIndices(index, swapSpan)
/// ```
@MainActor
public let getBitonicDisperseIndices: FunctionNode = Fn(
    "getBitonicDisperseIndices",
    inputs: [("index", "uint"), ("swapSpan", "uint")],
    returnType: "uvec2",
) { inputs, _ in
    let index = inputs[0]
    let swapSpan = inputs[1]
    let blockOffset = index.mul(2).div(swapSpan).mul(swapSpan)
    let halfHeight = swapSpan.div(2)
    let offset = index.mod(halfHeight)
    let x = offset.add(blockOffset)
    let y = offset.add(halfHeight).add(blockOffset)
    return uvec2(x, y)
}
