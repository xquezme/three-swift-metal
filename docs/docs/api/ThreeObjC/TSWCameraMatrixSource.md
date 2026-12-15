---
title: "TSWCameraMatrixSource"
sidebar_label: "TSWCameraMatrixSource"
description: "Public class TSWCameraMatrixSource in ThreeObjC."
---

```swift title="Declaration"
public final class TSWCameraMatrixSource: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public convenience init(perspectiveCamera: TSWPerspectiveCamera)
```

### init (3)

```swift title="Declaration"
public convenience init(orthographicCamera: TSWOrthographicCamera)
```

### init (4)

```swift title="Declaration"
public init(
    matrixWorld: TSWMatrix4,
    matrixWorldInverse: TSWMatrix4,
    projectionMatrix: TSWMatrix4,
    projectionMatrixInverse: TSWMatrix4,
    coordinateSystem: TSWCoordinateSystem,
    reversedDepth: Bool,
)
```

## Properties

### matrixWorldInverse

```swift title="Declaration"
@objc public var matrixWorldInverse: TSWMatrix4
```

### projectionMatrix

```swift title="Declaration"
@objc public var projectionMatrix: TSWMatrix4
```

### projectionMatrixInverse

```swift title="Declaration"
@objc public var projectionMatrixInverse: TSWMatrix4
```

### matrixWorld

```swift title="Declaration"
@objc public var matrixWorld: TSWMatrix4
```

### coordinateSystem

```swift title="Declaration"
@objc public var coordinateSystem: TSWCoordinateSystem
```

### reversedDepth

```swift title="Declaration"
@objc public var reversedDepth: Bool
```

Defined in `Sources/ThreeObjC/Core/TSWMathFacades.swift` and module `ThreeObjC`.

