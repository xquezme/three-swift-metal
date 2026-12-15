---
title: "TSWExtrudeGeometry"
sidebar_label: "TSWExtrudeGeometry"
description: "Public class TSWExtrudeGeometry in ThreeObjC."
---

```swift title="Declaration"
public final class TSWExtrudeGeometry: TSWGeometry
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

### init (2)

```swift title="Declaration"
public init(shape: TSWShape)
```

### init (3)

```swift title="Declaration"
public init(shape: TSWShape, options: TSWExtrudeGeometryOptions)
```

### init (4)

```swift title="Declaration"
public init(shapes: [TSWShape])
```

### init (5)

```swift title="Declaration"
public init(shapes: [TSWShape], options: TSWExtrudeGeometryOptions)
```

## Properties

### shapeCount

```swift title="Declaration"
@objc public var shapeCount: Int
```

### curveSegments

```swift title="Declaration"
@objc public var curveSegments: CGFloat
```

### steps

```swift title="Declaration"
@objc public var steps: CGFloat
```

### depth

```swift title="Declaration"
@objc public var depth: CGFloat
```

### bevelEnabled

```swift title="Declaration"
@objc public var bevelEnabled: Bool
```

### bevelThickness

```swift title="Declaration"
@objc public var bevelThickness: CGFloat
```

### bevelSize

```swift title="Declaration"
@objc public var bevelSize: CGFloat
```

### bevelOffset

```swift title="Declaration"
@objc public var bevelOffset: CGFloat
```

### bevelSegments

```swift title="Declaration"
@objc public var bevelSegments: CGFloat
```

### extrudePath

```swift title="Declaration"
@objc public var extrudePath: TSWCurve3?
```

Defined in `Sources/ThreeObjC/Geometry/TSWGeometryFacades.swift` and module `ThreeObjC`.

