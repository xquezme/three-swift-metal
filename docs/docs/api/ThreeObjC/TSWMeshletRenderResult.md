---
title: "TSWMeshletRenderResult"
sidebar_label: "TSWMeshletRenderResult"
description: "Public class TSWMeshletRenderResult in ThreeObjC."
---

```swift title="Declaration"
public class TSWMeshletRenderResult: NSObject
```

## Properties

### width

```swift title="Declaration"
@objc public var width: Int
```

### height

```swift title="Declaration"
@objc public var height: Int
```

### pixels

```swift title="Declaration"
@objc public var pixels: [UInt8]
```

### depth

```swift title="Declaration"
@objc public var depth: [CGFloat]
```

### clusterCount

```swift title="Declaration"
@objc public var clusterCount: Int
```

### triangleCount

```swift title="Declaration"
@objc public var triangleCount: Int
```

### softwareTriangleCount

```swift title="Declaration"
@objc public var softwareTriangleCount: Int
```

### hardwareTriangleCount

```swift title="Declaration"
@objc public var hardwareTriangleCount: Int
```

### drawCallCount

```swift title="Declaration"
@objc public var drawCallCount: Int
```

### color

```swift title="Declaration"
@objc public var color: [UInt8]
```

## Methods

### colorAt

```swift title="Declaration"
@objc(colorAtX:y:) public func colorAt(x: Int, y: Int) -> TSWColor?
```

### depthAt

```swift title="Declaration"
@objc(depthAtX:y:) public func depthAt(x: Int, y: Int) -> NSNumber?
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades3.swift` and module `ThreeObjC`.

