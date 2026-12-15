---
title: "TSWCSS2DRenderer"
sidebar_label: "TSWCSS2DRenderer"
description: "Public class TSWCSS2DRenderer in ThreeObjC."
---

```swift title="Declaration"
public final class TSWCSS2DRenderer: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithElement:) public convenience init(element: AnyObject?)
```

### init (2)

```swift title="Declaration"
@objc override public init()
```

## Properties

### sortObjects

```swift title="Declaration"
@objc public var sortObjects: Bool
```

### width

```swift title="Declaration"
@objc public var width: CGFloat
```

### height

```swift title="Declaration"
@objc public var height: CGFloat
```

## Methods

### setSize

```swift title="Declaration"
@objc(setSizeWidth:height:) public func setSize(width: CGFloat, height: CGFloat)
```

### render

```swift title="Declaration"
@objc(renderScene:camera:) public func render(_ scene: TSWScene, _ camera: TSWPerspectiveCamera)
```

Defined in `Sources/ThreeObjC/Render/TSWCSS2DRenderer.swift` and module `ThreeObjC`.

