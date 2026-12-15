---
title: "TSWGraph"
sidebar_label: "TSWGraph"
description: "Public class TSWGraph in ThreeObjC."
---

```swift title="Declaration"
public class TSWGraph: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithMaxPoints:) public init(maxPoints: Int)
```

## Properties

### maxPoints

```swift title="Declaration"
@objc public var maxPoints: Int
```

### limit

```swift title="Declaration"
@objc public var limit: Double
```

### limitIndex

```swift title="Declaration"
@objc public var limitIndex: Int
```

### domElement

```swift title="Declaration"
@objc public var domElement: TSWInspectorElement
```

### width

```swift title="Declaration"
@objc public var width: CGFloat
```

### height

```swift title="Declaration"
@objc public var height: CGFloat
```

### devicePixelRatio

```swift title="Declaration"
@objc public var devicePixelRatio: Double
```

### drawCount

```swift title="Declaration"
@objc public var drawCount: Int
```

## Methods

### resize

```swift title="Declaration"
@objc(resizeWidth:height:) public func resize(width: Double, height: Double)
```

### addLine

```swift title="Declaration"
@objc(addLineId:color:) public func addLine(id: String, color: String)
```

### addPoint

```swift title="Declaration"
@objc(addPointLineId:value:) public func addPoint(lineId: String, value: Double)
```

### resetLimit

```swift title="Declaration"
@objc(resetLimit) public func resetLimit()
```

### update

```swift title="Declaration"
@objc(update) public func update()
```

### draw

```swift title="Declaration"
@objc(draw) public func draw()
```

### dispose

```swift title="Declaration"
@objc(dispose) public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades1.swift` and module `ThreeObjC`.

