---
title: "TSWViewHelper"
sidebar_label: "TSWViewHelper"
description: "Public class TSWViewHelper in ThreeObjC."
---

```swift title="Declaration"
public final class TSWViewHelper: TSWObject3D
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithCamera:) public init(camera: TSWPerspectiveCamera)
```

## Properties

### isViewHelper

```swift title="Declaration"
@objc public var isViewHelper: Bool
```

### animating

```swift title="Declaration"
@objc public var animating: Bool
```

### labelFont

```swift title="Declaration"
@objc public var labelFont: String
```

### labelRadius

```swift title="Declaration"
@objc public var labelRadius: CGFloat
```

## Methods

### setLabels

```swift title="Declaration"
@objc(setLabelsX:y:z:) public func setLabels(_ x: String, _ y: String, _ z: String)
```

### setLabelStyle

```swift title="Declaration"
@objc(setLabelStyleFont:color:radius:) public func setLabelStyle(font: String, color: TSWColor, radius: CGFloat)
```

### handleClick

```swift title="Declaration"
@objc(handleClickX:y:) public func handleClick(_ x: CGFloat, _ y: CGFloat) -> Bool
```

### update

```swift title="Declaration"
@objc(updateDelta:) public func update(delta: CGFloat)
```

### render

```swift title="Declaration"
@objc(renderWithRenderer:) public func render(renderer: TSWOffscreenRenderer)
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWViewHelper.swift` and module `ThreeObjC`.

