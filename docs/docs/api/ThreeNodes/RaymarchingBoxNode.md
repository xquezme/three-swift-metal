---
title: "RaymarchingBoxNode"
sidebar_label: "RaymarchingBoxNode"
description: "A node graph that raymarches a unit box volume."
---

```swift title="Declaration"
public final class RaymarchingBoxNode: Node
```

A node graph that raymarches a unit box volume.

```js
RaymarchingBox( steps, ( { positionRay, stepSize } ) => {
    const density = positionRay.length();
} );
```

```swift
let box = RaymarchingBox(steps: 32) { sample, builder in
    let density = sample.positionRay.length()
    _ = builder.build(density.mul(sample.stepSize), "float")
}
```

## Initializers

### init

```swift title="Declaration"
public init(
    steps: Node,
    callback: @escaping @MainActor (RaymarchingBoxSample, NodeBuilder) -> Void,
)
```

Creates a raymarching box node.

## Properties

### steps

```swift title="Declaration"
public let steps: Node
```

The step count node.

## Methods

### isCacheable

```swift title="Declaration"
override public func isCacheable(_ builder: NodeBuilder) -> Bool
```

### childNodes

```swift title="Declaration"
override public func childNodes() -> [Node]
```

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/Nodes/RaymarchingBox.swift` and module `ThreeNodes`.

