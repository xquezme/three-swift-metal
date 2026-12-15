---
title: "FrenetFrames"
sidebar_label: "FrenetFrames"
description: "The Frenet frames computed for a 3D curve."
---

```swift title="Declaration"
public struct FrenetFrames: Sendable, Equatable
```

The Frenet frames computed for a 3D curve.

```js
const frames = curve.computeFrenetFrames( 8, false );
const tangent = frames.tangents[ 0 ];
```

```swift
let frames = curve.computeFrenetFrames(8, false)
let tangent = frames.tangents[0]
```

## Properties

### tangents

```swift title="Declaration"
public var tangents: [Vector3]
```

The tangent vectors at each sampled position.

### normals

```swift title="Declaration"
public var normals: [Vector3]
```

The normal vectors at each sampled position.

### binormals

```swift title="Declaration"
public var binormals: [Vector3]
```

The binormal vectors at each sampled position.

Defined in `Sources/ThreeCurves/3D/FrenetFrames.swift` and module `ThreeCurves`.

