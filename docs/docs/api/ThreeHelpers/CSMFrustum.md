---
title: "CSMFrustum"
sidebar_label: "CSMFrustum"
description: "Represents the frustum of a cascaded shadow map instance."
---

```swift title="Declaration"
public final class CSMFrustum
```

Represents the frustum of a cascaded shadow map instance.

```js
const frustum = new CSMFrustum( { projectionMatrix: projection, maxFar: 1000 } );
const cascades = [];
frustum.split( [ 0.1, 0.3, 0.6, 1.0 ], cascades );
```

```swift
let frustum = CSMFrustum(data: .init(projectionMatrix: projection, maxFar: 1000))
var cascades = [CSMFrustum]()
frustum.split([0.1, 0.3, 0.6, 1.0], target: &cascades)
```

## Nested Types

### Data

```swift title="Declaration"
public struct Data
```

#### Properties

##### webGL

```swift title="Declaration"
public var webGL: Bool
```

##### reversedDepth

```swift title="Declaration"
public var reversedDepth: Bool
```

##### projectionMatrix

```swift title="Declaration"
public var projectionMatrix: Matrix4?
```

##### maxFar

```swift title="Declaration"
public var maxFar: CGFloat
```

## Initializers

### init

```swift title="Declaration"
public init(data: Data = Data())
```

## Properties

### zNear

```swift title="Declaration"
public var zNear: CGFloat
```

### zFar

```swift title="Declaration"
public var zFar: CGFloat
```

### vertices

```swift title="Declaration"
public var vertices: (near: [Vector3], far: [Vector3])
```

## Methods

### setFromProjectionMatrix

```swift title="Declaration"
public func setFromProjectionMatrix(
    _ projectionMatrix: Matrix4,
    maxFar: CGFloat,
) -> (near: [Vector3], far: [Vector3])
```

### split

```swift title="Declaration"
public func split(_ breaks: [CGFloat], target: inout [CSMFrustum])
```

### toSpace

```swift title="Declaration"
public func toSpace(_ cameraMatrix: Matrix4, target: CSMFrustum)
```

Defined in `Sources/ThreeHelpers/Lights/CSMFrustum.swift` and module `ThreeHelpers`.

