---
title: "ComputeCPUExecutor"
sidebar_label: "ComputeCPUExecutor"
description: "CPU reference interpreter for compute node graphs."
---

```swift title="Declaration"
public enum ComputeCPUExecutor
```

CPU reference interpreter for compute node graphs.

The interpreter executes each workgroup in lockstep around barriers and subgroup operations.
It updates the storage buffers and storage textures attached to the graph.

## Methods

### execute

```swift title="Declaration"
public static func execute(_ compute: ComputeNode) throws
```

Executes a compute node on the CPU reference interpreter.

Defined in `Sources/ThreeNodes/Compute/ComputeCPUExecutor.swift` and module `ThreeNodes`.

