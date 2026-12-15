---
title: "NodeBuildStage"
sidebar_label: "NodeBuildStage"
description: "The build stage currently processed by a node builder."
---

```swift title="Declaration"
public enum NodeBuildStage: String, Sendable, CaseIterable
```

The build stage currently processed by a node builder.

## Enumeration Cases

### setup

```swift title="Declaration"
case setup
```

Prepare output nodes.

### analyze

```swift title="Declaration"
case analyze
```

Analyze the graph.

### generate

```swift title="Declaration"
case generate
```

Generate shader code.

Defined in `Sources/ThreeNodes/Core/NodeCore.swift` and module `ThreeNodes`.

