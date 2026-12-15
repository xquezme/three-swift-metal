---
title: "TSWMetalViewEvent"
sidebar_label: "TSWMetalViewEvent"
description: "Public class TSWMetalViewEvent in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMetalViewEvent: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(pointerEvent: TSWMetalPointerEvent)
```

### init (2)

```swift title="Declaration"
public init(keyEvent: TSWMetalKeyEvent)
```

### init (3)

```swift title="Declaration"
public init(scrollEvent: TSWMetalScrollEvent)
```

### init (4)

```swift title="Declaration"
public init(gestureEvent: TSWMetalGestureEvent)
```

## Properties

### kindPointer

```swift title="Declaration"
@objc public static let kindPointer: Int = 0
```

### kindKey

```swift title="Declaration"
@objc public static let kindKey: Int = 1
```

### kindScroll

```swift title="Declaration"
@objc public static let kindScroll: Int = 2
```

### kindGesture

```swift title="Declaration"
@objc public static let kindGesture: Int = 3
```

### kind

```swift title="Declaration"
@objc public var kind: Int
```

### pointerEvent

```swift title="Declaration"
@objc public var pointerEvent: TSWMetalPointerEvent?
```

### keyEvent

```swift title="Declaration"
@objc public var keyEvent: TSWMetalKeyEvent?
```

### scrollEvent

```swift title="Declaration"
@objc public var scrollEvent: TSWMetalScrollEvent?
```

### gestureEvent

```swift title="Declaration"
@objc public var gestureEvent: TSWMetalGestureEvent?
```

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

