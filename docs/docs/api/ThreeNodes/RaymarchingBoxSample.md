---
title: "RaymarchingBoxSample"
sidebar_label: "RaymarchingBoxSample"
description: "Step data passed to a RaymarchingBox(steps:_:) callback."
---

```swift title="Declaration"
public struct RaymarchingBoxSample
```

Step data passed to a `RaymarchingBox(steps:_:)` callback.

```js
RaymarchingBox( 32, ( { positionRay, stepSize } ) => { } );
```

```swift
let box = RaymarchingBox(steps: 32) { sample, builder in
    _ = builder.build(sample.positionRay.length(), "float")
}
```

## Properties

### positionRay

```swift title="Declaration"
public let positionRay: Node
```

The current ray position in local box space.

### stepSize

```swift title="Declaration"
public let stepSize: Node
```

The step length along the ray.

Defined in `Sources/ThreeNodes/Nodes/RaymarchingBox.swift` and module `ThreeNodes`.

