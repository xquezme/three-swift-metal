---
title: "TSWRaycasterCamera"
sidebar_label: "TSWRaycasterCamera"
description: "Public class TSWRaycasterCamera in ThreeObjC."
---

```swift title="Declaration"
public final class TSWRaycasterCamera: NSObject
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

## Properties

### isPerspectiveCamera

```swift title="Declaration"
@objc public var isPerspectiveCamera: Bool
```

### isOrthographicCamera

```swift title="Declaration"
@objc public var isOrthographicCamera: Bool
```

### type

```swift title="Declaration"
@objc public var type: String
```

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

Defined in `Sources/ThreeObjC/Core/TSWCoreFacades.swift` and module `ThreeObjC`.

