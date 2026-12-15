---
title: "GPGPUComputeNode"
sidebar_label: "GPGPUComputeNode"
description: "A compute operation executed by the native CPU fallback of a GPGPU sort."
---

```swift title="Declaration"
public struct GPGPUComputeNode
```

A compute operation executed by the native CPU fallback of a GPGPU sort.

The operation keeps the name, dispatch size, and workgroup size of a compute
node. Calling `execute()` runs the operation on the CPU.

## Properties

### name

```swift title="Declaration"
public let name: String
```

The operation name.

### dispatchSize

```swift title="Declaration"
public let dispatchSize: Int
```

The number of compute invocations.

### workgroupSize

```swift title="Declaration"
public let workgroupSize: Int?
```

The workgroup size, or `nil` for a single invocation.

## Methods

### execute

```swift title="Declaration"
public func execute()
```

Executes the operation on the CPU.

Defined in `Sources/ThreeLoaders/Core/GPGPUSort.swift` and module `ThreeLoaders`.

