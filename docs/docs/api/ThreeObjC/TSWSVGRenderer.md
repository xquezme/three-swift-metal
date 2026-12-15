---
title: "TSWSVGRenderer"
sidebar_label: "TSWSVGRenderer"
description: "Public class TSWSVGRenderer in ThreeObjC."
---

```swift title="Declaration"
public final class TSWSVGRenderer: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### domElement

```swift title="Declaration"
@objc public var domElement: TSWSVGElement
```

### autoClear

```swift title="Declaration"
@objc public var autoClear: Bool
```

### width

```swift title="Declaration"
@objc public var width: CGFloat
```

### height

```swift title="Declaration"
@objc public var height: CGFloat
```

### overdraw

```swift title="Declaration"
@objc public var overdraw: CGFloat
```

### vertices

```swift title="Declaration"
@objc public var vertices: Int
```

### faces

```swift title="Declaration"
@objc public var faces: Int
```

## Methods

### setSize

```swift title="Declaration"
@objc(setSizeWidth:height:) public func setSize(width: CGFloat, height: CGFloat)
```

### clear

```swift title="Declaration"
@objc public func clear()
```

### render

```swift title="Declaration"
@objc(renderScene:camera:) public func render(_ scene: TSWScene, _ camera: TSWPerspectiveCamera)
```

Defined in `Sources/ThreeObjC/Render/TSWSVGRenderer.swift` and module `ThreeObjC`.

