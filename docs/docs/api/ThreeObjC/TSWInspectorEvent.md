---
title: "TSWInspectorEvent"
sidebar_label: "TSWInspectorEvent"
description: "Public class TSWInspectorEvent in ThreeObjC."
---

```swift title="Declaration"
public class TSWInspectorEvent: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithType:value:) public init(type: String, value: Any?)
```

## Properties

### type

```swift title="Declaration"
@objc public var type: String
```

### value

```swift title="Declaration"
@objc public var value: Any?
```

### target

```swift title="Declaration"
@objc public var target: TSWInspectorElement?
```

### currentTarget

```swift title="Declaration"
@objc public var currentTarget: TSWInspectorElement?
```

### clientX

```swift title="Declaration"
@objc public var clientX: Double
```

### clientY

```swift title="Declaration"
@objc public var clientY: Double
```

### pointerId

```swift title="Declaration"
@objc public var pointerId: Int
```

### deltaY

```swift title="Declaration"
@objc public var deltaY: Double
```

### pointerType

```swift title="Declaration"
@objc public var pointerType: String
```

### bubbles

```swift title="Declaration"
@objc public var bubbles: Bool
```

### isStopped

```swift title="Declaration"
@objc public var isStopped: Bool
```

### defaultPrevented

```swift title="Declaration"
@objc public var defaultPrevented: Bool
```

## Methods

### stopPropagation

```swift title="Declaration"
@objc(stopPropagation) public func stopPropagation()
```

### preventDefault

```swift title="Declaration"
@objc(preventDefault) public func preventDefault()
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades2.swift` and module `ThreeObjC`.

