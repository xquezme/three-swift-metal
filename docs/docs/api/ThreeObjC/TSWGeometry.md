---
title: "TSWGeometry"
sidebar_label: "TSWGeometry"
description: "An Objective-C compatible buffer geometry wrapper."
---

```swift title="Declaration"
public class TSWGeometry: NSObject
```

An Objective-C compatible buffer geometry wrapper.

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### uuid

```swift title="Declaration"
@objc public var uuid: String
```

### name

```swift title="Declaration"
@objc public var name: String
```

### type

```swift title="Declaration"
@objc public var type: String
```

### drawRangeStart

```swift title="Declaration"
@objc public var drawRangeStart: Int
```

### drawRangeCount

```swift title="Declaration"
@objc public var drawRangeCount: CGFloat
```

### boundingBox

```swift title="Declaration"
@objc public var boundingBox: TSWBox3?
```

### boundingSphere

```swift title="Declaration"
@objc public var boundingSphere: TSWSphere?
```

## Methods

### setDrawRangeStart

```swift title="Declaration"
@objc public func setDrawRangeStart(_ start: Int, count: CGFloat)
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

### computeBoundingBox

```swift title="Declaration"
@objc public func computeBoundingBox()
```

### computeBoundingSphere

```swift title="Declaration"
@objc public func computeBoundingSphere()
```

### computeVertexNormals

```swift title="Declaration"
@objc public func computeVertexNormals()
```

### translate

```swift title="Declaration"
@objc(translateX:y:z:) public func translate(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat)
```

### scale

```swift title="Declaration"
@objc(scaleX:y:z:) public func scale(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat)
```

### rotateX

```swift title="Declaration"
@objc(rotateX:) public func rotateX(_ angle: CGFloat)
```

### rotateY

```swift title="Declaration"
@objc(rotateY:) public func rotateY(_ angle: CGFloat)
```

### rotateZ

```swift title="Declaration"
@objc(rotateZ:) public func rotateZ(_ angle: CGFloat)
```

### center

```swift title="Declaration"
@objc public func center()
```

### positionCount

```swift title="Declaration"
@objc public func positionCount() -> Int
```

### indexCount

```swift title="Declaration"
@objc public func indexCount() -> Int
```

### attributeNames

```swift title="Declaration"
@objc public func attributeNames() -> [String]
```

### position

```swift title="Declaration"
@objc(positionAt:) public func position(at index: Int) -> TSWVector3?
```

### uv

```swift title="Declaration"
@objc(uvAt:) public func uv(at index: Int) -> TSWVector2?
```

Defined in `Sources/ThreeObjC/Helpers/ThreeObjC.swift` and module `ThreeObjC`.

