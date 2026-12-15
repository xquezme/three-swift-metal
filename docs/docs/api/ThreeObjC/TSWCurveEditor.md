---
title: "TSWCurveEditor"
sidebar_label: "TSWCurveEditor"
description: "Public class TSWCurveEditor in ThreeObjC."
---

```swift title="Declaration"
public class TSWCurveEditor: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithOptions:) public init(options: TSWCurveEditorOptions)
```

## Properties

### curves

```swift title="Declaration"
@objc public var curves: TSWCurveSet
```

### activeChannel

```swift title="Declaration"
@objc public var activeChannel: String
```

### onChange

```swift title="Declaration"
@objc public var onChange: ((TSWCurveSet) -> Void)?
```

### selectedIndex

```swift title="Declaration"
@objc public var selectedIndex: Int
```

### isDragging

```swift title="Declaration"
@objc public var isDragging: Bool
```

### pointRadius

```swift title="Declaration"
@objc public var pointRadius: Double
```

## Methods

### setChannel

```swift title="Declaration"
@objc(setChannel:) public func setChannel(_ channelId: String)
```

### setCurves

```swift title="Declaration"
@objc(setCurves2:) public func setCurves(_ curves: TSWCurveSet)
```

### getCurves

```swift title="Declaration"
@objc(getCurves) public func getCurves() -> TSWCurveSet
```

### getChannelColor

```swift title="Declaration"
@objc(getChannelColor:) public func getChannelColor(_ channelId: String?) -> String
```

### addPoint

```swift title="Declaration"
@objc(addPointX:y:) public func addPoint(x: Double, y: Double) -> Int
```

### moveSelectedPoint

```swift title="Declaration"
@objc(moveSelectedPointX:y:) public func moveSelectedPoint(x: Double, y: Double)
```

### endDrag

```swift title="Declaration"
@objc(endDrag) public func endDrag()
```

### deleteSelectedPoint

```swift title="Declaration"
@objc(deleteSelectedPoint) public func deleteSelectedPoint()
```

### cancelDrag

```swift title="Declaration"
@objc(cancelDrag) public func cancelDrag()
```

### notifyChange

```swift title="Declaration"
@objc(notifyChange) public func notifyChange()
```

### render

```swift title="Declaration"
@objc(render) public func render()
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades1.swift` and module `ThreeObjC`.

