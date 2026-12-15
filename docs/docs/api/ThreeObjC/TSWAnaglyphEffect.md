---
title: "TSWAnaglyphEffect"
sidebar_label: "TSWAnaglyphEffect"
description: "Public class TSWAnaglyphEffect in ThreeObjC."
---

```swift title="Declaration"
public final class TSWAnaglyphEffect: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(renderer: TSWOffscreenRenderer, width: Int, height: Int)
```

## Properties

### colorMatrixLeft

```swift title="Declaration"
@objc public var colorMatrixLeft: [CGFloat]
```

### colorMatrixRight

```swift title="Declaration"
@objc public var colorMatrixRight: [CGFloat]
```

### eyeSep

```swift title="Declaration"
@objc public var eyeSep: CGFloat
```

### planeDistance

```swift title="Declaration"
@objc public var planeDistance: CGFloat
```

## Methods

### setSize

```swift title="Declaration"
public func setSize(width: Int, height: Int)
```

### render

```swift title="Declaration"
public func render(_ scene: TSWScene, camera: TSWPerspectiveCamera)
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Render/TSWAnaglyphEffect.swift` and module `ThreeObjC`.

