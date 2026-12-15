---
title: "NodeComputeProgram"
sidebar_label: "NodeComputeProgram"
description: "The generated Metal shader program for a compute node."
---

```swift title="Declaration"
public struct NodeComputeProgram
```

The generated Metal shader program for a compute node.

## Properties

### source

```swift title="Declaration"
public let source: String
```

The complete MSL source for the compute kernel.

### functionName

```swift title="Declaration"
public let functionName: String
```

The kernel function name.

### workgroupSize

```swift title="Declaration"
public let workgroupSize: [Int]
```

The normalized three-dimensional workgroup size.

### dispatchSize

```swift title="Declaration"
public let dispatchSize: [Int]
```

The three-dimensional workgroup dispatch count.

### count

```swift title="Declaration"
public let count: Int?
```

The invocation count used for bounds checking, when set.

### storageBuffers

```swift title="Declaration"
public let storageBuffers: [NodeComputeStorageBufferBinding]
```

The storage buffer bindings in declaration order.

### storageTextures

```swift title="Declaration"
public let storageTextures: [NodeComputeStorageTextureBinding]
```

The storage texture bindings in declaration order.

### uniforms

```swift title="Declaration"
public let uniforms: [NodeUniformBinding]
```

The uniform bindings in declaration order.

### uniformLayout

```swift title="Declaration"
public let uniformLayout: NodeUniformLayout
```

The uniform layout.

### errors

```swift title="Declaration"
public let errors: [NodeError]
```

Compiler diagnostics recorded while building.

### usesSubgroups

```swift title="Declaration"
public let usesSubgroups: Bool
```

Whether the kernel uses subgroup operations.

### gridSize

```swift title="Declaration"
public var gridSize: [Int]
```

The total invocation grid dimensions per axis.

## Methods

### packUniformBytes

```swift title="Declaration"
public func packUniformBytes(_ builtins: NodeBuiltinUniforms = NodeBuiltinUniforms()) -> [UInt8]
```

Packs the built-in and node uniform values into a constant-buffer byte array.

Defined in `Sources/ThreeNodes/Compute/ComputeNode.swift` and module `ThreeNodes`.

