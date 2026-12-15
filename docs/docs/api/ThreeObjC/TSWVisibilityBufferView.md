---
title: "TSWVisibilityBufferView"
sidebar_label: "TSWVisibilityBufferView"
description: "Public class TSWVisibilityBufferView in ThreeObjC."
---

```swift title="Declaration"
public class TSWVisibilityBufferView: NSObject
```

## Properties

### TRIANGLE_INDEX_BITS

```swift title="Declaration"
@objc public static var TRIANGLE_INDEX_BITS: Int
```

### INSTANCE_INDEX_BITS

```swift title="Declaration"
@objc public static var INSTANCE_INDEX_BITS: Int
```

### TRIANGLE_INDEX_MASK

```swift title="Declaration"
@objc public static var TRIANGLE_INDEX_MASK: UInt32
```

### INSTANCE_INDEX_MASK

```swift title="Declaration"
@objc public static var INSTANCE_INDEX_MASK: UInt32
```

### DEPTH_TRI_MAX

```swift title="Declaration"
@objc public static var DEPTH_TRI_MAX: UInt32
```

### DEPTH_INST_MAX

```swift title="Declaration"
@objc public static var DEPTH_INST_MAX: UInt32
```

### MAX_TRIANGLES

```swift title="Declaration"
@objc public static var MAX_TRIANGLES: Int
```

### MAX_INSTANCES

```swift title="Declaration"
@objc public static var MAX_INSTANCES: Int
```

### width

```swift title="Declaration"
@objc public var width: Int
```

### height

```swift title="Declaration"
@objc public var height: Int
```

### screenTri

```swift title="Declaration"
@objc public var screenTri: [UInt32]
```

### screenInst

```swift title="Declaration"
@objc public var screenInst: [UInt32]
```

### occlusion

```swift title="Declaration"
@objc public var occlusion: TSWMeshletOcclusion?
```

### computeNodes

```swift title="Declaration"
@objc public var computeNodes: [String]
```

## Methods

### unpackDepth

```swift title="Declaration"
@objc(unpackDepth:maxValue:) public static func unpackDepth(_ bits: UInt32, maxValue: UInt32) -> CGFloat
```

### packDepth

```swift title="Declaration"
@objc(packDepth:maxValue:) public static func packDepth(_ depth: CGFloat, maxValue: UInt32) -> UInt32
```

### clear

```swift title="Declaration"
@objc(clear) public func clear()
```

### write

```swift title="Declaration"
@objc(writeX:y:triangleIndex:instanceIndex:depth:) public func write(
    x: Int,
    y: Int,
    triangleIndex: UInt32,
    instanceIndex: UInt32,
    depth: CGFloat,
)
```

### packedTriangle

```swift title="Declaration"
@objc(packedTriangleX:y:) public func packedTriangle(x: Int, y: Int) -> UInt32
```

### packedInstance

```swift title="Declaration"
@objc(packedInstanceX:y:) public func packedInstance(x: Int, y: Int) -> UInt32
```

### triangleIndex

```swift title="Declaration"
@objc(triangleIndexX:y:) public func triangleIndex(x: Int, y: Int) -> NSNumber?
```

### instanceIndex

```swift title="Declaration"
@objc(instanceIndexX:y:) public func instanceIndex(x: Int, y: Int) -> NSNumber?
```

### depth

```swift title="Declaration"
@objc(depthX:y:) public func depth(x: Int, y: Int) -> NSNumber?
```

### uploadTextures

```swift title="Declaration"
@objc(uploadTextures) public func uploadTextures()
```

### dispose

```swift title="Declaration"
@objc(dispose) public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades5.swift` and module `ThreeObjC`.

