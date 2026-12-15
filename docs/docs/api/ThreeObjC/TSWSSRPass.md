---
title: "TSWSSRPass"
sidebar_label: "TSWSSRPass"
description: "Public class TSWSSRPass in ThreeObjC."
---

```swift title="Declaration"
public final class TSWSSRPass: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithRenderer:scene:camera:width:height:) public init(
    renderer: TSWRenderer,
    scene: TSWScene,
    camera: TSWPerspectiveCamera,
    width: Int,
    height: Int,
)
```

## Properties

### opacity

```swift title="Declaration"
@objc public var opacity: CGFloat
```

### outputRawValue

```swift title="Declaration"
@objc public var outputRawValue: Int
```

### maxDistance

```swift title="Declaration"
@objc public var maxDistance: CGFloat
```

### thickness

```swift title="Declaration"
@objc public var thickness: CGFloat
```

### blur

```swift title="Declaration"
@objc public var blur: Bool
```

### bouncing

```swift title="Declaration"
@objc public var bouncing: Bool
```

### selective

```swift title="Declaration"
@objc public var selective: Bool
```

### resolutionScale

```swift title="Declaration"
@objc public var resolutionScale: CGFloat
```

### selectedObjects

```swift title="Declaration"
@objc public var selectedObjects: [TSWObject3D]
```

## Methods

### setSize

```swift title="Declaration"
@objc(setSizeWidth:height:) public func setSize(width: Int, height: Int)
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Render/TSWSSRPass.swift` and module `ThreeObjC`.

